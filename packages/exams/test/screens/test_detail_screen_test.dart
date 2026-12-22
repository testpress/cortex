import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:exams/screens/test_detail_screen.dart';
import 'package:exams/repositories/exam_repository.dart';
import 'package:exams/providers/exam_providers.dart';
import 'package:exams/widgets/test_detail/nav_button.dart';
import 'package:exams/widgets/test_detail/pause_confirmation_dialog.dart';
import 'package:exams/widgets/test_detail/test_question_card.dart';
import 'package:exams/widgets/test_detail/submit_confirmation_dialog.dart';

class FakeExamRepository implements ExamRepository {
  @override
  final Stream<ExamAttemptState> stateStream;
  @override
  final ExamAttemptState state;
  AnswerDto? lastSubmittedAnswer;
  AnswerDto? lastLocalAnswer;
  AnswerDto? lastCheckedAnswer;
  String? reloadedAnswerId;
  Future<void>? pendingSave;
  final startedCourseExams = <ExamDto>[];

  FakeExamRepository(this.state, {Stream<ExamAttemptState>? updates})
    : stateStream = updates ?? Stream.value(state);

  @override
  Stream<ExamAttemptState> watchState() => stateStream;

  @override
  void reset() {}

  @override
  Future<List<AttemptDto>> getAttempts(String attemptsUrl) async => [];

  @override
  Future<void> startStandaloneExam(
    ExamDto exam, {
    bool isQuizMode = false,
    bool isPartial = false,
    bool isCustomTest = false,
  }) async {}

  @override
  Future<void> startCourseLinkedExam(
    ExamDto exam,
    String contentAttemptsUrl, {
    bool isQuizMode = false,
    bool isPartial = false,
    bool isCustomTest = false,
  }) async {
    startedCourseExams.add(exam);
  }

  @override
  Future<void> startCustomExam(
    AttemptDto attempt, {
    bool isCustomTest = true,
    bool isQuizMode = false,
    bool isResume = false,
  }) async {}

  @override
  Future<void> stopCountdown() async {}

  @override
  void stopHeartbeat() {}

  @override
  Future<void> switchSection(int index) async {}

  @override
  Future<void> reloadAnswerFiles(QuestionDto question) async {
    reloadedAnswerId = question.id;
  }

  @override
  Future<String> uploadAnswerFile(File file) async =>
      throw UnimplementedError();

  @override
  Future<void> submitAnswer(String questionId, AnswerDto answer) async {
    lastSubmittedAnswer = answer;
    await pendingSave;
  }

  @override
  void updateLocalAnswer(String questionId, AnswerDto answer) {
    lastLocalAnswer = answer;
  }

  @override
  Future<void> checkQuizAnswer(String questionId, AnswerDto answer) async {
    lastCheckedAnswer = answer;
  }

  @override
  void updateShortText(String questionId, String text) {}

  @override
  void updateEssayText(String questionId, String text) {}

  @override
  void markQuestionAsChecked(String questionId) {}

  @override
  Future<void> endExam() async {}

  @override
  Future<void> pauseExam() async {}

  @override
  Future<bool> getExamShowAnalytics(String contentId) async => false;

  @override
  Future<List<ReviewItemDto>> getReviewItems(String reviewUrl) async => [];

  @override
  Future<List<SubjectAnalyticsDto>> getSubjectAnalytics(
    String analyticsUrl,
  ) async => [];

  @override
  Future<void> reportQuestion({
    required String questionId,
    required int type,
    String? description,
    int? examId,
  }) async {}
}

void main() {
  const testId = '45684';

  final List<SectionDto> sections = [
    const SectionDto(
      id: 's1',
      name: 'Reasoning',
      state: 'Completed',
      duration: '0:25:00',
      order: 0,
    ),
    const SectionDto(
      id: 's2',
      name: 'Quantitative',
      state: 'Running',
      duration: '0:20:00',
      order: 1,
    ),
  ];

  final List<QuestionDto> questions = [
    const QuestionDto(
      id: 'q1',
      text: 'Final Question of QA',
      type: 'singleSelect',
      answerUrl: '/answers/1/',
      sectionName: 'Quantitative',
      order: 0,
      subject: 'QA',
      options: [
        QuestionOptionDto(id: 'opt1', text: 'Option A'),
        QuestionOptionDto(id: 'opt2', text: 'Option B'),
      ],
    ),
  ];

  ExamAttemptState buildAttemptState({
    required bool allowPreemptiveSectionEnding,
    int currentSectionIndex = 1,
  }) {
    return ExamAttemptState(
      status: ExamAttemptStatus.inProgress,
      exam: ExamDto(
        id: testId,
        title: 'RRB CLERK PRELIMS',
        duration: '0:45:00',
        questionCount: 1,
        attemptsUrl: '/attempts/',
        allowPreemptiveSectionEnding: allowPreemptiveSectionEnding,
      ),
      attempt: AttemptDto(
        id: 101,
        sections: sections,
        remainingTime: '0:15:00',
        totalQuestions: 1,
      ),
      sections: sections,
      currentSectionIndex: currentSectionIndex,
      questions: questions,
      currentQuestionIndex: 0,
      remainingSeconds: 900,
    );
  }

  Widget createWidgetUnderTest(
    ExamAttemptState attemptState, {
    FakeExamRepository? repository,
    LessonDto? cachedLesson,
    Future<LessonDto?>? freshLesson,
    bool withNavigator = false,
  }) {
    final player = TestDetailScreen(
      testId: testId,
      lesson: cachedLesson,
      onClose: () {},
    );
    return ProviderScope(
      overrides: [
        examRepositoryProvider.overrideWithValue(
          repository ?? FakeExamRepository(attemptState),
        ),
        if (freshLesson != null)
          onlineExamLessonProvider(testId).overrideWith((ref) => freshLesson),
      ],
      child: WidgetsApp(
        color: const Color(0xFF000000),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, _) => Directionality(
          textDirection: TextDirection.ltr,
          child: DesignProvider(
            config: DesignConfig.light(),
            child: withNavigator
                ? Navigator(
                    onGenerateRoute: (_) => PageRouteBuilder<void>(
                      pageBuilder: (_, _, _) => player,
                    ),
                  )
                : player,
          ),
        ),
      ),
    );
  }

  testWidgets(
    'skip is gated by exam settings and submits an empty choice list',
    (tester) async {
      final state = buildAttemptState(allowPreemptiveSectionEnding: false);
      await tester.pumpWidget(createWidgetUnderTest(state));
      await tester.pumpAndSettle();
      expect(find.text('Skip This Question'), findsNothing);

      final enabled = state.copyWith(
        exam: state.exam!.copyWith(enableExplicitSkipOption: true),
      );
      final repository = FakeExamRepository(enabled);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        createWidgetUnderTest(enabled, repository: repository),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip This Question'));
      expect(
        repository.lastSubmittedAnswer?.toJson(),
        containsPair('explicitly_skipped', true),
      );
      expect(repository.lastSubmittedAnswer?.selectedAnswers, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('clearing a resumed skip explicitly clears the API flag', (
    tester,
  ) async {
    final state = buildAttemptState(allowPreemptiveSectionEnding: false);
    final resumed = state.copyWith(
      exam: state.exam!.copyWith(enableExplicitSkipOption: true),
      answers: {
        'q1': AnswerDto(
          questionId: 'q1',
          selectedOptions: [],
          explicitlySkipped: true,
        ),
      },
    );
    final repository = FakeExamRepository(resumed);
    await tester.pumpWidget(
      createWidgetUnderTest(resumed, repository: repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear Response'));
    expect(
      repository.lastSubmittedAnswer?.toJson(),
      containsPair('explicitly_skipped', false),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('quiz skips are sent when the learner checks the response', (
    tester,
  ) async {
    final state = buildAttemptState(allowPreemptiveSectionEnding: false);
    final quiz = state.copyWith(
      exam: state.exam!.copyWith(enableExplicitSkipOption: true),
      isQuizMode: true,
    );
    final updates = StreamController<ExamAttemptState>.broadcast();
    addTearDown(updates.close);
    final repository = FakeExamRepository(quiz, updates: updates.stream);
    await tester.pumpWidget(
      createWidgetUnderTest(quiz, repository: repository),
    );
    updates.add(quiz);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip This Question'));
    final answer = repository.lastLocalAnswer!;
    expect(answer.explicitlySkipped, isTrue);
    expect(repository.lastSubmittedAnswer, isNull);
    updates.add(quiz.copyWith(answers: {'q1': answer}));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Check'));
    expect(repository.lastCheckedAnswer?.explicitlySkipped, isTrue);
    expect(repository.lastCheckedAnswer?.selectedAnswers, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('language icon switches content while keeping the answer', (
    tester,
  ) async {
    final answer = AnswerDto(
      questionId: 'q1',
      selectedOptions: ['opt1'],
      isMarked: true,
    );
    final state = buildAttemptState(allowPreemptiveSectionEnding: true)
        .copyWith(
          questionLanguages: {'en', 'hi'},
          questions: [
            questions.single.copyWith(
              language: 'en',
              translations: [
                const QuestionDto(
                  id: '',
                  language: 'hi',
                  text: 'प्रश्न',
                  type: 'singleSelect',
                  answerUrl: '',
                  options: [QuestionOptionDto(id: 'opt1', text: 'विकल्प')],
                ),
              ],
            ),
          ],
          answers: {'q1': answer},
        );
    final repository = FakeExamRepository(state);

    await tester.pumpWidget(
      createWidgetUnderTest(state, repository: repository, withNavigator: true),
    );
    await tester.pumpAndSettle();
    final timer = find.text('15:00');
    final languageIcon = find.byIcon(LucideIcons.languages);
    expect(
      tester.widget<Icon>(languageIcon).size,
      Design.of(tester.element(languageIcon)).iconSize.action,
    );
    expect(
      tester.getCenter(languageIcon).dx,
      greaterThan(tester.getTopRight(timer).dx),
    );

    await tester.tap(languageIcon);
    await tester.pumpAndSettle();
    final pickerTitle = find.text('Choose exam language');
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Hindi'), findsOneWidget);
    await Navigator.of(tester.element(pickerTitle)).maybePop();
    await tester.pumpAndSettle();
    expect(pickerTitle, findsNothing);
    expect(find.byType(PauseConfirmationDialog), findsNothing);

    await tester.tap(languageIcon);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hindi'));
    await tester.pumpAndSettle();

    final card = tester.widget<TestQuestionCard>(find.byType(TestQuestionCard));
    expect(card.question.id, 'q1');
    expect(card.question.text, 'प्रश्न');
    expect(card.question.options.first.text, 'विकल्प');
    expect(card.answer, same(answer));
    expect(card.isMarked, isTrue);
    expect(repository.lastSubmittedAnswer, isNull);
    expect(timer, findsOneWidget);
  });

  testWidgets('starts an online exam with fresh timer and analytics settings', (
    tester,
  ) async {
    const state = ExamAttemptState();
    final repository = FakeExamRepository(state);
    final freshLesson = Completer<LessonDto?>();

    LessonDto lesson({
      required bool continuousTimer,
      required bool showAnalytics,
    }) => LessonDto.fromJson({
      'id': testId,
      'attempts_url': '/attempts/',
      'exam': {
        'id': 1,
        'title': 'Timer settings exam',
        'enforce_continuous_timer': continuousTimer,
        'show_analytics': showAnalytics,
      },
    });

    await tester.pumpWidget(
      createWidgetUnderTest(
        state,
        repository: repository,
        cachedLesson: lesson(continuousTimer: true, showAnalytics: false),
        freshLesson: freshLesson.future,
      ),
    );
    expect(repository.startedCourseExams, isEmpty);

    freshLesson.complete(lesson(continuousTimer: false, showAnalytics: true));
    await tester.pump();

    final exam = repository.startedCourseExams.single;
    expect(exam.enforceContinuousTimer, isFalse);
    expect(exam.showAnalytics, isTrue);
  });

  testWidgets('file questions allow an attachment when the answer is empty', (
    tester,
  ) async {
    final state = buildAttemptState(allowPreemptiveSectionEnding: true)
        .copyWith(
          questions: [questions.single.copyWith(type: 'fileUpload', files: [])],
          answers: {
            'q1': AnswerDto(questionId: 'q1', selectedOptions: [], files: []),
          },
        );

    await tester.pumpWidget(createWidgetUnderTest(state));
    await tester.pumpAndSettle();

    expect(find.text('Add file'), findsOneWidget);
  });

  testWidgets('unknown attachments allow retry but block edits', (
    tester,
  ) async {
    final state = buildAttemptState(
      allowPreemptiveSectionEnding: true,
    ).copyWith(questions: [questions.single.copyWith(type: 'fileUpload')]);
    final updates = StreamController<ExamAttemptState>.broadcast();
    addTearDown(updates.close);
    final repository = FakeExamRepository(state, updates: updates.stream);

    await tester.pumpWidget(
      createWidgetUnderTest(state, repository: repository),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add file'), findsNothing);
    final markButton = find.ancestor(
      of: find.text('Mark for Review'),
      matching: find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.button == true,
      ),
    );
    expect(tester.widget<Semantics>(markButton).properties.enabled, isFalse);
    expect(
      find.ancestor(
        of: find.text(
          'Failed to load data. Please check your connection and try again.',
        ),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.liveRegion == true,
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('Finish'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Retry'));
    await tester.pumpAndSettle();
    expect(repository.reloadedAnswerId, 'q1');
    expect(repository.lastSubmittedAnswer, isNull);

    updates.add(
      state.copyWith(
        answers: {
          'q1': AnswerDto(
            questionId: 'q1',
            selectedOptions: [],
            files: ['institute/demo/questions/saved.pdf'],
          ),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('File 1'), findsOneWidget);
    expect(find.text('Clear Response'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('a saved file uses Clear Response and hides Add file', (
    tester,
  ) async {
    const key = 'institute/demo/questions/response.pdf';
    final state = buildAttemptState(allowPreemptiveSectionEnding: true)
        .copyWith(
          questions: [questions.single.copyWith(type: 'fileUpload')],
          answers: {
            'q1': AnswerDto(
              questionId: 'q1',
              selectedOptions: const [],
              files: const [key],
            ),
          },
        );
    final repository = FakeExamRepository(state);

    await tester.pumpWidget(
      createWidgetUnderTest(state, repository: repository),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add file'), findsNothing);
    expect(find.text('File 1'), findsOneWidget);
    expect(find.text('Remove'), findsNothing);
    await tester.tap(find.text('Clear Response'));
    await tester.pumpAndSettle();

    expect(repository.lastSubmittedAnswer?.questionId, 'q1');
    expect(repository.lastSubmittedAnswer?.files, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('attachment lookup can retry while another answer saves', (
    tester,
  ) async {
    final state = buildAttemptState(allowPreemptiveSectionEnding: true)
        .copyWith(
          questions: [
            questions.single.copyWith(type: 'fileUpload'),
            questions.single.copyWith(id: 'q2', type: 'fileUpload'),
          ],
          answers: {
            'q1': AnswerDto(
              questionId: 'q1',
              selectedOptions: [],
              files: ['institute/demo/questions/saved.pdf'],
            ),
          },
        );
    final save = Completer<void>();
    final repository = FakeExamRepository(state)..pendingSave = save.future;

    await tester.pumpWidget(
      createWidgetUnderTest(state, repository: repository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Clear Response'));
    await tester.pump();
    expect(repository.lastSubmittedAnswer?.questionId, 'q1');
    await tester.tap(find.widgetWithText(NavButton, 'Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Retry'));
    await tester.pumpAndSettle();

    expect(repository.reloadedAnswerId, 'q2');
    save.complete();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  group('TestDetailScreen section lockdown wiring', () {
    testWidgets(
      'displays disabled Next Section button on intermediate section when allowPreemptiveSectionEnding is false',
      (WidgetTester tester) async {
        final state = buildAttemptState(
          allowPreemptiveSectionEnding: false,
          currentSectionIndex: 0, // First section (Reasoning)
        );

        await tester.pumpWidget(createWidgetUnderTest(state));
        await tester.pumpAndSettle();

        final nextSectionFinder = find.widgetWithText(
          NavButton,
          'Next Section',
        );
        expect(nextSectionFinder, findsOneWidget);

        final nextSectionButton = tester.widget<NavButton>(nextSectionFinder);
        expect(nextSectionButton.onTap, isNull);

        // Does not show Finish button on intermediate section
        expect(find.widgetWithText(NavButton, 'Finish'), findsNothing);
      },
    );

    testWidgets(
      'displays enabled Next Section button on intermediate section when allowPreemptiveSectionEnding is true',
      (WidgetTester tester) async {
        final state = buildAttemptState(
          allowPreemptiveSectionEnding: true,
          currentSectionIndex: 0, // First section (Reasoning)
        );

        await tester.pumpWidget(createWidgetUnderTest(state));
        await tester.pumpAndSettle();

        final nextSectionFinder = find.widgetWithText(
          NavButton,
          'Next Section',
        );
        expect(nextSectionFinder, findsOneWidget);

        final nextSectionButton = tester.widget<NavButton>(nextSectionFinder);
        expect(nextSectionButton.onTap, isNotNull);
      },
    );

    testWidgets(
      'disables Finish button on final section when allowPreemptiveSectionEnding is false',
      (WidgetTester tester) async {
        final state = buildAttemptState(
          allowPreemptiveSectionEnding: false,
          currentSectionIndex: 1, // Final section (Quantitative)
        );

        await tester.pumpWidget(createWidgetUnderTest(state));
        await tester.pumpAndSettle();

        final finishFinder = find.widgetWithText(NavButton, 'Finish');
        expect(finishFinder, findsOneWidget);

        final finishButton = tester.widget<NavButton>(finishFinder);
        expect(finishButton.onTap, isNull);

        // Tap does not open SubmitConfirmationDialog
        await tester.tap(finishFinder);
        await tester.pumpAndSettle();

        expect(find.byType(SubmitConfirmationDialog), findsNothing);
      },
    );

    testWidgets(
      'enables Finish button on final section when allowPreemptiveSectionEnding is true',
      (WidgetTester tester) async {
        final state = buildAttemptState(
          allowPreemptiveSectionEnding: true,
          currentSectionIndex: 1, // Final section (Quantitative)
        );

        await tester.pumpWidget(createWidgetUnderTest(state));
        await tester.pumpAndSettle();

        final finishFinder = find.widgetWithText(NavButton, 'Finish');
        expect(finishFinder, findsOneWidget);

        final finishButton = tester.widget<NavButton>(finishFinder);
        expect(finishButton.onTap, isNotNull);

        // Tap opens SubmitConfirmationDialog
        await tester.tap(finishFinder);
        await tester.pumpAndSettle();

        expect(find.byType(SubmitConfirmationDialog), findsOneWidget);
      },
    );
  });
}
