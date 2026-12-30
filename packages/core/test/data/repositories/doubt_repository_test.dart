import 'dart:async';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/data/data.dart';

class _FakeDoubtDataSource extends MockDataSource {
  _FakeDoubtDataSource(this._doubt, this._replies);

  final DoubtDto _doubt;
  final List<DoubtReplyDto> _replies;
  int getDoubtRepliesCalls = 0;
  Completer<void>? pendingRepliesGate;
  bool shouldThrow = false;

  @override
  Future<({DoubtDto doubt, List<DoubtReplyDto> replies})> getDoubtReplies(
    String doubtId,
  ) async {
    getDoubtRepliesCalls++;
    if (pendingRepliesGate != null) {
      await pendingRepliesGate!.future;
    }
    if (shouldThrow) {
      throw Exception('Network error');
    }
    return (doubt: _doubt, replies: _replies);
  }
}

void main() {
  late AppDatabase db;
  late DoubtRepository repository;

  final baseDoubt = DoubtDto(
    id: 'doubt_1',
    title: 'Sample Doubt',
    content: 'Initial question',
    studentName: 'Student',
    status: DoubtStatus.active,
    createdAt: DateTime(2026, 12, 18, 9, 0),
  );

  // Deliberately unsorted / newest-first to verify local query enforces ASC.
  final repliesFromApi = [
    DoubtReplyDto(
      id: 'r3',
      doubtId: 'doubt_1',
      content: 'Newest reply',
      authorName: 'Mentor',
      isMentor: true,
      createdAt: DateTime(2026, 12, 18, 12, 0),
    ),
    DoubtReplyDto(
      id: 'r1',
      doubtId: 'doubt_1',
      content: 'Oldest reply',
      authorName: 'Mentor',
      isMentor: true,
      createdAt: DateTime(2026, 12, 18, 10, 0),
    ),
    DoubtReplyDto(
      id: 'r2',
      doubtId: 'doubt_1',
      content: 'Middle reply',
      authorName: 'Student',
      isMentor: false,
      createdAt: DateTime(2026, 12, 18, 11, 0),
    ),
  ];

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = DoubtRepository(
      dataSource: _FakeDoubtDataSource(baseDoubt, repliesFromApi),
      db: db,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('DoubtRepository reply ordering', () {
    test(
      'watchReplies emits replies in ascending chronological order',
      () async {
        await repository.syncReplies('doubt_1');

        final replies = await repository.watchReplies('doubt_1').first;

        expect(replies.map((r) => r.id).toList(), ['r1', 'r2', 'r3']);
      },
    );

    test(
      'getDoubtReplies returns cached replies in ascending chronological order',
      () async {
        await repository.syncReplies('doubt_1');

        final cachedReplies = await repository.getDoubtReplies('doubt_1');

        expect(cachedReplies.map((r) => r.id).toList(), ['r1', 'r2', 'r3']);
      },
    );

    test(
      'orders replies with identical createdAt timestamps deterministically by id ascending',
      () async {
        final sameTime = DateTime(2026, 12, 18, 10, 0);
        final tiedRepo = DoubtRepository(
          dataSource: _FakeDoubtDataSource(baseDoubt, [
            DoubtReplyDto(
              id: 'r2',
              doubtId: 'doubt_1',
              content: 'Second by id',
              authorName: 'Mentor',
              isMentor: true,
              createdAt: sameTime,
            ),
            DoubtReplyDto(
              id: 'r1',
              doubtId: 'doubt_1',
              content: 'First by id',
              authorName: 'Student',
              isMentor: false,
              createdAt: sameTime,
            ),
          ]),
          db: db,
        );

        await tiedRepo.syncReplies('doubt_1');

        final watched = await tiedRepo.watchReplies('doubt_1').first;
        final cached = await tiedRepo.getDoubtReplies('doubt_1');

        expect(watched.map((r) => r.id).toList(), ['r1', 'r2']);
        expect(cached.map((r) => r.id).toList(), ['r1', 'r2']);
      },
    );
  });

  group('DoubtRepository single doubt lookup and sync coalescing', () {
    test('watchDoubt emits null when absent and DoubtDto after sync', () async {
      expect(await repository.watchDoubt('doubt_1').first, isNull);

      await repository.syncReplies('doubt_1');

      final synced = await repository.watchDoubt('doubt_1').first;
      expect(synced?.id, 'doubt_1');
      expect(synced?.title, 'Sample Doubt');
    });

    test(
      'syncReplies coalesces concurrent calls for the same doubtId',
      () async {
        final gatedDataSource = _FakeDoubtDataSource(baseDoubt, repliesFromApi);
        final gate = Completer<void>();
        gatedDataSource.pendingRepliesGate = gate;

        final gatedRepo = DoubtRepository(dataSource: gatedDataSource, db: db);

        final firstSync = gatedRepo.syncReplies('doubt_1');
        final secondSync = gatedRepo.syncReplies('doubt_1');

        expect(gatedDataSource.getDoubtRepliesCalls, 1);

        gate.complete();
        await Future.wait([firstSync, secondSync]);

        expect(gatedDataSource.getDoubtRepliesCalls, 1);
        expect((await gatedRepo.watchDoubt('doubt_1').first)?.id, 'doubt_1');

        // Subsequent calls start a fresh sync once the in-flight sync finishes.
        gatedDataSource.pendingRepliesGate = null;
        await gatedRepo.syncReplies('doubt_1');
        expect(gatedDataSource.getDoubtRepliesCalls, 2);
      },
    );

    test('syncReplies cleans up in-flight tracking when sync throws', () async {
      final failingDataSource = _FakeDoubtDataSource(baseDoubt, repliesFromApi)
        ..shouldThrow = true;
      final failingRepo = DoubtRepository(
        dataSource: failingDataSource,
        db: db,
      );

      await expectLater(failingRepo.syncReplies('unknown_id'), throwsException);
      expect(failingDataSource.getDoubtRepliesCalls, 1);

      failingDataSource.shouldThrow = false;
      await failingRepo.syncReplies('unknown_id');
      expect(failingDataSource.getDoubtRepliesCalls, 2);
    });
  });
}
