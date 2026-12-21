import 'dart:async';

import 'package:exams/providers/exam_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import 'package:exams/repositories/exam_repository.dart';
import 'package:exams/screens/exam_prescreen.dart';
import 'package:exams/widgets/exam_prescreen_bottom_bar.dart';
import 'package:exams/widgets/exam_prescreen_action_button.dart';
import 'package:exams/widgets/offline_exam_action_button.dart';

class _IdleExamAttempt extends ExamAttempt {
  @override
  ExamAttemptState build() => const ExamAttemptState();

  @override
  void reset() {}
}

class _BilingualExamSource extends MockDataSource {
  final languages = Completer<Map<String, String>>();

  @override
  Future<Map<String, String>> getExamLanguages(String examSlug) async {
    expect(examSlug, 'practice');
    return languages.future;
  }
}

void main() {
  Widget buildAppWith(
    Widget child, {
    OfflineExamDownloadsTableData? offlineDownload,
    LessonDto? lesson,
    DataSource? dataSource,
    List<AttemptDto> attempts = const [],
  }) {
    return ProviderScope(
      overrides: [
        if (dataSource != null)
          dataSourceProvider.overrideWithValue(dataSource),
        examAttemptsProvider(
          ApiEndpoints.lessonAttempts('1'),
        ).overrideWith((r) async => attempts),
        if (lesson != null) ...[
          lessonDetailProvider(
            lesson.id,
          ).overrideWith((r) => Stream.value(lesson)),
          examAttemptProvider.overrideWith(_IdleExamAttempt.new),
        ],
        offlineExamDownloadProvider(
          '1',
        ).overrideWith((r) => Stream.value(offlineDownload)),
      ],
      child: WidgetsApp(
        color: const Color(0xFF000000),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, _) => Directionality(
          textDirection: TextDirection.ltr,
          child: DesignProvider(config: DesignConfig.light(), child: child),
        ),
      ),
    );
  }

  testWidgets('Retake actions stay visually steady while choosing a language', (
    tester,
  ) async {
    const lesson = LessonDto(
      id: '1',
      chapterId: '1',
      title: 'Practice exam',
      type: LessonType.test,
      progressStatus: LessonProgressStatus.completed,
      duration: '',
      isLocked: false,
      orderIndex: 1,
      isDetailFetched: true,
      exam: ExamDto(
        id: '1',
        slug: 'practice',
        title: 'Practice exam',
        duration: '01:00:00',
        questionCount: 2,
        attemptsUrl: '',
      ),
    );
    String? selected;
    var starts = 0;
    final dataSource = _BilingualExamSource();
    await tester.pumpWidget(
      buildAppWith(
        Navigator(
          onGenerateRoute: (_) => PageRouteBuilder<void>(
            pageBuilder: (context, _, _) => ExamPrescreen(
              testId: lesson.id,
              lesson: lesson,
              onClose: () {},
              onStartAttempt:
                  (mode, {isOffline = false, isPartial = false}) async {
                    starts++;
                    expect(isPartial, isTrue);
                    expect(isOffline, isFalse);
                    selected = ProviderScope.containerOf(
                      context,
                    ).read(examQuestionLanguageProvider(lesson.id)).selected;
                  },
            ),
          ),
        ),
        lesson: lesson,
        dataSource: dataSource,
        attempts: const [AttemptDto(state: 'Completed')],
      ),
    );
    await tester.pumpAndSettle();

    final retakeIncorrect = find.widgetWithText(AppButton, 'Retake Incorrect');
    final design = Design.of(tester.element(retakeIncorrect));
    await tester.tap(find.widgetWithText(AppButton, 'Retake'));
    await tester.pump();

    final button = tester.widget<AppButton>(retakeIncorrect);
    expect(button.backgroundColor, design.colors.primary);
    expect(button.foregroundColor, design.colors.onPrimary);
    expect(button.onPressed, isNull);

    dataSource.languages.complete({'en': 'English', 'hi': 'Hindi (India)'});
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(starts, 0);

    await tester.tap(find.text('Retake Incorrect'));
    await tester.pumpAndSettle();
    expect(find.text('Choose exam language'), findsOneWidget);

    await tester.tap(find.text('Hindi (India)'));
    await tester.pumpAndSettle();
    expect(starts, 0);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Choose exam language'), findsNothing);
    expect(starts, 0);

    await tester.tap(find.text('Retake Incorrect'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hindi (India)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Retake Incorrect').hitTestable());
    await tester.pumpAndSettle();
    expect(starts, 1);
    expect(selected, 'hi');
  });

  testWidgets('attempt history scrolls right up to the fixed actions', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 760);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetPadding);

    const lesson = LessonDto(
      id: '1',
      chapterId: '1',
      title: 'Practice exam',
      type: LessonType.test,
      progressStatus: LessonProgressStatus.completed,
      duration: '',
      orderIndex: 1,
      isLocked: false,
      isDetailFetched: true,
      exam: ExamDto(
        id: '1',
        title: 'Practice exam',
        duration: '01:00:00',
        questionCount: 2,
        attemptsUrl: '',
        allowRetake: true,
        pausedAttemptsCount: 0,
      ),
    );

    await tester.pumpWidget(
      buildAppWith(
        ExamPrescreen(
          testId: lesson.id,
          lesson: lesson,
          onClose: () {},
          onStartAttempt:
              (mode, {isOffline = false, isPartial = false}) async {},
        ),
        lesson: lesson,
        attempts: List.filled(8, const AttemptDto(state: 'Completed')),
      ),
    );
    await tester.pumpAndSettle();

    final historyScroll = find.byType(SingleChildScrollView);
    final footer = find.byType(ExamPrescreenBottomBar);
    final footerRect = tester.getRect(footer);
    expect(tester.getRect(historyScroll).bottom, footerRect.top);
    expect(footerRect.bottom, 760 - 48);
    expect(find.text('Download Exam (Offline)').hitTestable(), findsOneWidget);

    final lastReview = find.text('Review').last;
    expect(lastReview.hitTestable(), findsNothing);
    await tester.drag(historyScroll, const Offset(0, -700));
    await tester.pumpAndSettle();

    expect(lastReview.hitTestable(), findsOneWidget);
    expect(tester.getBottomLeft(lastReview).dy, lessThan(footerRect.top));
    expect(tester.getRect(footer), footerRect);
  });

  testWidgets('renders ContentNoticeView when lesson is scheduled', (
    WidgetTester tester,
  ) async {
    const scheduledMessage =
        'This content will be unlocked on 25th Sep 2026 03:26 AM.';
    const scheduledLesson = LessonDto(
      id: '247632',
      chapterId: '32208',
      title: 'Scheduled Test',
      type: LessonType.test,
      progressStatus: LessonProgressStatus.notStarted,
      duration: '30 min',
      orderIndex: 1,
      hasEnded: false,
      isLocked: false,
      isScheduled: true,
      scheduledMessage: scheduledMessage,
      pausedAttemptsCount: 0,
      disableAttemptResume: false,
      allowRetake: false,
      maxRetakes: 0,
      hasAttempts: false,
      isRunning: false,
      isUpcoming: false,
      isDetailFetched: true,
    );

    await tester.pumpWidget(
      buildAppWith(
        ExamPrescreen(
          testId: '247632',
          lesson: scheduledLesson,
          onClose: () {},
          onStartAttempt:
              (mode, {isOffline = false, isPartial = false}) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ContentNoticeView), findsOneWidget);
    expect(find.byIcon(LucideIcons.calendarClock), findsOneWidget);
    expect(find.text('This content is scheduled'), findsOneWidget);
    expect(find.text(scheduledMessage), findsOneWidget);
  });

  testWidgets('allows expired completed exam without start button', (t) async {
    const l = LessonDto(
      id: '1',
      chapterId: '1',
      title: 'T',
      type: LessonType.test,
      progressStatus: LessonProgressStatus.completed,
      duration: '',
      orderIndex: 1,
      isLocked: false,
      hasEnded: true,
      end: '2026-12-04T05:03:00Z',
      isDetailFetched: true,
    );
    await t.pumpWidget(
      buildAppWith(
        ExamPrescreen(
          testId: '1',
          lesson: l,
          onClose: () {},
          onStartAttempt: (m, {isOffline = false, isPartial = false}) async {},
        ),
      ),
    );
    await t.pump();
    expect(find.byType(ContentNoticeView), findsNothing);
    await t.pumpWidget(
      buildAppWith(
        ExamPrescreenBottomBar(
          testId: '1',
          exam: null,
          lesson: l,
          attemptsUrl: '',
          isOfflineOnly: false,
          isMetadataLoading: false,
          isAttemptsLoading: false,
          isButtonEnabled: true,
          isResuming: false,
          isRetaking: false,
          onStartOnline: () {},
          onRetakeIncorrect: () {},
          onStartOffline: () async {},
        ),
      ),
    );
    expect(find.byType(ExamPrescreenActionButton), findsNothing);
  });
  testWidgets(
    'bottom bar shows fallback when end is null with paused attempt',
    (t) async {
      const l = LessonDto(
        id: '1',
        chapterId: '1',
        title: 'T',
        type: LessonType.test,
        progressStatus: LessonProgressStatus.inProgress,
        isLocked: false,
        duration: '',
        orderIndex: 1,
        hasEnded: true,
        hasAttempts: true,
        pausedAttemptsCount: 1,
      );
      await t.pumpWidget(
        buildAppWith(
          ExamPrescreenBottomBar(
            testId: '1',
            exam: null,
            lesson: l,
            attemptsUrl: '',
            isOfflineOnly: false,
            isMetadataLoading: false,
            isAttemptsLoading: false,
            isButtonEnabled: true,
            isResuming: false,
            isRetaking: false,
            onStartOnline: () {},
            onRetakeIncorrect: () {},
            onStartOffline: () async {},
          ),
        ),
      );
      expect(
        find.text('Your access to this content has ended!'),
        findsOneWidget,
      );
      expect(find.byType(ExamPrescreenActionButton), findsNothing);
    },
  );

  testWidgets(
    'bottom bar shows Sync button above max-attempts message when PENDING_SYNC',
    (t) async {
      const l = LessonDto(
        id: '1',
        chapterId: '1',
        title: 'T',
        type: LessonType.test,
        progressStatus: LessonProgressStatus.completed,
        duration: '',
        orderIndex: 1,
        isLocked: false,
        hasEnded: false,
        hasAttempts: true,
        pausedAttemptsCount: 0,
        allowRetake: false,
      );
      const exam = ExamDto(
        id: '1',
        title: 'T',
        duration: '00:20:00',
        questionCount: 30,
        attemptsUrl: '',
        allowRetake: false,
        pausedAttemptsCount: 0,
      );
      final pendingDownload = OfflineExamDownloadsTableData(
        id: 1,
        contentId: '1',
        examId: '1',
        title: 'T',
        duration: '00:20:00',
        questionCount: 30,
        status: 'PENDING_SYNC',
        downloadedAt: DateTime.now(),
        questionsJson: '[]',
        elapsedSeconds: 120,
      );

      await t.pumpWidget(
        buildAppWith(
          ExamPrescreenBottomBar(
            testId: '1',
            exam: exam,
            lesson: l,
            attemptsUrl: '',
            isOfflineOnly: false,
            isMetadataLoading: false,
            isAttemptsLoading: false,
            isButtonEnabled: true,
            isResuming: false,
            isRetaking: false,
            onStartOnline: () {},
            onRetakeIncorrect: () {},
            onStartOffline: () async {},
          ),
          offlineDownload: pendingDownload,
        ),
      );
      await t.pumpAndSettle();

      expect(
        find.text('You have reached the maximum attempts for this exam.'),
        findsOneWidget,
      );
      expect(find.byType(OfflineExamActionButton), findsOneWidget);
      expect(find.text('Sync'), findsOneWidget);
      expect(find.byType(ExamPrescreenActionButton), findsNothing);
    },
  );

  testWidgets(
    'bottom bar hides offline non-sync actions when max attempts reached',
    (t) async {
      const l = LessonDto(
        id: '1',
        chapterId: '1',
        title: 'T',
        type: LessonType.test,
        progressStatus: LessonProgressStatus.completed,
        duration: '',
        orderIndex: 1,
        isLocked: false,
        hasEnded: false,
        hasAttempts: true,
        pausedAttemptsCount: 0,
        allowRetake: false,
      );
      const exam = ExamDto(
        id: '1',
        title: 'T',
        duration: '00:20:00',
        questionCount: 30,
        attemptsUrl: '',
        allowRetake: false,
        pausedAttemptsCount: 0,
      );
      final downloaded = OfflineExamDownloadsTableData(
        id: 1,
        contentId: '1',
        examId: '1',
        title: 'T',
        duration: '00:20:00',
        questionCount: 30,
        status: 'DOWNLOADED',
        downloadedAt: DateTime.now(),
        questionsJson: '[]',
        elapsedSeconds: 0,
      );

      await t.pumpWidget(
        buildAppWith(
          ExamPrescreenBottomBar(
            testId: '1',
            exam: exam,
            lesson: l,
            attemptsUrl: '',
            isOfflineOnly: false,
            isMetadataLoading: false,
            isAttemptsLoading: false,
            isButtonEnabled: true,
            isResuming: false,
            isRetaking: false,
            onStartOnline: () {},
            onRetakeIncorrect: () {},
            onStartOffline: () async {},
          ),
          offlineDownload: downloaded,
        ),
      );
      await t.pumpAndSettle();

      expect(
        find.text('You have reached the maximum attempts for this exam.'),
        findsOneWidget,
      );
      expect(find.byType(AppButton), findsNothing);
      expect(find.byType(ExamPrescreenActionButton), findsNothing);
    },
  );
}
