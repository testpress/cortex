import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

void main() {
  setUpAll(() {
    WebViewPlatform.instance = _FakeWebViewPlatform();
  });

  setUp(() {
    _FakePlatformWebViewController.lastLoadedHtml = null;
    _FakePlatformWebViewController.loadCount = 0;
    _FakePlatformWebViewController.registeredChannels.clear();
  });

  Widget wrap(Widget child, {bool isDark = false}) {
    final config = isDark ? DesignConfig.dark() : DesignConfig.defaults();
    return LocalizationProvider(
      child: Builder(
        builder: (context) {
          final locale = LocalizationProvider.of(context).locale;
          return WidgetsApp(
            color: const Color(0xFF000000),
            locale: locale,
            localizationsDelegates: LocalizationProvider.delegates,
            pageRouteBuilder:
                <T>(RouteSettings settings, WidgetBuilder builder) =>
                    PageRouteBuilder<T>(
                      settings: settings,
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          builder(context),
                    ),
            home: DesignProvider(config: config, child: child),
          );
        },
      ),
    );
  }

  group('AppHtml HTML Generation', () {
    test(
      'includes invertEquationImages invocation in cleanAll for dark mode',
      () {
        final html = AppHtml.buildHtmlDocument(
          content: '<p>Question</p>',
          bgCss: '#121212',
          txCss: '#ffffff',
          fontSize: 16.0,
          isDark: true,
        );

        expect(html, contains('invertEquationImages();'));
        expect(html, contains('function invertEquationImages()'));
        expect(html, contains('wirisformula'));
        expect(html, contains('codecogs.com'));
        expect(html, contains('/questions/'));
        expect(html, contains('filter = \'invert(1)\''));
      },
    );

    test(
      'omits invertEquationImages invocation in cleanAll for light mode',
      () {
        final html = AppHtml.buildHtmlDocument(
          content: '<p>Question</p>',
          bgCss: '#ffffff',
          txCss: '#000000',
          fontSize: 16.0,
          isDark: false,
        );

        // CleanAll should NOT call invertEquationImages in light mode
        expect(html, isNot(contains('invertEquationImages();')));
      },
    );

    test(
      'includes responsive video and iframe framing rules and setupMediaSizing JS',
      () {
        final html = AppHtml.buildHtmlDocument(
          content:
              '<video controls src="https://example.com/solution.mp4"></video>'
              '<iframe width="560" height="315" src="https://www.youtube.com/embed/abc"></iframe>',
          bgCss: '#ffffff',
          txCss: '#000000',
          fontSize: 16.0,
          isDark: false,
        );

        expect(html, contains('video {'));
        expect(html, contains('width: 100% !important;'));
        expect(html, contains('object-fit: contain;'));
        expect(html, contains('iframe {'));
        expect(html, contains('aspect-ratio: 16 / 9;'));
        expect(html, contains('function setupMediaSizing()'));
        expect(html, contains('setupMediaSizing();'));
        expect(html, contains("video.preload = 'metadata'"));
        expect(
          html,
          contains("video.addEventListener('loadedmetadata', sendHeight)"),
        );
        expect(html, contains('iframe.style.aspectRatio'));
      },
    );

    test(
      'includes MathJax container overflow rules and fitEquationsToWidth JS',
      () {
        final html = AppHtml.buildHtmlDocument(
          content: r'<p>\[[a] = [Etb] = ML^2 T^{-2} \times T \times L^2\]</p>',
          bgCss: '#ffffff',
          txCss: '#000000',
          fontSize: 15.0,
          isDark: false,
        );

        expect(html, contains('display: block;'));
        expect(html, contains('max-width: 100%;'));
        expect(html, contains('mjx-container {'));
        expect(html, contains('overflow-x: auto;'));
        expect(html, contains('overflow-y: hidden;'));
        expect(html, contains('function hashString(str)'));
        expect(html, contains('function fitEquationsToWidth(force)'));
        expect(html, contains('function findEquationContainerWidth(el)'));
        expect(html, contains('fitEquationsToWidth();'));
        expect(html, contains('fitEquationsToWidth(true);'));
        expect(html, contains('hashString(mjx.innerHTML)'));
        expect(html, contains('renderedWidth > availableWidth'));
        expect(html, contains('if (window._isSignaled) {'));
      },
    );
  });

  group('AppHtml WebView Controller Integration', () {
    testWidgets('loads HTML with invertEquationImages() in dark mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const AppHtml(data: '<p>Question with math</p>'), isDark: true),
      );
      await tester.pump();

      final loadedHtml = _FakePlatformWebViewController.lastLoadedHtml;
      expect(loadedHtml, isNotNull);
      expect(loadedHtml, contains('invertEquationImages();'));
    });

    testWidgets('loads HTML without invertEquationImages() in light mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const AppHtml(data: '<p>Question with math</p>'), isDark: false),
      );
      await tester.pump();

      final loadedHtml = _FakePlatformWebViewController.lastLoadedHtml;
      expect(loadedHtml, isNotNull);
      expect(loadedHtml, isNot(contains('invertEquationImages();')));
    });

    testWidgets('reloads HTML when fontSize or theme changes', (tester) async {
      await tester.pumpWidget(
        wrap(
          const AppHtml(data: '<p>Equation</p>', fontSize: 15),
          isDark: false,
        ),
      );
      await tester.pump();

      expect(_FakePlatformWebViewController.loadCount, 1);
      expect(_FakePlatformWebViewController.lastLoadedHtml, contains('15.0px'));

      await tester.pumpWidget(
        wrap(
          const AppHtml(data: '<p>Equation</p>', fontSize: 18),
          isDark: true,
        ),
      );
      await tester.pump();

      expect(_FakePlatformWebViewController.loadCount, 2);
      expect(_FakePlatformWebViewController.lastLoadedHtml, contains('18.0px'));
      expect(
        _FakePlatformWebViewController.lastLoadedHtml,
        contains('invertEquationImages();'),
      );
    });

    testWidgets(
      'omits MessageChannel when onMessage is null and reloads when toggled',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const AppHtml(
              data: '<iframe src="https://www.youtube.com/embed/abc"></iframe>',
            ),
          ),
        );
        await tester.pump();

        expect(
          _FakePlatformWebViewController.registeredChannels,
          isNot(contains('MessageChannel')),
        );
        expect(_FakePlatformWebViewController.loadCount, 1);

        await tester.pumpWidget(
          wrap(
            AppHtml(
              data: '<iframe src="https://www.youtube.com/embed/abc"></iframe>',
              onMessage: (_) {},
            ),
          ),
        );
        await tester.pump();

        expect(
          _FakePlatformWebViewController.registeredChannels,
          contains('MessageChannel'),
        );
        // Android addJavascriptInterface requires a reload when data is unchanged.
        expect(_FakePlatformWebViewController.loadCount, 2);

        await tester.pumpWidget(
          wrap(
            const AppHtml(
              data: '<iframe src="https://www.youtube.com/embed/abc"></iframe>',
            ),
          ),
        );
        await tester.pump();

        expect(
          _FakePlatformWebViewController.registeredChannels,
          isNot(contains('MessageChannel')),
        );
        expect(_FakePlatformWebViewController.loadCount, 3);
      },
    );
  });
}

class _FakePlatformWebViewController extends PlatformWebViewController {
  _FakePlatformWebViewController(super.params) : super.implementation();

  static String? lastLoadedHtml;
  static int loadCount = 0;
  static final List<String> registeredChannels = [];

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setBackgroundColor(Color color) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {}

  @override
  Future<void> addJavaScriptChannel(
    JavaScriptChannelParams javaScriptChannelParams,
  ) async {
    registeredChannels.add(javaScriptChannelParams.name);
  }

  @override
  Future<void> removeJavaScriptChannel(String javaScriptChannelName) async {
    registeredChannels.remove(javaScriptChannelName);
  }

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {
    lastLoadedHtml = html;
    loadCount++;
  }
}

class _FakePlatformWebViewWidget extends PlatformWebViewWidget {
  _FakePlatformWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _FakePlatformNavigationDelegate extends PlatformNavigationDelegate {
  _FakePlatformNavigationDelegate(super.params) : super.implementation();

  @override
  Future<void> setOnNavigationRequest(
    NavigationRequestCallback onNavigationRequest,
  ) async {}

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
  ) async {}
}

class _FakeWebViewPlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return _FakePlatformWebViewController(params);
  }

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    return _FakePlatformWebViewWidget(params);
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) {
    return _FakePlatformNavigationDelegate(params);
  }
}
