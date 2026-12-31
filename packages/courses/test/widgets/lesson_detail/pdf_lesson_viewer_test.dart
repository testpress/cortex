import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:courses/screens/lesson_detail_orchestrator.dart';
import 'package:courses/widgets/lesson_detail/ai_tab.dart';
import 'package:courses/widgets/lesson_detail/ask_doubt_fab.dart';
import 'package:courses/widgets/lesson_detail/pdf_lesson_viewer.dart';
import 'package:courses/widgets/lesson_detail/video_mcq_tab.dart';

void main() {
  Widget wrap(Widget child, {List<Override> overrides = const []}) {
    return ProviderScope(
      overrides: overrides,
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              final locale = LocalizationProvider.of(context).locale;
              return WidgetsApp(
                color: const Color(0xFF000000),
                locale: locale,
                localizationsDelegates: LocalizationProvider.delegates,
                pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
                  settings: settings,
                  pageBuilder: (ctx, anim1, anim2) => builder(ctx),
                ),
                home: child,
              );
            },
          ),
        ),
      ),
    );
  }

  LessonDto buildPdfLesson({
    String id = '401',
    String? contentUrl,
    bool allowDownload = false,
    bool isAiEnabled = false,
    bool canEnableLearnlensAi = false,
    String? learnlensAssetStatus,
    String? learnlensAssetId,
  }) {
    return LessonDto(
      id: id,
      chapterId: 'chapter-1',
      title: 'Thermodynamics Notes',
      type: LessonType.pdf,
      progressStatus: LessonProgressStatus.notStarted,
      isLocked: false,
      duration: '',
      orderIndex: 1,
      contentUrl: contentUrl,
      allowDownload: allowDownload,
      isDetailFetched: true,
      isAiEnabled: isAiEnabled,
      canEnableLearnlensAi: canEnableLearnlensAi,
      learnlensAssetStatus: learnlensAssetStatus,
      learnlensAssetId: learnlensAssetId,
    );
  }

  group('PdfLessonViewer AI gating and tabs', () {
    testWidgets('hides AI tabs when AI is disabled', (tester) async {
      final lesson = buildPdfLesson(isAiEnabled: false);

      await tester.pumpWidget(
        wrap(
          PdfLessonViewer(lesson: lesson),
          overrides: [
            watchDownloadItemProvider(lesson.id)
                .overrideWith((ref) => Stream.value(null)),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('PDF'), findsNothing);
      expect(find.text('Ask AI'), findsNothing);
      expect(find.text('MCQ'), findsNothing);
    });

    testWidgets('hides AI tabs when PDF asset is not processed',
        (tester) async {
      final lesson = buildPdfLesson(
        isAiEnabled: true,
        canEnableLearnlensAi: true,
        learnlensAssetStatus: 'Processing',
      );

      await tester.pumpWidget(
        wrap(
          PdfLessonViewer(lesson: lesson),
          overrides: [
            watchDownloadItemProvider(lesson.id)
                .overrideWith((ref) => Stream.value(null)),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('PDF'), findsNothing);
      expect(find.text('Ask AI'), findsNothing);
      expect(find.text('MCQ'), findsNothing);
    });

    testWidgets(
        'renders PDF, Ask AI, and MCQ tabs when AI is enabled and PDF is processed',
        (tester) async {
      final lesson = buildPdfLesson(
        isAiEnabled: true,
        canEnableLearnlensAi: true,
        learnlensAssetStatus: 'Completed',
        learnlensAssetId: 'asset-pdf-401',
      );
      final tabChanges = <PdfLessonTab>[];
      var filterOpened = false;

      await tester.pumpWidget(
        wrap(
          PdfLessonViewer(
            lesson: lesson,
            onTabChanged: tabChanges.add,
            onOpenMcqFilterSheet: () => filterOpened = true,
          ),
          overrides: [
            watchDownloadItemProvider(lesson.id)
                .overrideWith((ref) => Stream.value(null)),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('PDF'), findsOneWidget);
      expect(find.text('Ask AI'), findsOneWidget);
      expect(find.text('MCQ'), findsOneWidget);

      expect(
        tester.getSemantics(find.bySemanticsLabel('PDF')),
        matchesSemantics(
          label: 'PDF',
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Ask AI')),
        matchesSemantics(
          label: 'Ask AI',
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          isSelected: false,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );

      await tester.tap(find.text('Ask AI'));
      await tester.pump();

      expect(tabChanges, [PdfLessonTab.aiSupport]);
      expect(find.byType(AITab), findsOneWidget);
      expect(
        find.text(
          "Hello! I'm your AI study assistant. Ask me anything about this document!",
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('MCQ'));
      await tester.pump();

      expect(tabChanges, [PdfLessonTab.aiSupport, PdfLessonTab.aiMcq]);
      expect(find.byType(VideoMcqTab), findsOneWidget);
      expect(
        find.text(
          'Generate multiple-choice questions tailored to this document.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.bySemanticsLabel('Quiz Options'));
      await tester.pump();
      expect(filterOpened, isTrue);
    });

    testWidgets(
        'fires onTabChanged once per user tap and once on lesson-id reset',
        (tester) async {
      final lessonA = buildPdfLesson(
        id: '410',
        isAiEnabled: true,
        canEnableLearnlensAi: true,
        learnlensAssetStatus: 'Completed',
        learnlensAssetId: 'asset-pdf-410',
      );
      final lessonB = buildPdfLesson(
        id: '411',
        isAiEnabled: true,
        canEnableLearnlensAi: true,
        learnlensAssetStatus: 'Completed',
        learnlensAssetId: 'asset-pdf-411',
      );
      final tabChanges = <PdfLessonTab>[];
      final lessonNotifier = ValueNotifier<LessonDto>(lessonA);
      addTearDown(lessonNotifier.dispose);

      await tester.pumpWidget(
        wrap(
          ValueListenableBuilder<LessonDto>(
            valueListenable: lessonNotifier,
            builder: (context, lesson, _) => PdfLessonViewer(
              lesson: lesson,
              onTabChanged: tabChanges.add,
            ),
          ),
          overrides: [
            watchDownloadItemProvider(lessonA.id)
                .overrideWith((ref) => Stream.value(null)),
            watchDownloadItemProvider(lessonB.id)
                .overrideWith((ref) => Stream.value(null)),
          ],
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Ask AI'));
      await tester.pump();
      expect(tabChanges, [PdfLessonTab.aiSupport]);

      // Tapping the already-active tab does not emit a duplicate event.
      await tester.tap(find.text('Ask AI'));
      await tester.pump();
      expect(tabChanges, [PdfLessonTab.aiSupport]);

      // Switching lesson ID resets back to document tab and fires once.
      lessonNotifier.value = lessonB;
      await tester.pump();
      expect(tabChanges, [PdfLessonTab.aiSupport, PdfLessonTab.document]);
    });
  });

  group('LessonDetailOrchestrator PDF AI integration', () {
    testWidgets(
        'suppresses AskDoubtFab on AI Chat and MCQ tabs and restores on PDF tab',
        (tester) async {
      final lesson = buildPdfLesson(
        id: '402',
        isAiEnabled: true,
        canEnableLearnlensAi: true,
        learnlensAssetStatus: 'Completed',
        learnlensAssetId: 'asset-pdf-402',
      );
      final settings = InstituteSettings.fromJson({
        'is_helpdesk_enabled': true,
        'bookmarks_enabled': false,
      });

      await tester.pumpWidget(
        wrap(
          LessonDetailOrchestrator(
            lesson: lesson,
            enableHelpdesk: true,
            onNext: () {},
            onPrevious: () {},
          ),
          overrides: [
            instituteSettingsProvider.overrideWith((ref) => settings),
            watchDownloadItemProvider(lesson.id)
                .overrideWith((ref) => Stream.value(null)),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(AskDoubtFab), findsOneWidget);

      await tester.tap(find.text('Ask AI'));
      await tester.pump();
      expect(find.byType(AskDoubtFab), findsNothing);

      await tester.tap(find.text('MCQ'));
      await tester.pump();
      expect(find.byType(AskDoubtFab), findsNothing);

      await tester.tap(find.text('PDF'));
      await tester.pump();
      expect(find.byType(AskDoubtFab), findsOneWidget);
    });

    testWidgets(
        'resets to document tab without setState-during-build when AI becomes unavailable on same lesson',
        (tester) async {
      final aiLesson = buildPdfLesson(
        id: '403',
        isAiEnabled: true,
        canEnableLearnlensAi: true,
        learnlensAssetStatus: 'Completed',
        learnlensAssetId: 'asset-pdf-403',
      );
      final nonAiLesson = buildPdfLesson(
        id: '403',
        isAiEnabled: false,
      );
      final settings = InstituteSettings.fromJson({
        'is_helpdesk_enabled': true,
        'bookmarks_enabled': false,
      });
      final lessonNotifier = ValueNotifier<LessonDto>(aiLesson);
      addTearDown(lessonNotifier.dispose);

      await tester.pumpWidget(
        wrap(
          ValueListenableBuilder<LessonDto>(
            valueListenable: lessonNotifier,
            builder: (context, lesson, _) => LessonDetailOrchestrator(
              lesson: lesson,
              enableHelpdesk: true,
            ),
          ),
          overrides: [
            instituteSettingsProvider.overrideWith((ref) => settings),
            watchDownloadItemProvider(aiLesson.id)
                .overrideWith((ref) => Stream.value(null)),
          ],
        ),
      );
      await tester.pump();

      // Switch to Ask AI tab so _activePdfTab != document.
      await tester.tap(find.text('Ask AI'));
      await tester.pump();
      expect(find.byType(AskDoubtFab), findsNothing);

      // Update the same lesson with AI disabled; must not throw during build.
      lessonNotifier.value = nonAiLesson;
      await tester.pump();

      expect(find.text('Ask AI'), findsNothing);
      expect(find.byType(AskDoubtFab), findsOneWidget);
    });
  });

  group('PdfLessonViewer Read-Only offline caching mode', () {
    testWidgets(
      'uses AppPdfViewer.readOnly when allowDownload is false and not downloaded',
      (tester) async {
        const pdfUrl = 'https://cdn.example.com/courses/10/readonly.pdf';
        final lesson = buildPdfLesson(
          id: '501',
          contentUrl: pdfUrl,
          allowDownload: false,
        );
        final pendingCache = Completer<Uint8List>();

        await tester.pumpWidget(
          wrap(
            PdfLessonViewer(lesson: lesson),
            overrides: [
              userProvider.overrideWith((ref) => Stream.value(null)),
              watchDownloadItemProvider(lesson.id)
                  .overrideWith((ref) => Stream.value(null)),
              readOnlyPdfCacheServiceProvider.overrideWithValue(
                _PendingReadOnlyPdfCacheService(pendingCache),
              ),
            ],
          ),
        );
        await tester.pump();

        final viewer = tester.widget<AppPdfViewer>(find.byType(AppPdfViewer));
        expect(viewer.readOnlyLessonId, lesson.id);
        expect(viewer.url, pdfUrl);
        expect(viewer.file, isNull);
      },
    );

    testWidgets(
      'uses AppPdfViewer.network when allowDownload is true and not downloaded',
      (tester) async {
        const channel = MethodChannel('dev.fluttercommunity.plus/connectivity');
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async => ['none']);
        addTearDown(
          () => TestDefaultBinaryMessengerBinding
              .instance.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null),
        );

        const pdfUrl = 'https://cdn.example.com/courses/10/downloadable.pdf';
        final lesson = buildPdfLesson(
          id: '502',
          contentUrl: pdfUrl,
          allowDownload: true,
        );

        await tester.pumpWidget(
          wrap(
            PdfLessonViewer(lesson: lesson),
            overrides: [
              userProvider.overrideWith((ref) => Stream.value(null)),
              sentryServiceProvider.overrideWithValue(_NoopSentryService()),
              watchDownloadItemProvider(lesson.id)
                  .overrideWith((ref) => Stream.value(null)),
            ],
          ),
        );
        await tester.pump();

        final viewer = tester.widget<AppPdfViewer>(find.byType(AppPdfViewer));
        expect(viewer.readOnlyLessonId, isNull);
        expect(viewer.url, pdfUrl);
        expect(viewer.file, isNull);
      },
    );

    testWidgets(
      'prefers AppPdfViewer.file when explicit download is completed',
      (tester) async {
        const channel = MethodChannel('dev.fluttercommunity.plus/connectivity');
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async => ['none']);
        addTearDown(
          () => TestDefaultBinaryMessengerBinding
              .instance.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null),
        );

        final lesson = buildPdfLesson(
          id: '503',
          contentUrl: 'https://cdn.example.com/courses/10/downloaded.pdf',
          allowDownload: true,
        );
        final completedItem = DownloadItem(
          id: lesson.id,
          title: lesson.title,
          course: 'Physics',
          chapter: 'Chapter 1',
          sizeInBytes: 1024,
          downloadedDate: '2026-12-30T00:00:00Z',
          type: DownloadType.attachment,
          status: DownloadStatus.completed,
          progress: 100,
          contentUrl: lesson.contentUrl,
          filePath: '/tmp/downloaded.pdf',
        );

        await tester.pumpWidget(
          wrap(
            PdfLessonViewer(lesson: lesson),
            overrides: [
              userProvider.overrideWith((ref) => Stream.value(null)),
              sentryServiceProvider.overrideWithValue(_NoopSentryService()),
              watchDownloadItemProvider(lesson.id)
                  .overrideWith((ref) => Stream.value(completedItem)),
            ],
          ),
        );
        await tester.pump();

        final viewer = tester.widget<AppPdfViewer>(find.byType(AppPdfViewer));
        expect(viewer.readOnlyLessonId, isNull);
        expect(viewer.url, isNull);
        expect(viewer.file?.path, '/tmp/downloaded.pdf');
      },
    );
  });
}

class _NoopSentryService extends SentryService {
  @override
  Future<void> captureException(
    dynamic exception, {
    Map<String, dynamic>? contexts,
    AppErrorLevel? level,
    dynamic stackTrace,
    Map<String, String>? tags,
    bool bypassFilter = false,
  }) async {}
}

class _PendingReadOnlyPdfCacheService extends ReadOnlyPdfCacheService {
  _PendingReadOnlyPdfCacheService(this._completer)
      : super(
          fileDownloader: FileDownloader(
            authenticatedDio: Dio(),
          ),
          sentryService: SentryService(),
        );

  final Completer<Uint8List> _completer;

  @override
  Future<Uint8List> getOrFetchPdfBytes({
    required String lessonId,
    required String url,
  }) =>
      _completer.future;
}
