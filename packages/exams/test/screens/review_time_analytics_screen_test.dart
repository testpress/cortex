import 'package:core/core.dart';
import 'package:exams/exams.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _ReviewRepository extends Fake implements ExamRepository {
  final reviewUrls = <String>[];

  @override
  Future<List<SubjectAnalyticsDto>> getSubjectAnalytics(String url) async => [];

  @override
  Future<List<ReviewItemDto>> getReviewItems(String url) async {
    reviewUrls.add(url);
    return [
      ReviewItemDto.fromJson({
        'duration': 0,
        'average_duration': 12.25,
        'best_duration': 5,
        'result': 'Correct',
        'selected_answers': [11],
        'question': {
          'direction': '<p>Read the passage before answering.</p>',
          'question_html': '<p>Which sentence contains the grammar error?</p>',
          'percentage_got_correct': '92.91',
          'explanation_html': '<p>The verb must agree with the subject.</p>',
          'answers': [
            {
              'id': 11,
              'text_html': '<p>Correct choice</p>',
              'is_correct': true,
            },
            {'id': 12, 'text_html': '<p>Other choice</p>', 'is_correct': false},
          ],
        },
      }),
      ReviewItemDto.fromJson({
        'duration': 'NA',
        'average_duration': 90,
        'best_duration': 60,
        'result': 'Incorrect',
        'selected_answers': [21],
        'question': {
          'question_html': '<p>Which phrase completes the sentence?</p>',
          'answers': [
            {
              'id': 21,
              'text_html': '<p>Selected wrong choice</p>',
              'is_correct': false,
            },
            {
              'id': 22,
              'text_html': '<p>Unselected correct choice</p>',
              'is_correct': true,
            },
            {
              'id': 23,
              'text_html': '<p>Unselected wrong choice</p>',
              'is_correct': false,
            },
          ],
        },
      }),
      ReviewItemDto.fromJson({
        'result': 'Unanswered',
        'question': {'question_html': '<p>Choose the best answer.</p>'},
      }),
    ];
  }
}

void main() {
  const completedAttempt = AttemptDto(
    id: 9,
    userExamId: 42,
    state: 'Completed',
  );

  ExamDto parseExam([bool? showAnalytics]) {
    return LessonDto.fromJson({
      'id': 1,
      'exam': {'id': 2, 'show_analytics': ?showAnalytics},
    }).exam!;
  }

  GoRouter buildRouter(ExamDto exam, AttemptDto? attempt) {
    return GoRouter(
      initialLocation: '/review-analytics',
      routes: [
        GoRoute(
          path: '/review-analytics',
          builder: (context, _) => ReviewAnalyticsScreen(
            testId: exam.id,
            assessmentTitle: 'Practice exam',
            questions: const [],
            attemptStates: const {},
            attempt: attempt,
            exam: exam,
            onBack: () {},
          ),
          routes: [
            GoRoute(
              path: 'time-analytics',
              builder: (context, state) {
                final payload = state.extra as ReviewRoutePayload;
                return ReviewTimeAnalyticsScreen(
                  attempt: payload.attempt,
                  exam: payload.exam,
                  onBack: () => context.pop(),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget buildApp(GoRouter router, _ReviewRepository repository) {
    return ProviderScope(
      overrides: [examRepositoryProvider.overrideWithValue(repository)],
      child: WidgetsApp.router(
        color: const Color(0xFF000000),
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) =>
            DesignProvider(config: DesignConfig.light(), child: child!),
      ),
    );
  }

  testWidgets('shows timing summaries and expands one question at a time', (
    tester,
  ) async {
    final repository = _ReviewRepository();
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final router = buildRouter(parseExam(true).copyWith(), completedAttempt);
    addTearDown(router.dispose);

    await tester.pumpWidget(buildApp(router, repository));
    await tester.pumpAndSettle();
    expect(repository.reviewUrls, isEmpty);

    await tester.ensureVisible(find.text('Time Analytics'));
    await tester.tap(find.text('Time Analytics'));
    await tester.pumpAndSettle();

    expect(repository.reviewUrls, ['/api/v2.2.1/attempts/42/review/']);
    expect(find.text('Question 1'), findsOneWidget);
    expect(find.text('Question 2'), findsOneWidget);
    expect(find.text('0 s'), findsOneWidget);
    expect(find.text('12.25 s'), findsOneWidget);
    expect(find.text('5 s'), findsOneWidget);
    expect(find.text('1m 30s'), findsOneWidget);
    expect(find.text('1m 0s'), findsOneWidget);
    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('Incorrect'), findsOneWidget);
    expect(find.text('Question 3'), findsOneWidget);
    expect(find.text('Unanswered'), findsNothing);
    expect(find.text('Got correct'), findsNWidgets(3));
    expect(find.text('92.91%'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(6));
    expect(find.byType(AppHtmlV2), findsNothing);

    await tester.tap(find.text('Question 1'));
    await tester.pumpAndSettle();

    final passage = find.text(
      'Read the passage before answering.',
      findRichText: true,
    );
    expect(passage, findsOneWidget);
    expect(
      find.text(
        'Which sentence contains the grammar error?',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.text('Correct choice', findRichText: true), findsOneWidget);
    final tick = find.byIcon(LucideIcons.check);
    final cross = find.byIcon(LucideIcons.x);
    expect(tick, findsOneWidget);
    expect(cross, findsNothing);
    expect(find.text('Correct Answer:'), findsNothing);
    expect(find.text('Your Answer:'), findsNothing);
    expect(
      find.text('The verb must agree with the subject.', findRichText: true),
      findsOneWidget,
    );
    expect(find.byType(AppHtml), findsNothing);

    await tester.ensureVisible(find.text('Question 2'));
    await tester.tap(find.text('Question 2'));
    await tester.pumpAndSettle();

    expect(passage, findsNothing);
    expect(
      find.text('Which phrase completes the sentence?', findRichText: true),
      findsOneWidget,
    );
    expect(tick, findsOneWidget);
    expect(cross, findsOneWidget);
    final design = Design.of(tester.element(tick));
    expect(tester.widget<Icon>(tick).color, design.colors.success);
    expect(tester.widget<Icon>(cross).color, design.colors.error);
    final selectedAnswer = find.text(
      'Selected wrong choice',
      findRichText: true,
    );
    final correctAnswer = find.text(
      'Unselected correct choice',
      findRichText: true,
    );
    expect(
      tester.getCenter(cross).dx,
      greaterThan(tester.getCenter(selectedAnswer).dx),
    );
    expect(
      tester.getCenter(tick).dx,
      greaterThan(tester.getCenter(correctAnswer).dx),
    );

    await tester.tap(find.text('Question 2'));
    await tester.pumpAndSettle();
    expect(find.byType(AppHtmlV2), findsNothing);
    expect(repository.reviewUrls, hasLength(1));
  });

  testWidgets('hides time analytics when the exam lacks the flag', (
    tester,
  ) async {
    final repository = _ReviewRepository();
    final router = buildRouter(parseExam(), completedAttempt);
    addTearDown(router.dispose);

    await tester.pumpWidget(buildApp(router, repository));
    await tester.pumpAndSettle();

    expect(find.text('Time Analytics'), findsNothing);
    expect(repository.reviewUrls, isEmpty);
  });

  test('requires an explicitly enabled exam and a completed attempt', () {
    expect(
      ReviewTimeAnalyticsScreen.eligibleAttemptId(
        parseExam(false),
        completedAttempt,
      ),
      isNull,
    );
    expect(
      ReviewTimeAnalyticsScreen.eligibleAttemptId(
        parseExam(true),
        const AttemptDto(id: 42, state: 'Running'),
      ),
      isNull,
    );
    expect(ExamDto.fromJson(parseExam(true).toJson()).showAnalytics, isTrue);
  });
}
