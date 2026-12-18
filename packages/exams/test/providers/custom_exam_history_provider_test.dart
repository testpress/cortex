import 'package:core/data/data.dart';
import 'package:exams/providers/custom_exam_history_provider.dart';
import 'package:exams/repositories/custom_exam_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

class _MockCustomExamRepository extends Mock implements CustomExamRepository {
  @override
  Future<List<CustomExamAttemptDto>> getCustomTestHistory(String courseId) =>
      super.noSuchMethod(
        Invocation.method(#getCustomTestHistory, [courseId]),
        returnValue: Future.value(const <CustomExamAttemptDto>[]),
      );

  @override
  Future<CustomExamAttemptDto> renameCustomTest({
    required String courseId,
    required String customTestId,
    required String title,
  }) => super.noSuchMethod(
    Invocation.method(#renameCustomTest, const [], {
      #courseId: courseId,
      #customTestId: customTestId,
      #title: title,
    }),
    returnValue: Future.value(
      const CustomExamAttemptDto(id: 0, title: '', state: 'Completed'),
    ),
  );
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
        final mockRepo = _MockCustomExamRepository();
        when(
          mockRepo.getCustomTestHistory('101'),
        ).thenAnswer((_) async => const [initialRunning]);
        when(
          mockRepo.renameCustomTest(
            courseId: '101',
            customTestId: '1',
            title: 'Renamed Title',
          ),
        ).thenAnswer(
          (_) async => const CustomExamAttemptDto(
            id: 1,
            title: 'Renamed Title',
            // Simulate a sparse backend/mock response without group/date/running state.
            state: 'Completed',
          ),
        );

        final container = ProviderContainer(
          overrides: [customExamRepositoryProvider.overrideWithValue(mockRepo)],
        );
        addTearDown(container.dispose);

        await container.read(customExamHistoryProvider('101').future);

        await container
            .read(customExamHistoryProvider('101').notifier)
            .renameAttempt(id: '1', newTitle: 'Renamed Title');

        final state = container.read(customExamHistoryProvider('101'));
        final updated = state.requireValue.single;
        expect(updated.title, 'Renamed Title');
        expect(updated.state, 'Running');
        expect(updated.group, 'In progress');
        expect(updated.date, '2026-12-10T10:00:00Z');
        expect(updated.questionnaires.length, 1);

        verify(
          mockRepo.renameCustomTest(
            courseId: '101',
            customTestId: '1',
            title: 'Renamed Title',
          ),
        ).called(1);
      },
    );

    test(
      'preserves existing list state and rethrows on repository failure',
      () async {
        final mockRepo = _MockCustomExamRepository();
        when(
          mockRepo.getCustomTestHistory('101'),
        ).thenAnswer((_) async => const [initialRunning]);
        when(
          mockRepo.renameCustomTest(
            courseId: '101',
            customTestId: '1',
            title: 'Failed Rename',
          ),
        ).thenThrow(Exception('Network error'));

        final container = ProviderContainer(
          overrides: [customExamRepositoryProvider.overrideWithValue(mockRepo)],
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
  });
}
