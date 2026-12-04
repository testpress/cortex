import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:courses/courses.dart';
import 'package:courses/repositories/course_repository.dart';
import 'package:courses/widgets/lesson_detail/live_stream_viewer.dart';
import 'package:courses/widgets/lesson_detail/fermion_lobby_view.dart';
import 'package:courses/widgets/lesson_detail/custom_video_player.dart';
import 'package:courses/providers/video_attempt_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

class _FakePlatformWebViewController extends PlatformWebViewController {
  _FakePlatformWebViewController(super.params) : super.implementation();

  static JavaScriptChannelParams? stageExitChannel;
  static String? loadedHtml;
  static int htmlLoadCount = 0;

  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async {
    stageExitChannel = params;
  }

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {
    expect(stageExitChannel, isNotNull);
    loadedHtml = html;
    htmlLoadCount++;
  }

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {}

  @override
  Future<void> setUserAgent(String? userAgent) async {}

  @override
  Future<String?> getUserAgent() async => 'MockUserAgent';

  @override
  Future<void> setOnConsoleMessage(
    void Function(JavaScriptConsoleMessage consoleMessage) onConsoleMessage,
  ) async {}

  @override
  Future<void> loadRequest(LoadRequestParams params) async {}
}

class _FakePlatformWebViewWidget extends PlatformWebViewWidget {
  _FakePlatformWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _FakePlatformNavigationDelegate extends PlatformNavigationDelegate {
  _FakePlatformNavigationDelegate(super.params) : super.implementation();

  static late void Function(WebResourceError) reportResourceError;
  static late void Function(HttpResponseError) reportHttpError;

  @override
  Future<void> setOnProgress(void Function(int progress) onProgress) async {}

  @override
  Future<void> setOnPageStarted(
    void Function(String url) onPageStarted,
  ) async {}

  @override
  Future<void> setOnPageFinished(
    void Function(String url) onPageFinished,
  ) async {}

  @override
  Future<void> setOnWebResourceError(
    void Function(WebResourceError error) onWebResourceError,
  ) async {
    reportResourceError = onWebResourceError;
  }

  @override
  Future<void> setOnNavigationRequest(
    FutureOr<NavigationDecision> Function(NavigationRequest request)
        onNavigationRequest,
  ) async {}

  @override
  Future<void> setOnUrlChange(
    void Function(UrlChange change) onUrlChange,
  ) async {}

  @override
  Future<void> setOnHttpAuthRequest(
    void Function(HttpAuthRequest request) onHttpAuthRequest,
  ) async {}

  @override
  Future<void> setOnHttpError(
    void Function(HttpResponseError error) onHttpError,
  ) async {
    reportHttpError = onHttpError;
  }
}

class _FakeWebViewPlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return _FakePlatformWebViewController(params);
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) {
    return _FakePlatformNavigationDelegate(params);
  }

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    return _FakePlatformWebViewWidget(params);
  }
}

class FakeCourseRepository extends Fake implements CourseRepository {
  int refreshLessonCallCount = 0;
  String? lastRefreshedLessonId;

  @override
  Future<LessonDto> refreshLesson(String lessonId) async {
    refreshLessonCallCount++;
    lastRefreshedLessonId = lessonId;
    return LessonDto(
      id: lessonId,
      chapterId: '10',
      title: 'Refreshed Lesson',
      type: LessonType.liveStream,
      progressStatus: LessonProgressStatus.notStarted,
      orderIndex: 0,
      duration: '60 min',
      isLocked: false,
    );
  }
}

void main() {
  setUpAll(() {
    WebViewPlatform.instance = _FakeWebViewPlatform();
  });

  Widget wrap(
    Widget child, {
    List<Override> overrides = const [],
    bool isDark = false,
  }) {
    return ProviderScope(
      overrides: overrides,
      child: DesignProvider(
        config: isDark
            ? DesignConfig.defaults().copyWith(isDark: true)
            : DesignConfig.defaults(),
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              final locale = LocalizationProvider.of(context).locale;
              return Localizations(
                locale: locale,
                delegates: LocalizationProvider.delegates,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: child,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  final testFermionRunningLesson = LessonDto(
    id: '1',
    chapterId: '10',
    title: 'Fermion Live Session',
    type: LessonType.liveStream,
    progressStatus: LessonProgressStatus.notStarted,
    orderIndex: 0,
    duration: '60 min',
    isLocked: false,
    contentUrl: 'https://fermion.embed/1',
    liveStreamProvider: 'Fermion',
    streamStatus: 'running',
    start: '2026-08-10T11:38:00Z',
  );

  final testFermionScheduledLesson = LessonDto(
    id: '2',
    chapterId: '10',
    title: 'Scheduled Fermion Session',
    type: LessonType.liveStream,
    progressStatus: LessonProgressStatus.notStarted,
    orderIndex: 1,
    duration: '60 min',
    isLocked: false,
    liveStreamProvider: 'Fermion',
    streamStatus: 'scheduled',
    isScheduled: true,
    scheduledMessage: 'This content will be unlocked soon.',
  );

  final testTpStreamsRunningLesson = LessonDto(
    id: '3',
    chapterId: '10',
    title: 'TpStreams Session',
    type: LessonType.liveStream,
    progressStatus: LessonProgressStatus.notStarted,
    orderIndex: 2,
    duration: '60 min',
    isLocked: false,
    contentUrl: 'tp-asset-123',
    liveStreamProvider: 'TpStreams',
    streamStatus: 'running',
  );

  final testTpStreamsWithChatLesson = LessonDto(
    id: '4',
    chapterId: '10',
    title: 'TpStreams Session with Live Chat',
    type: LessonType.liveStream,
    progressStatus: LessonProgressStatus.notStarted,
    orderIndex: 3,
    duration: '60 min',
    isLocked: false,
    contentUrl: 'tp-asset-123',
    liveStreamProvider: 'TpStreams',
    streamStatus: 'running',
    chatEmbedUrl: 'https://example.com/live/chat',
  );

  final testYouTubeLiveStreamLesson = LessonDto(
    id: '5',
    chapterId: '10',
    title: 'YouTube Live Session',
    type: LessonType.liveStream,
    progressStatus: LessonProgressStatus.notStarted,
    orderIndex: 4,
    duration: '60 min',
    isLocked: false,
    contentUrl: 'tp-asset-123',
    liveStreamProvider: 'TpStreams',
    streamStatus: 'running',
    chatEmbedUrl: 'https://www.youtube.com/live_chat?v=abc123xyz',
  );

  group('LiveStreamViewer Gating & Routing', () {
    testWidgets('renders FermionLobbyView for running Fermion session',
        (tester) async {
      await tester
          .pumpWidget(wrap(LiveStreamViewer(lesson: testFermionRunningLesson)));
      await tester.pumpAndSettle();

      expect(find.byType(FermionLobbyView), findsOneWidget);
      expect(find.text('Attend Class'), findsOneWidget);
    });

    testWidgets('renders ScheduledMessageView for scheduled Fermion session',
        (tester) async {
      await tester.pumpWidget(
          wrap(LiveStreamViewer(lesson: testFermionScheduledLesson)));
      await tester.pumpAndSettle();

      expect(find.byType(ScheduledMessageView), findsOneWidget);
      expect(find.text('This content will be unlocked soon.'), findsOneWidget);
      expect(find.byType(FermionLobbyView), findsNothing);

      // Unmount widget to cancel periodic polling timer cleanly
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
        'renders inline player for TpStreams session without chat and passes lessonId without onComplete',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          LiveStreamViewer(
            lesson: testTpStreamsRunningLesson,
            onComplete: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FermionLobbyView), findsNothing);
      expect(find.byType(ScheduledMessageView), findsNothing);
      expect(find.byType(AppWebView), findsNothing);
      expect(find.byType(ColoredBox), findsOneWidget);

      final playerFinder = find.byType(CustomVideoPlayer);
      expect(playerFinder, findsOneWidget);
      final player = tester.widget<CustomVideoPlayer>(playerFinder);
      expect(player.lessonId, testTpStreamsRunningLesson.id);
      expect(player.assetId, testTpStreamsRunningLesson.uuid);
      expect(player.thumbnailUrl, testTpStreamsRunningLesson.image);
      expect(player.onComplete, isNull);
    });

    testWidgets(
        'subscribes to videoAttemptNotifierProvider for attempt tracking when lessonId is passed',
        (tester) async {
      const explicitContentId = 12345;
      final lessonWithExplicitId = testTpStreamsRunningLesson.copyWith(
        id: explicitContentId.toString(),
      );

      await tester.pumpWidget(
        wrap(LiveStreamViewer(lesson: lessonWithExplicitId)),
      );
      await tester.pump();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(LiveStreamViewer)),
      );
      expect(
        container.exists(videoAttemptNotifierProvider(explicitContentId)),
        isTrue,
      );

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('renders AppWebView with theme=light in light mode',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          LiveStreamViewer(lesson: testTpStreamsWithChatLesson),
          isDark: false,
        ),
      );
      await tester.pump();

      expect(find.byType(FermionLobbyView), findsNothing);
      expect(find.byType(ScheduledMessageView), findsNothing);
      expect(find.byType(AppWebView), findsOneWidget);
      final webView = tester.widget<AppWebView>(find.byType(AppWebView));
      expect(webView.url, 'https://example.com/live/chat?theme=light');
      expect(webView.showHeader, isFalse);
      expect(webView.useSafeArea, isFalse);
    });

    testWidgets('renders AppWebView with theme=dark in dark mode',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          LiveStreamViewer(lesson: testTpStreamsWithChatLesson),
          isDark: true,
        ),
      );
      await tester.pump();

      expect(find.byType(AppWebView), findsOneWidget);
      final webView = tester.widget<AppWebView>(find.byType(AppWebView));
      expect(webView.url, 'https://example.com/live/chat?theme=dark');
    });

    testWidgets('renders AppWebView with dark_theme=1 for YouTube in dark mode',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          LiveStreamViewer(lesson: testYouTubeLiveStreamLesson),
          isDark: true,
        ),
      );
      await tester.pump();

      expect(find.byType(AppWebView), findsOneWidget);
      final webView = tester.widget<AppWebView>(find.byType(AppWebView));
      expect(
        webView.url,
        'https://www.youtube.com/live_chat?v=abc123xyz&theme=dark&dark_theme=1',
      );
    });

    testWidgets('falls back to raw chatEmbedUrl when URL is malformed',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const malformedUrl = 'https://example.com:abc/chat';
      final malformedLesson = testTpStreamsRunningLesson.copyWith(
        chatEmbedUrl: malformedUrl,
      );

      await tester.pumpWidget(
        wrap(LiveStreamViewer(lesson: malformedLesson)),
      );
      await tester.pump();

      expect(find.byType(AppWebView), findsOneWidget);
      final webView = tester.widget<AppWebView>(find.byType(AppWebView));
      expect(webView.url, malformedUrl);
    });

    testWidgets('suppresses AppWebView when TpStreams stream is completed',
        (tester) async {
      final completedLesson = testTpStreamsWithChatLesson.copyWith(
        streamStatus: 'completed',
      );

      await tester.pumpWidget(
        wrap(LiveStreamViewer(lesson: completedLesson)),
      );
      await tester.pump();

      expect(find.byType(AppWebView), findsNothing);
      expect(find.byType(ColoredBox), findsOneWidget);
    });

    testWidgets('suppresses AppWebView when TpStreams streamStatus is ended',
        (tester) async {
      final endedLesson = testTpStreamsWithChatLesson.copyWith(
        streamStatus: 'ended',
      );

      await tester.pumpWidget(
        wrap(LiveStreamViewer(lesson: endedLesson)),
      );
      await tester.pump();

      expect(find.byType(AppWebView), findsNothing);
      expect(find.byType(ColoredBox), findsOneWidget);
    });
  });

  group('LiveStreamViewer Polling', () {
    testWidgets('polls refreshLesson every 5 seconds while scheduled',
        (tester) async {
      final fakeRepo = FakeCourseRepository();
      await tester.pumpWidget(
        wrap(
          LiveStreamViewer(lesson: testFermionScheduledLesson),
          overrides: [
            courseRepositoryProvider.overrideWith((ref) async => fakeRepo),
          ],
        ),
      );
      await tester.pump();

      expect(fakeRepo.refreshLessonCallCount, 0);

      // Advance clock by 5 seconds to trigger first periodic poll
      await tester.pump(const Duration(seconds: 5));
      expect(fakeRepo.refreshLessonCallCount, 1);
      expect(fakeRepo.lastRefreshedLessonId, '2');

      // Advance clock by another 5 seconds to trigger second poll
      await tester.pump(const Duration(seconds: 5));
      expect(fakeRepo.refreshLessonCallCount, 2);

      // Clean up timer by unmounting widget
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('cancels polling timer when isScheduled becomes false',
        (tester) async {
      final fakeRepo = FakeCourseRepository();
      final scheduledViewer =
          LiveStreamViewer(lesson: testFermionScheduledLesson);
      final runningViewer = LiveStreamViewer(lesson: testFermionRunningLesson);

      await tester.pumpWidget(
        wrap(
          scheduledViewer,
          overrides: [
            courseRepositoryProvider.overrideWith((ref) async => fakeRepo),
          ],
        ),
      );
      await tester.pump();

      await tester.pump(const Duration(seconds: 5));
      expect(fakeRepo.refreshLessonCallCount, 1);

      // Update widget with non-scheduled lesson
      await tester.pumpWidget(
        wrap(
          runningViewer,
          overrides: [
            courseRepositoryProvider.overrideWith((ref) async => fakeRepo),
          ],
        ),
      );
      await tester.pump();

      // Advance time by 5 more seconds; no new refresh call should occur
      await tester.pump(const Duration(seconds: 5));
      expect(fakeRepo.refreshLessonCallCount, 1);
    });
  });

  group('Fermion WebView exit', () {
    setUp(() {
      _FakePlatformWebViewController.stageExitChannel = null;
      _FakePlatformWebViewController.loadedHtml = null;
      _FakePlatformWebViewController.htmlLoadCount = 0;
    });

    String readExitNonce(String html) {
      return RegExp(
        r"window.FermionStageExit.postMessage\('([^']+)'\)",
      ).firstMatch(html)!.group(1)!;
    }

    Future<AppWebView> openWebView(
        WidgetTester tester, LessonDto lesson) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (_) async {
        return null;
      });
      const permissions =
          MethodChannel('flutter.baseflow.com/permissions/methods');
      messenger.setMockMethodCallHandler(permissions, (call) async {
        final requested = (call.arguments as List).cast<int>();
        return {for (final permission in requested) permission: 1};
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
        messenger.setMockMethodCallHandler(permissions, null);
      });
      await tester.pumpWidget(
        wrap(
          Navigator(
            onGenerateRoute: (_) =>
                AppRoute(page: FermionLobbyView(lesson: lesson)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Attend Class'));
      await tester.pumpAndSettle();
      return tester.widget<AppWebView>(find.byType(AppWebView));
    }

    testWidgets('closes only for the verified stage exit bridge message',
        (tester) async {
      final webView = await openWebView(tester, testFermionRunningLesson);
      expect(webView.onNavigationRequest, isNull);
      final html = _FakePlatformWebViewController.loadedHtml!;
      final channel = _FakePlatformWebViewController.stageExitChannel!;
      final nonce = readExitNonce(html);
      expect(html, contains('event.source === frame.contentWindow'));
      expect(html, contains('event.origin === frame.dataset.origin'));
      expect(html, contains("event.data?.type === 'webrtc:left-stage'"));
      expect(html, contains('data-origin="https://fermion.embed"'));

      channel.onMessageReceived(const JavaScriptMessage(message: 'unverified'));
      await tester.pumpAndSettle();
      expect(find.byType(AppWebView), findsOneWidget);

      channel.onMessageReceived(JavaScriptMessage(message: nonce));
      channel.onMessageReceived(JavaScriptMessage(message: nonce));
      await tester.pumpAndSettle();
      expect(find.byType(AppWebView), findsNothing);
      expect(find.byType(FermionLobbyView), findsOneWidget);
    });

    testWidgets('ignores a stale nonce from the previous WebView',
        (tester) async {
      await openWebView(tester, testFermionRunningLesson);
      final staleNonce =
          readExitNonce(_FakePlatformWebViewController.loadedHtml!);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Attend Class'));
      await tester.pumpAndSettle();
      final currentNonce =
          readExitNonce(_FakePlatformWebViewController.loadedHtml!);
      final channel = _FakePlatformWebViewController.stageExitChannel!;
      expect(currentNonce, isNot(staleNonce));

      channel.onMessageReceived(JavaScriptMessage(message: staleNonce));
      await tester.pumpAndSettle();
      expect(find.byType(AppWebView), findsOneWidget);

      channel.onMessageReceived(JavaScriptMessage(message: currentNonce));
      await tester.pumpAndSettle();
      expect(find.byType(AppWebView), findsNothing);
    });

    testWidgets('closes the live route underneath another route',
        (tester) async {
      await openWebView(tester, testFermionRunningLesson);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(navigator.push<void>(
        AppRoute<void>(page: const Text('Covering route')),
      ));
      await tester.pumpAndSettle();

      final nonce = readExitNonce(_FakePlatformWebViewController.loadedHtml!);
      _FakePlatformWebViewController.stageExitChannel!.onMessageReceived(
        JavaScriptMessage(message: nonce),
      );
      await tester.pumpAndSettle();

      expect(find.text('Covering route'), findsOneWidget);
      expect(find.byType(AppWebView, skipOffstage: false), findsNothing);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(find.byType(FermionLobbyView), findsOneWidget);
    });

    testWidgets('offers retry for the live embed but ignores other resources',
        (tester) async {
      final webView = await openWebView(tester, testFermionRunningLesson);
      final retry = find.text('Retry');

      _FakePlatformNavigationDelegate.reportResourceError(
        const WebResourceError(
          errorCode: -2,
          description: 'Failed to load a resource',
          isForMainFrame: false,
          url: 'https://fermion.embed/asset.js',
        ),
      );
      await tester.pumpAndSettle();
      expect(retry, findsNothing);

      _FakePlatformNavigationDelegate.reportResourceError(
        WebResourceError(
          errorCode: -2,
          description: 'Failed to load the embed',
          isForMainFrame: false,
          url: webView.url,
        ),
      );
      await tester.pumpAndSettle();
      expect(retry, findsOneWidget);
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(_FakePlatformWebViewController.htmlLoadCount, 2);
      expect(retry, findsNothing);

      _FakePlatformNavigationDelegate.reportHttpError(
        HttpResponseError(
          request: WebResourceRequest(uri: Uri.parse(webView.url)),
          response: const WebResourceResponse(statusCode: 503, uri: null),
        ),
      );
      await tester.pumpAndSettle();
      expect(retry, findsOneWidget);
    });

    testWidgets('leaves recording navigation to the WebView', (tester) async {
      final webView = await openWebView(
        tester,
        testFermionRunningLesson.copyWith(
          streamStatus: 'Completed',
          showRecordedVideo: true,
        ),
      );
      expect(webView.initialHtml, isNull);
      expect(_FakePlatformWebViewController.stageExitChannel, isNull);
    });
  });

  group('FermionLobbyView Metadata and Semantics', () {
    testWidgets('groups duration and start time inside semantic container',
        (tester) async {
      await tester
          .pumpWidget(wrap(FermionLobbyView(lesson: testFermionRunningLesson)));
      await tester.pumpAndSettle();

      // Find by semantics label on the grouped metadata card
      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label != null &&
            widget.properties.label!.contains('Session details:') &&
            widget.properties.label!.contains('Duration: 60 minutes'),
      );

      expect(semanticsFinder, findsOneWidget);
    });

    testWidgets(
        'allows video orientations on attend class and restores device default orientations on pop',
        (tester) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final log = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        log.add(call);
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await tester.pumpWidget(
        wrap(
          Navigator(
            onGenerateRoute: (settings) => AppRoute(
              page: FermionLobbyView(lesson: testFermionRunningLesson),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final attendButton = find.text('Attend Class');
      expect(attendButton, findsOneWidget);

      await tester.tap(attendButton);
      await tester.pumpAndSettle();

      expect(
        log.any(
          (c) =>
              c.method == 'SystemChrome.setPreferredOrientations' &&
              (c.arguments as List).contains('DeviceOrientation.landscapeLeft'),
        ),
        isTrue,
      );

      final backButton = find.byType(AppBackButton);
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(log.last.method, 'SystemChrome.setPreferredOrientations');
      expect(
        log.last.arguments,
        equals(['DeviceOrientation.portraitUp']),
      );
    });
  });
}
