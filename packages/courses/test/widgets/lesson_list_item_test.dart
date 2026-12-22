import 'dart:async';

import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:courses/courses.dart';

void main() {
  Widget wrap(Widget child) {
    return DesignProvider(
      config: DesignConfig.defaults(),
      child: LocalizationProvider(
        child: Builder(
          builder: (context) {
            final locale = LocalizationProvider.of(context).locale;
            return Localizations(
              locale: locale,
              delegates: LocalizationProvider.delegates,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Overlay(
                  initialEntries: [
                    OverlayEntry(builder: (context) => child),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  testWidgets('shows the release date in place of the scheduled video duration',
      (tester) async {
    final start = DateTime.now().toUtc().add(const Duration(days: 1));
    final lesson = LessonDto.fromJson({
      'id': 11684,
      'chapter_id': 3100,
      'title': 'Scheduled video',
      'content_type': 'Video',
      'start': start.toIso8601String(),
    }).copyWith(duration: '2m 46s', isScheduled: true);
    var taps = 0;

    await tester.pumpWidget(wrap(Column(children: [
      LessonListItem(lesson: lesson, onTap: () => taps++),
      ChapterContentItem(lesson: lesson, onTap: () => taps++),
    ])));
    await tester.pumpAndSettle();

    final release = DateFormatter.formatDateTime(start.toLocal());
    expect(find.text('Available on $release'), findsNWidgets(2));
    expect(find.textContaining(lesson.duration), findsNothing);
    expect(find.byIcon(LucideIcons.calendarClock), findsNWidgets(2));
    expect(
      find.bySemanticsLabel(
        'Open lesson: Scheduled video, Available on $release',
      ),
      findsNWidgets(2),
    );

    await tester.tap(find.byType(AppFocusable).first);
    await tester.tap(find.byType(AppFocusable).last);
    expect(taps, 2);
  });

  testWidgets('shows duration when the cached release date has passed',
      (tester) async {
    final lesson = LessonDto.fromJson({
      'id': 11684,
      'chapter_id': 3100,
      'title': 'Released video',
      'content_type': 'Video',
      'start': '2020-01-01T00:00:00Z',
    }).copyWith(duration: '2m 46s', isScheduled: true);

    await tester.pumpWidget(wrap(Column(children: [
      LessonListItem(lesson: lesson),
      ChapterContentItem(lesson: lesson, onTap: () {}),
    ])));
    await tester.pumpAndSettle();

    expect(find.textContaining(lesson.duration), findsNWidgets(2));
    expect(find.text('Video Lesson · ${lesson.duration}'), findsOneWidget);
    expect(find.byIcon(LucideIcons.calendarClock), findsNothing);
  });

  testWidgets('rebuilds automatically when the scheduled release time passes',
      (tester) async {
    final start = DateTime.now().toUtc().add(const Duration(milliseconds: 150));
    final lesson = LessonDto.fromJson({
      'id': 11684,
      'chapter_id': 3100,
      'title': 'Soon released video',
      'content_type': 'Video',
      'start': start.toIso8601String(),
    }).copyWith(duration: '2m 46s', isScheduled: true);

    await tester.pumpWidget(wrap(Column(children: [
      LessonListItem(lesson: lesson),
      ChapterContentItem(lesson: lesson, onTap: () {}),
    ])));
    await tester.pump();

    expect(find.byIcon(LucideIcons.calendarClock), findsNWidgets(2));

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 250)),
    );
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.byIcon(LucideIcons.calendarClock), findsNothing);
    expect(find.textContaining(lesson.duration), findsNWidgets(2));
    expect(find.text('Video Lesson · ${lesson.duration}'), findsOneWidget);
  });

  testWidgets('both video row layouts reflect completed and deleted downloads',
      (tester) async {
    const lesson = LessonDto(
      id: 'lesson-id',
      chapterId: 'chapter-id',
      uuid: 'asset-id',
      title: 'Video Lesson',
      type: LessonType.video,
      duration: '10 min',
      progressStatus: LessonProgressStatus.notStarted,
      isLocked: false,
      orderIndex: 1,
    );
    const completed = DownloadItem(
      id: 'asset-id',
      title: 'Video Lesson',
      course: 'Course',
      chapter: 'Chapter',
      sizeInBytes: 1000,
      downloadedDate: '',
      type: DownloadType.video,
      status: DownloadStatus.completed,
      progress: 100,
    );
    final downloads = StreamController<DownloadItem?>();
    addTearDown(downloads.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          watchDownloadItemProvider('asset-id')
              .overrideWith((ref) => downloads.stream),
        ],
        child: wrap(
          Column(
            children: [
              const LessonListItem(lesson: lesson),
              ChapterContentItem(lesson: lesson, onTap: () {}),
            ],
          ),
        ),
      ),
    );
    final indicator = find.text('Downloaded');
    for (final status in [
      DownloadStatus.downloading,
      DownloadStatus.paused,
      DownloadStatus.error,
    ]) {
      downloads.add(completed.copyWith(status: status, progress: 50));
      await tester.pumpAndSettle();
      expect(indicator, findsNothing);
    }

    downloads.add(completed);
    await tester.pumpAndSettle();
    expect(indicator, findsNWidgets(2));

    downloads.add(null);
    await tester.pumpAndSettle();
    expect(indicator, findsNothing);
  });

  group('LessonListItem Expiry', () {
    final expiredLesson = LessonDto(
      id: '1',
      chapterId: '1',
      title: 'Expired Lesson',
      type: LessonType.video,
      progressStatus: LessonProgressStatus.notStarted,
      duration: '10 min',
      orderIndex: 1,
      hasEnded: true,
      isLocked: false,
      pausedAttemptsCount: 0,
      disableAttemptResume: false,
      allowRetake: false,
      maxRetakes: 0,
      hasAttempts: false,
      isRunning: false,
      isUpcoming: false,
      isDetailFetched: false,
      end: '2023-12-31T23:59:59Z',
    );

    testWidgets('shows lock icon and blocks tap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(wrap(LessonListItem(
        lesson: expiredLesson,
        onTap: () => tapped = true,
      )));
      await tester.pumpAndSettle();

      expect(find.byIcon(LucideIcons.calendarClock), findsOneWidget);

      await tester.tap(find.byType(AppFocusable));
      await tester.pump(const Duration(seconds: 4));

      expect(tapped, isFalse);
    });
    testWidgets('allows tap for expired completed exam', (t) async {
      var ok = false;
      final l = expiredLesson.copyWith(
          type: LessonType.test,
          progressStatus: LessonProgressStatus.completed);
      await t
          .pumpWidget(wrap(LessonListItem(lesson: l, onTap: () => ok = true)));
      await t.pumpAndSettle();
      expect(find.byIcon(LucideIcons.chevronRight), findsOneWidget);
      await t.tap(find.byType(AppFocusable));
      await t.pump();
      expect(ok, isTrue);
    });

    testWidgets(
        'does not show completed badge for in-progress test with hasAttempts=true',
        (tester) async {
      final inProgressExam = LessonDto(
        id: '2',
        chapterId: '1',
        title: 'Midterm Exam',
        type: LessonType.test,
        progressStatus: LessonProgressStatus.inProgress,
        duration: '60 min',
        orderIndex: 2,
        hasEnded: false,
        isLocked: false,
        pausedAttemptsCount: 0,
        disableAttemptResume: false,
        allowRetake: false,
        maxRetakes: 0,
        hasAttempts: true,
        isRunning: false,
        isUpcoming: false,
        isDetailFetched: false,
      );

      await tester.pumpWidget(wrap(LessonListItem(
        lesson: inProgressExam,
        onTap: () {},
      )));
      await tester.pumpAndSettle();

      expect(find.byIcon(LucideIcons.check), findsNothing);
    });
  });

  group('LessonListItem Progressive Lock', () {
    final lockedExam = LessonDto(
      id: '20',
      chapterId: '1',
      title: 'Locked Exam',
      type: LessonType.test,
      progressStatus: LessonProgressStatus.notStarted,
      duration: '60 min',
      orderIndex: 2,
      hasEnded: false,
      isLocked: true,
      hasAttempts: false,
    );

    testWidgets('shows LucideIcons.lock and blocks tap with error toast',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(wrap(LessonListItem(
        lesson: lockedExam,
        onTap: () => tapped = true,
      )));
      await tester.pumpAndSettle();

      expect(find.byIcon(LucideIcons.lock), findsOneWidget);

      await tester.tap(find.byType(AppFocusable));
      await tester.pump();
      expect(find.text('Complete previous content to unlock'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));

      expect(tapped, isFalse);
    });
  });

  group('LessonListItem Duration', () {
    testWidgets('shows duration when present', (tester) async {
      final lessonWithDuration = LessonDto(
        id: '30',
        chapterId: '1',
        title: 'Video Lesson',
        type: LessonType.video,
        progressStatus: LessonProgressStatus.notStarted,
        duration: '32 min',
        orderIndex: 1,
        hasEnded: false,
        isLocked: false,
        hasAttempts: false,
      );

      await tester.pumpWidget(wrap(LessonListItem(
        lesson: lessonWithDuration,
        onTap: () {},
      )));
      await tester.pumpAndSettle();

      expect(find.text('32 min'), findsOneWidget);
    });

    testWidgets(
        'shows duration and in-progress status badge together with token spacing',
        (tester) async {
      final inProgressLesson = LessonDto(
        id: '31',
        chapterId: '1',
        title: 'In Progress Video',
        type: LessonType.video,
        progressStatus: LessonProgressStatus.inProgress,
        duration: '45 min',
        orderIndex: 2,
        hasEnded: false,
        isLocked: false,
        hasAttempts: false,
      );

      await tester.pumpWidget(wrap(LessonListItem(
        lesson: inProgressLesson,
        onTap: () {},
      )));
      await tester.pumpAndSettle();

      expect(find.text('45 min'), findsOneWidget);
      expect(find.text('In Progress'), findsOneWidget);

      final sizedBoxFinder = find.byWidgetPredicate(
        (widget) =>
            widget is SizedBox &&
            widget.width == DesignConfig.defaults().spacing.sm,
      );
      expect(sizedBoxFinder, findsOneWidget);
    });

    testWidgets('does not show duration text when duration is empty',
        (tester) async {
      final lessonWithoutDuration = LessonDto(
        id: '32',
        chapterId: '1',
        title: 'PDF Lesson',
        type: LessonType.pdf,
        progressStatus: LessonProgressStatus.notStarted,
        duration: '',
        orderIndex: 3,
        hasEnded: false,
        isLocked: false,
        hasAttempts: false,
      );

      await tester.pumpWidget(wrap(LessonListItem(
        lesson: lessonWithoutDuration,
        onTap: () {},
      )));
      await tester.pumpAndSettle();

      expect(find.text('min'), findsNothing);
      expect(find.textContaining('min'), findsNothing);
    });
  });
}
