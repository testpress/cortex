import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:exams/providers/exam_providers.dart';
import 'package:exams/repositories/custom_exam_repository.dart';
import 'package:exams/repositories/exam_repository.dart';
import 'package:exams/screens/custom_exam_history_screen.dart';
import 'package:exams/widgets/custom_exam_history/custom_exam_options_sheet.dart';
import 'package:exams/screens/review_analytics/review_analytics_screen.dart';
import 'package:exams/screens/review_analytics/widgets/metrics_grid.dart';

class _FakeReviewExamRepository extends Fake implements ExamRepository {
  @override
  Future<List<SubjectAnalyticsDto>> getSubjectAnalytics(String url) async =>
      const [];
}

class _FakeCustomExamRepository implements CustomExamRepository {
  _FakeCustomExamRepository({
    this.attempts = _kSampleAttempts,
    this.shouldThrow = false,
    this.throwOnRename = false,
  });

  final List<CustomExamAttemptDto> attempts;
  final bool shouldThrow;
  final bool throwOnRename;
  final List<({String courseId, String customTestId, String title})>
  renameCalls = [];

  @override
  Future<List<CustomExamAttemptDto>> getCustomTestHistory(
    String courseId,
  ) async {
    if (shouldThrow) throw Exception('Network error');
    return attempts;
  }

  @override
  Future<CustomTestConfigDto> getCustomTestConfig(String courseId) async {
    throw UnimplementedError();
  }

  @override
  Future<List<CourseDto>> getCustomTestCourses({
    required int page,
    required int pageSize,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<AttemptDto> generateCustomExam(
    CustomExamGenerationRequestDto request,
  ) async {
    return const AttemptDto(id: 1001, state: 'Running');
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
    if (throwOnRename) {
      throw Exception('Rename failed');
    }
    final existing = attempts.firstWhere(
      (item) => item.id.toString() == customTestId,
      orElse: () => CustomExamAttemptDto(
        id: int.tryParse(customTestId) ?? 0,
        title: title,
        state: 'Running',
      ),
    );
    return existing.copyWith(title: title);
  }
}

const _kSampleAttempts = [
  CustomExamAttemptDto(
    id: 1,
    title: 'Physics revision',
    state: 'Running',
    remainingTime: '18:32',
    date: 'Today, 3:40 PM',
    group: 'In progress',
    questionnaires: [
      CustomExamQuestionnaireDto(
        noOfQuestions: 20,
        difficultyLevel: ['Easy', 'Medium'],
        questionTypes: ['MCQ'],
      ),
      CustomExamQuestionnaireDto(
        noOfQuestions: 10,
        difficultyLevel: ['Easy'],
        questionTypes: ['MCQ'],
      ),
    ],
  ),
  CustomExamAttemptDto(
    id: 2,
    title: 'Nov 26, 2026 C',
    state: 'Running',
    remainingTime: '42:10',
    date: 'Yesterday, 7:15 PM',
    group: 'In progress',
    questionnaires: [
      CustomExamQuestionnaireDto(
        noOfQuestions: 15,
        difficultyLevel: ['Hard'],
        questionTypes: ['MCQ', 'Short Answer'],
      ),
    ],
  ),
  CustomExamAttemptDto(
    id: 3,
    title: 'Nov 25, 2026 B',
    state: 'Completed',
    score: '12.50',
    correctCount: 9,
    incorrectCount: 4,
    date: '25 Nov',
    group: 'This week',
    questionnaires: [
      CustomExamQuestionnaireDto(
        noOfQuestions: 15,
        difficultyLevel: ['Medium'],
        questionTypes: ['MCQ'],
      ),
    ],
  ),
  CustomExamAttemptDto(
    id: 4,
    title: 'Organic chemistry practice',
    state: 'Completed',
    score: '18.00',
    correctCount: 18,
    incorrectCount: 5,
    date: '24 Nov',
    group: 'This week',
    questionnaires: [
      CustomExamQuestionnaireDto(
        noOfQuestions: 25,
        difficultyLevel: ['Easy', 'Medium'],
        questionTypes: ['MCQ'],
      ),
    ],
  ),
  CustomExamAttemptDto(
    id: 5,
    title: 'Nov 23, 2026 A',
    state: 'Completed',
    score: '3.00',
    correctCount: 5,
    incorrectCount: 8,
    date: '23 Nov',
    group: 'This week',
    questionnaires: [
      CustomExamQuestionnaireDto(
        noOfQuestions: 15,
        difficultyLevel: ['Hard'],
        questionTypes: ['MCQ', 'Short Answer'],
      ),
    ],
  ),
  CustomExamAttemptDto(
    id: 6,
    title: 'Full syllabus mock',
    state: 'Completed',
    score: '96.00',
    correctCount: 30,
    incorrectCount: 12,
    date: '14 Nov',
    group: 'Earlier in November',
    questionnaires: [
      CustomExamQuestionnaireDto(
        noOfQuestions: 30,
        difficultyLevel: ['Easy', 'Medium'],
        questionTypes: ['MCQ'],
      ),
      CustomExamQuestionnaireDto(
        noOfQuestions: 20,
        difficultyLevel: ['Hard'],
        questionTypes: ['Short Answer'],
      ),
    ],
  ),
  CustomExamAttemptDto(
    id: 7,
    title: 'Nov 9, 2026 A',
    state: 'Completed',
    score: '6.00',
    correctCount: 6,
    incorrectCount: 2,
    date: '9 Nov',
    group: 'Earlier in November',
    questionnaires: [
      CustomExamQuestionnaireDto(
        noOfQuestions: 10,
        difficultyLevel: ['Easy'],
        questionTypes: ['MCQ'],
      ),
    ],
  ),
  CustomExamAttemptDto(
    id: 8,
    title: 'Kinematics drill',
    state: 'Completed',
    score: '14.00',
    correctCount: 14,
    incorrectCount: 3,
    date: '28 Oct',
    group: 'October 2026',
    questionnaires: [
      CustomExamQuestionnaireDto(
        noOfQuestions: 20,
        difficultyLevel: ['Medium'],
        questionTypes: ['MCQ'],
      ),
    ],
  ),
];

void main() {
  Widget createWidgetUnderTest({
    CustomExamHistoryViewState? initialState,
    bool isDark = false,
    CustomExamRepository? repository,
  }) {
    final effectiveRepo = repository ?? _FakeCustomExamRepository();
    return ProviderScope(
      overrides: [
        customExamRepositoryProvider.overrideWithValue(effectiveRepo),
      ],
      child: DesignProvider(
        config: isDark ? DesignConfig.dark() : DesignConfig.light(),
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              return WidgetsApp(
                color: const Color(0xFF000000),
                locale: const Locale('en'),
                localizationsDelegates: LocalizationProvider.delegates,
                pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
                  settings: settings,
                  pageBuilder: (ctx, anim1, anim2) => builder(ctx),
                ),
                home: CustomExamHistoryScreen(
                  courseId: '101',
                  initialState: initialState,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  group('CustomExamHistoryScreen Approved Design Tests', () {
    testWidgets('renders header, groups, running cards, and completed cards', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360 * 3, 1200 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('Custom exam history'), findsOneWidget);
      expect(find.text('In progress'), findsOneWidget);
      expect(find.text('This week'), findsOneWidget);
      expect(find.text('Physics revision'), findsOneWidget);
      expect(find.text('18:32 left'), findsOneWidget);
      expect(find.text('Resume'), findsWidgets);
      expect(find.text('Nov 25, 2026 B'), findsOneWidget);
      expect(find.text('Accuracy'), findsWidgets);
      expect(find.text('Correct'), findsWidgets);

      await tester.scrollUntilVisible(
        find.text("That's all your custom exams"),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text("That's all your custom exams"), findsOneWidget);
    });

    testWidgets('renders empty state correctly', (tester) async {
      await tester.pumpWidget(
        createWidgetUnderTest(
          repository: _FakeCustomExamRepository(attempts: const []),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No custom exams yet'), findsOneWidget);
      expect(
        find.text('Custom exams you take in this course will show up here.'),
        findsOneWidget,
      );
      expect(find.text('Create custom exam'), findsOneWidget);
    });

    testWidgets('renders error state correctly', (tester) async {
      await tester.pumpWidget(
        createWidgetUnderTest(
          repository: _FakeCustomExamRepository(shouldThrow: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load your attempts"), findsOneWidget);
      expect(
        find.text('Check your internet connection and try again.'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('renders loading skeleton correctly', (tester) async {
      await tester.pumpWidget(
        createWidgetUnderTest(initialState: CustomExamHistoryViewState.loading),
      );
      await tester.pump();

      expect(find.text('Custom exam history'), findsOneWidget);
      expect(find.text('In progress'), findsNothing);
    });

    testWidgets(
      'opens more options sheet for completed attempt with Review, Retake, Rename',
      (tester) async {
        tester.view.physicalSize = const Size(360 * 3, 1000 * 3);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        final moreButtons = find.byWidgetPredicate(
          (widget) =>
              widget is AppIconButton &&
              widget.accessibilityLabel == 'More options',
        );
        expect(moreButtons, findsWidgets);

        // Tap the third more button (completed attempt Nov 25, 2026 B)
        await tester.tap(moreButtons.at(2));
        await tester.pumpAndSettle();

        expect(find.text('Review'), findsOneWidget);
        expect(find.text('Retake'), findsOneWidget);
        expect(find.text('Rename'), findsOneWidget);
      },
    );

    testWidgets(
      'options sheet uses floating rounded surface clear of bottom safe area',
      (tester) async {
        tester.view.physicalSize = const Size(360 * 3, 1000 * 3);
        tester.view.devicePixelRatio = 3.0;
        tester.view.viewPadding = const FakeViewPadding(bottom: 24 * 3);
        tester.view.padding = const FakeViewPadding(bottom: 24 * 3);
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.view.resetViewPadding();
          tester.view.resetPadding();
        });

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        final moreButtons = find.byWidgetPredicate(
          (widget) =>
              widget is AppIconButton &&
              widget.accessibilityLabel == 'More options',
        );
        await tester.tap(moreButtons.first);
        await tester.pumpAndSettle();

        final surfaceFinder = find.descendant(
          of: find.byType(CustomExamOptionsSheet),
          matching: find.byType(AppBottomSurface),
        );
        expect(surfaceFinder, findsOneWidget);

        final cardFinder = find.byKey(CustomExamOptionsSheet.cardKey);
        expect(cardFinder, findsOneWidget);

        final design = Design.of(tester.element(cardFinder));
        final cardWidget = tester.widget<Container>(cardFinder);
        expect(
          cardWidget.decoration,
          BoxDecoration(
            color: design.colors.card,
            borderRadius: BorderRadius.all(Radius.circular(design.radius.xxl)),
            boxShadow: design.shadows.floating,
          ),
        );

        final cardRect = tester.getRect(cardFinder);
        final expectedGap = AppBottomSurface.floatingBottomGap(
          tester.element(surfaceFinder),
        );
        expect(expectedGap, 24.0);
        expect(cardRect.bottom, 1000 - expectedGap);
      },
    );

    testWidgets(
      'options sheet applies minimum floating bottom gap without system inset',
      (tester) async {
        tester.view.physicalSize = const Size(360 * 3, 1000 * 3);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        final moreButtons = find.byWidgetPredicate(
          (widget) =>
              widget is AppIconButton &&
              widget.accessibilityLabel == 'More options',
        );
        await tester.tap(moreButtons.first);
        await tester.pumpAndSettle();

        final cardFinder = find.byKey(CustomExamOptionsSheet.cardKey);
        expect(cardFinder, findsOneWidget);

        final design = Design.of(tester.element(cardFinder));
        final cardRect = tester.getRect(cardFinder);
        expect(cardRect.bottom, 1000 - design.spacing.md);
      },
    );

    testWidgets('tapping Retake opens confirmation dialog', (tester) async {
      tester.view.physicalSize = const Size(360 * 3, 1000 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      final moreButtons = find.byWidgetPredicate(
        (widget) =>
            widget is AppIconButton &&
            widget.accessibilityLabel == 'More options',
      );
      await tester.tap(moreButtons.at(2));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Retake'));
      await tester.pumpAndSettle();

      expect(find.text('Retake this exam?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('tapping Rename opens rename dialog with text field', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360 * 3, 1000 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      final moreButtons = find.byWidgetPredicate(
        (widget) =>
            widget is AppIconButton &&
            widget.accessibilityLabel == 'More options',
      );
      await tester.tap(moreButtons.at(0));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();

      expect(find.text('Rename exam'), findsWidgets);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('renders seamlessly in dark mode', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(isDark: true));
      await tester.pumpAndSettle();

      expect(find.text('Custom exam history'), findsOneWidget);
      expect(find.text('Physics revision'), findsOneWidget);
    });

    testWidgets(
      'resolves localized fallback title without ID and fallback group in UI',
      (tester) async {
        const attemptsWithMissingFields = [
          CustomExamAttemptDto(
            id: 42,
            title: '',
            state: 'Running',
            remainingTime: '00:10:00',
            date: '2026-11-26T15:40:00',
            questionnaires: [
              CustomExamQuestionnaireDto(
                noOfQuestions: 10,
                difficultyLevel: ['E'],
              ),
            ],
          ),
          CustomExamAttemptDto(
            id: 43,
            title: '',
            state: 'Completed',
            correctCount: 8,
            incorrectCount: 2,
            date: '25 Nov',
            questionnaires: [
              CustomExamQuestionnaireDto(
                noOfQuestions: 10,
                difficultyLevel: ['M'],
              ),
            ],
          ),
        ];

        await tester.pumpWidget(
          createWidgetUnderTest(
            repository: _FakeCustomExamRepository(
              attempts: attemptsWithMissingFields,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('In progress'), findsOneWidget);
        expect(find.text('This week'), findsOneWidget);
        expect(find.text('Custom Exam'), findsNWidgets(2));
        expect(find.textContaining('42'), findsNothing);
        expect(find.textContaining('43'), findsNothing);
        expect(find.text('10:00 left'), findsOneWidget);
        expect(find.text('25 Nov'), findsOneWidget);
      },
    );

    testWidgets(
      'persists rename via repository and updates UI title on success',
      (tester) async {
        tester.view.physicalSize = const Size(360 * 3, 1000 * 3);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final repo = _FakeCustomExamRepository();
        await tester.pumpWidget(createWidgetUnderTest(repository: repo));
        await tester.pumpAndSettle();

        final moreButtons = find.byWidgetPredicate(
          (widget) =>
              widget is AppIconButton &&
              widget.accessibilityLabel == 'More options',
        );
        await tester.tap(moreButtons.first);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Rename'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(EditableText), 'Updated Mock Title');
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(repo.renameCalls, hasLength(1));
        expect(repo.renameCalls.single.customTestId, '1');
        expect(repo.renameCalls.single.title, 'Updated Mock Title');
        expect(find.text('Updated Mock Title'), findsOneWidget);
        expect(find.text('Exam renamed'), findsOneWidget);

        // Let AppToast (FToast 2.5s timer) finish cleanly before teardown.
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'keeps original title and shows error toast when rename fails',
      (tester) async {
        tester.view.physicalSize = const Size(360 * 3, 1000 * 3);
        tester.view.devicePixelRatio = 3.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final repo = _FakeCustomExamRepository(throwOnRename: true);
        await tester.pumpWidget(createWidgetUnderTest(repository: repo));
        await tester.pumpAndSettle();

        final moreButtons = find.byWidgetPredicate(
          (widget) =>
              widget is AppIconButton &&
              widget.accessibilityLabel == 'More options',
        );
        await tester.tap(moreButtons.first);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Rename'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(EditableText), 'Will Fail');
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(repo.renameCalls, hasLength(1));
        expect(find.text('Physics revision'), findsOneWidget);
        expect(find.text('Will Fail'), findsNothing);
        expect(
          find.text('Failed to rename exam. Please try again.'),
          findsOneWidget,
        );

        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'ReviewAnalyticsScreen renders attempt metrics with empty questions and attemptStates',
      (tester) async {
        final completedAttempt = _kSampleAttempts[3].toAttemptDto();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              examRepositoryProvider.overrideWithValue(
                _FakeReviewExamRepository(),
              ),
            ],
            child: DesignProvider(
              config: DesignConfig.light(),
              child: LocalizationProvider(
                child: WidgetsApp(
                  color: const Color(0xFF000000),
                  locale: const Locale('en'),
                  localizationsDelegates: LocalizationProvider.delegates,
                  pageRouteBuilder: <T>(settings, builder) =>
                      PageRouteBuilder<T>(
                        settings: settings,
                        pageBuilder: (ctx, anim1, anim2) => builder(ctx),
                      ),
                  home: ReviewAnalyticsScreen(
                    testId: _kSampleAttempts[3].reviewId.toString(),
                    assessmentTitle: _kSampleAttempts[3].title,
                    attempt: completedAttempt,
                    questions: const [],
                    attemptStates: const {},
                    onBack: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Organic chemistry practice'),
          findsOneWidget,
        );
        expect(find.text('Performance Overview'), findsOneWidget);
        expect(find.byType(MetricsGrid), findsOneWidget);
        expect(find.textContaining('18'), findsWidgets);
        expect(find.byType(AppLoadingIndicator), findsNothing);
      },
    );
  });
}
