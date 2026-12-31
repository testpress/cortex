import 'dart:async';

import 'package:core/data/data.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDoubtDetailDataSource extends MockDataSource {
  _FakeDoubtDetailDataSource({required this.doubtsById});

  final Map<String, ({DoubtDto doubt, List<DoubtReplyDto> replies})> doubtsById;
  int getDoubtRepliesCalls = 0;
  bool shouldThrowOnSync = false;

  @override
  Future<({DoubtDto doubt, List<DoubtReplyDto> replies})> getDoubtReplies(
    String doubtId,
  ) async {
    getDoubtRepliesCalls++;
    if (shouldThrowOnSync) {
      throw Exception('Network error');
    }
    final record = doubtsById[doubtId];
    if (record == null) {
      throw Exception('Not found');
    }
    return record;
  }

  @override
  Future<DoubtReplyDto> postDoubtReply({
    required String doubtId,
    String? comment,
    bool? shouldClose,
  }) async {
    final existing = doubtsById[doubtId];
    if (existing != null && shouldClose == true) {
      final d = existing.doubt;
      doubtsById[doubtId] = (
        doubt: DoubtDto(
          id: d.id,
          title: d.title,
          content: d.content,
          studentName: d.studentName,
          status: DoubtStatus.closed,
          createdAt: d.createdAt,
          queryType: d.queryType,
        ),
        replies: existing.replies,
      );
    }
    return DoubtReplyDto(
      id: 'null',
      doubtId: doubtId,
      content: comment ?? '',
      authorName: 'Student',
      isMentor: false,
      createdAt: DateTime(2026, 12, 29, 12, 0),
    );
  }
}

void main() {
  late AppDatabase db;
  late _FakeDoubtDetailDataSource dataSource;
  late DoubtRepository repository;

  final mentorDoubt = DoubtDto(
    id: 'mentor_1',
    title: 'Mentor Doubt',
    content: 'How does gravity work?',
    studentName: 'Student',
    status: DoubtStatus.active,
    createdAt: DateTime(2026, 12, 29, 9, 0),
    queryType: DoubtQueryType.mentor,
  );

  final mentorReply = DoubtReplyDto(
    id: 'r1',
    doubtId: 'mentor_1',
    content: 'Explanation from mentor',
    authorName: 'Mentor',
    isMentor: true,
    createdAt: DateTime(2026, 12, 29, 10, 0),
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dataSource = _FakeDoubtDetailDataSource(
      doubtsById: {
        'mentor_1': (doubt: mentorDoubt, replies: [mentorReply]),
      },
    );
    repository = DoubtRepository(dataSource: dataSource, db: db);
  });

  tearDown(() async {
    AppConfig.enableAiDoubtOverride = null;
    await db.close();
  });

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        doubtRepositoryProvider.overrideWith((ref) async => repository),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('doubtDetailProvider', () {
    test(
      'returns cached doubt even when active doubtTypeFilter excludes its queryType',
      () async {
        AppConfig.enableAiDoubtOverride = true;
        await repository.syncReplies('mentor_1');
        dataSource.getDoubtRepliesCalls = 0;

        final container = createContainer();
        container
            .read(doubtTypeFilterProvider.notifier)
            .setFilter(DoubtQueryType.ai);

        final detail = await container.read(
          doubtDetailProvider('mentor_1').future,
        );

        expect(detail.id, 'mentor_1');
        expect(detail.queryType, DoubtQueryType.mentor);
        expect(dataSource.getDoubtRepliesCalls, 0);
      },
    );

    test(
      'syncs uncached doubt on cold deep link and coalesces with doubtRepliesProvider',
      () async {
        final container = createContainer();

        // Keep auto-dispose providers active while loading concurrently.
        final detailSub = container.listen(
          doubtDetailProvider('mentor_1'),
          (_, _) {},
        );
        final repliesSub = container.listen(
          doubtRepliesProvider('mentor_1'),
          (_, _) {},
        );
        addTearDown(detailSub.close);
        addTearDown(repliesSub.close);

        final detailFuture = container.read(
          doubtDetailProvider('mentor_1').future,
        );
        final repliesFuture = container.read(
          doubtRepliesProvider('mentor_1').future,
        );

        final detail = await detailFuture;
        final replies = await repliesFuture;

        expect(detail.id, 'mentor_1');
        expect(replies.map((r) => r.id), ['r1']);
        expect(dataSource.getDoubtRepliesCalls, 1);
      },
    );

    test(
      'refreshes when the underlying doubt status changes locally',
      () async {
        await repository.syncReplies('mentor_1');
        final container = createContainer();

        final latest = Completer<DoubtDto>();
        final sub = container.listen(doubtDetailProvider('mentor_1'), (
          _,
          next,
        ) {
          final value = next.valueOrNull;
          if (value != null &&
              value.status == DoubtStatus.closed &&
              !latest.isCompleted) {
            latest.complete(value);
          }
        }, fireImmediately: true);
        addTearDown(sub.close);

        final initial = await container.read(
          doubtDetailProvider('mentor_1').future,
        );
        expect(initial.status, DoubtStatus.active);

        await repository.postDoubtReply(doubtId: 'mentor_1', shouldClose: true);

        final updated = await latest.future;
        expect(updated.status, DoubtStatus.closed);
      },
    );

    test('retries sync cleanly after an error when invalidated', () async {
      dataSource.shouldThrowOnSync = true;
      final container = createContainer();
      final detailSub = container.listen(
        doubtDetailProvider('mentor_1'),
        (_, _) {},
      );
      addTearDown(detailSub.close);

      await expectLater(
        container.read(doubtDetailProvider('mentor_1').future),
        throwsException,
      );

      dataSource.shouldThrowOnSync = false;
      container.invalidate(doubtDetailProvider('mentor_1'));

      final recovered = await container.read(
        doubtDetailProvider('mentor_1').future,
      );
      expect(recovered.id, 'mentor_1');
      expect(dataSource.getDoubtRepliesCalls, 2);
    });

    test(
      'surfaces error and cleans up _inFlightReplySyncs when syncReplies throws for an unknown ID',
      () async {
        final container = createContainer();
        final detailSub = container.listen(
          doubtDetailProvider('unknown_id'),
          (_, _) {},
        );
        addTearDown(detailSub.close);

        await expectLater(
          container.read(doubtDetailProvider('unknown_id').future),
          throwsException,
        );
        expect(dataSource.getDoubtRepliesCalls, 1);

        // If _inFlightReplySyncs was cleaned up on failure, a retry performs a fresh call.
        container.invalidate(doubtDetailProvider('unknown_id'));
        await expectLater(
          container.read(doubtDetailProvider('unknown_id').future),
          throwsException,
        );
        expect(dataSource.getDoubtRepliesCalls, 2);
      },
    );
  });
}
