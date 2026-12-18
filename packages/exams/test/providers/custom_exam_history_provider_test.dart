import 'package:core/data/data.dart';
import 'package:exams/providers/custom_exam_history_provider.dart';
import 'package:exams/repositories/custom_exam_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeCustomExamRepository implements CustomExamRepository {
  _FakeCustomExamRepository({
    List<CustomExamAttemptDto>? history,
    this.historyHandler,
    this.renameHandler,
  }) : _history = history ?? const [];

  final List<CustomExamAttemptDto> _history;
  final Future<List<CustomExamAttemptDto>> Function(String courseId)?
  historyHandler;
  final Future<CustomExamAttemptDto> Function(
    String courseId,
    String customTestId,
    String title,
  )?
  renameHandler;

  final List<({String courseId, String customTestId, String title})>
  renameCalls = [];

  @override
  Future<List<CourseDto>> getCustomTestCourses({
    required int page,
    required int pageSize,
  }) async => const [];

  @override
  Future<CustomTestConfigDto> getCustomTestConfig(String courseId) =>
      throw UnimplementedError();

  @override
  Future<AttemptDto> generateCustomExam(
    CustomExamGenerationRequestDto request,
  ) => throw UnimplementedError();

  @override
  Future<List<CustomExamAttemptDto>> getCustomTestHistory(
    String courseId,
  ) async {
    if (historyHandler != null) {
      return historyHandler!(courseId);
    }
    return _history;
  }

  @override
  Future<CustomExamAttemptDto> renameCustomTest({
    required String courseId,
    required String customTestId,
    required String title,
  }) async {
    renameCalls.add((
      courseId: courseId,
      customTestId: customTestId,
      title: title,
    ));
    if (renameHandler != null) {
      return renameHandler!(courseId, customTestId, title);
    }
    return CustomExamAttemptDto(
      id: int.tryParse(customTestId) ?? 0,
      title: title,
      state: 'Completed',
    );
  }
}

void main() {
  group('CustomExamHistory.renameAttempt', () {
    const initialRunning = CustomExamAttemptDto(
      id: 1,
      userExamId: 101,
      title: 'Original Running Title',
      state: 'Running',
      remainingTime: '00:15:00',
      date: '2026-12-10T10:00:00Z',
      group: 'In progress',
      questionnaires: [
        CustomExamQuestionnaireDto(
          noOfQuestions: 10,
          difficultyLevel: ['Easy'],
          questionTypes: ['MCQ'],
        ),
      ],
    );

    test(
      'updates title via repository and preserves existing metadata when PATCH response is sparse',
      () async {
        final fakeRepo = _FakeCustomExamRepository(
          history: const [initialRunning],
          renameHandler: (courseId, customTestId, title) async =>
              CustomExamAttemptDto(
                id: int.parse(customTestId),
                title: title,
                // Simulate a sparse backend/mock response without group/date/running state.
                state: 'Completed',
              ),
        );

        final container = ProviderContainer(
          overrides: [customExamRepositoryProvider.overrideWithValue(fakeRepo)],
        );
        addTearDown(container.dispose);

        await container.read(customExamHistoryProvider('101').future);

        await container
            .read(customExamHistoryProvider('101').notifier)
            .renameAttempt(id: '1', newTitle: 'Renamed Title');

        final updated = container
            .read(customExamHistoryProvider('101'))
            .requireValue
            .single;
        expect(updated.title, 'Renamed Title');
        expect(updated.state, 'Running');
        expect(updated.group, 'In progress');
        expect(updated.date, '2026-12-10T10:00:00Z');
        expect(updated.questionnaires.length, 1);

        expect(fakeRepo.renameCalls, [
          (courseId: '101', customTestId: '1', title: 'Renamed Title'),
        ]);
      },
    );

    test(
      'preserves existing list state and rethrows on repository failure',
      () async {
        final fakeRepo = _FakeCustomExamRepository(
          history: const [initialRunning],
          renameHandler: (_, _, _) => throw Exception('Network error'),
        );

        final container = ProviderContainer(
          overrides: [customExamRepositoryProvider.overrideWithValue(fakeRepo)],
        );
        addTearDown(container.dispose);

        await container.read(customExamHistoryProvider('101').future);

        await expectLater(
          () => container
              .read(customExamHistoryProvider('101').notifier)
              .renameAttempt(id: '1', newTitle: 'Failed Rename'),
          throwsException,
        );

        final items = container
            .read(customExamHistoryProvider('101'))
            .requireValue;
        expect(items.single.title, 'Original Running Title');
      },
    );

    test(
      'invalidates provider as fallback when rename finishes while not loaded',
      () async {
        var fetchCount = 0;
        final fakeRepo = _FakeCustomExamRepository(
          historyHandler: (_) async {
            fetchCount++;
            if (fetchCount == 1) {
              throw Exception('Temporary load failure');
            }
            return [initialRunning.copyWith(title: 'Refreshed Title')];
          },
          renameHandler: (courseId, customTestId, title) async =>
              CustomExamAttemptDto(
                id: int.parse(customTestId),
                title: title,
                state: 'Running',
              ),
        );

        final container = ProviderContainer(
          overrides: [customExamRepositoryProvider.overrideWithValue(fakeRepo)],
        );
        addTearDown(container.dispose);

        // Keep provider alive across error and invalidation.
        final sub = container.listen(
          customExamHistoryProvider('101'),
          (_, _) {},
          fireImmediately: true,
        );
        addTearDown(sub.close);

        await expectLater(
          container.read(customExamHistoryProvider('101').future),
          throwsException,
        );
        expect(fetchCount, 1);

        await container
            .read(customExamHistoryProvider('101').notifier)
            .renameAttempt(id: '1', newTitle: 'Refreshed Title');

        final refreshed = await container.read(
          customExamHistoryProvider('101').future,
        );
        expect(fetchCount, 2);
        expect(refreshed.single.title, 'Refreshed Title');
      },
    );
  });
}
