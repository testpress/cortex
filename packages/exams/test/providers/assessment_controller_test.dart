import 'dart:async';

import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import 'package:exams/providers/assessment_controller.dart';
import 'package:exams/providers/exam_providers.dart';
import 'package:exams/repositories/exam_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeExamRepository extends Fake implements ExamRepository {
  final _controller = StreamController<ExamAttemptState>.broadcast();
  ExamAttemptState _state;

  _FakeExamRepository(this._state);

  @override
  ExamAttemptState get state => _state;

  @override
  Stream<ExamAttemptState> get stateStream => _controller.stream;

  void emit(ExamAttemptState next) {
    _state = next;
    _controller.add(next);
  }

  void close() {
    _controller.close();
  }
}

class _FakeExamAttempt extends ExamAttempt {
  final _FakeExamRepository repo;
  bool shouldFailCheck = false;

  _FakeExamAttempt(this.repo);

  @override
  ExamAttemptState build() => repo.state;

  @override
  void updateLocalAnswer(String questionId, AnswerDto answer) {
    final next = state.copyWith(
      answers: {...state.answers, questionId: answer},
    );
    state = next;
    repo.emit(next);
  }

  @override
  Future<void> checkQuizAnswer(String questionId, AnswerDto answer) async {
    updateLocalAnswer(questionId, answer);
    if (shouldFailCheck) {
      throw StateError('Check failed');
    }
    final next = state.copyWith(
      checkedQuestions: {...state.checkedQuestions, questionId},
      quizReviews: {
        ...state.quizReviews,
        questionId: QuizReviewResultDto(
          questionId: questionId,
          selectedAnswers: answer.selectedOptions,
          correctAnswers: const ['1'],
          result: false,
        ),
      },
    );
    state = next;
    repo.emit(next);
  }

  @override
  void markQuestionAsChecked(String questionId) {
    final next = state.copyWith(
      checkedQuestions: {...state.checkedQuestions, questionId},
    );
    state = next;
    repo.emit(next);
  }

  @override
  void reset() {}
}

void main() {
  test(
    'skip -> check -> checked feedback flows through attempt hydration',
    () async {
      final repo = _FakeExamRepository(
        const ExamAttemptState(
          status: ExamAttemptStatus.inProgress,
          exam: ExamDto(
            id: 'e1',
            title: 'Quiz',
            duration: '00:10:00',
            questionCount: 1,
            attemptsUrl: '/attempts/',
            enableExplicitSkipOption: true,
          ),
          questions: [
            QuestionDto(
              id: 'q1',
              text: 'Question',
              type: 'singleSelect',
              options: [QuestionOptionDto(id: '1', text: 'Choice')],
              answerUrl: '',
              correctOptionIds: ['1'],
            ),
          ],
          isQuizMode: true,
        ),
      );
      addTearDown(repo.close);
      final fakeAttempt = _FakeExamAttempt(repo);

      final container = ProviderContainer(
        overrides: [
          examRepositoryProvider.overrideWithValue(repo),
          examAttemptProvider.overrideWith(() => fakeAttempt),
          lessonDetailProvider('e1').overrideWith((ref) => Stream.value(null)),
        ],
      );
      addTearDown(container.dispose);

      const param = AssessmentParam(assessmentId: 'e1');
      final attemptSub = container.listen(examAttemptProvider, (_, _) {});
      addTearDown(attemptSub.close);
      final sub = container.listen(
        assessmentControllerProvider(param),
        (_, _) {},
      );
      addTearDown(sub.close);

      repo.emit(repo.state);
      await Future<void>.delayed(Duration.zero);

      final controller = container.read(
        assessmentControllerProvider(param).notifier,
      );
      final question = container
          .read(assessmentControllerProvider(param))
          .questions
          .single;

      controller.toggleExplicitSkip(question);
      await Future<void>.delayed(Duration.zero);
      var qState = container
          .read(assessmentControllerProvider(param))
          .stateFor('q1');
      expect(qState.explicitlySkipped, isTrue);
      expect(qState.isChecked, isFalse);

      fakeAttempt.shouldFailCheck = true;
      await expectLater(controller.checkAnswer('q1'), throwsStateError);
      await Future<void>.delayed(Duration.zero);
      qState = container
          .read(assessmentControllerProvider(param))
          .stateFor('q1');
      expect(qState.isChecked, isFalse);

      fakeAttempt.shouldFailCheck = false;
      await controller.checkAnswer('q1');
      await Future<void>.delayed(Duration.zero);
      qState = container
          .read(assessmentControllerProvider(param))
          .stateFor('q1');
      expect(qState.explicitlySkipped, isTrue);
      expect(qState.isChecked, isTrue);
      expect(
        container
            .read(assessmentControllerProvider(param))
            .isAnswerCorrect(question),
        isFalse,
      );
    },
  );
}
