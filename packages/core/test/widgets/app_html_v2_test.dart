import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/link.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

void main() {
  setUpAll(() {
    WebViewPlatform.instance = _FakeWebViewPlatform();
  });

  Widget wrap(Widget child) {
    return LocalizationProvider(
      child: Builder(
        builder: (context) {
          final locale = LocalizationProvider.of(context).locale;
          return DesignProvider(
            config: DesignConfig.defaults(),
            child: WidgetsApp(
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
              home: child,
            ),
          );
        },
      ),
    );
  }

  group('AppHtmlV2 Iframe Embed Support', () {
    testWidgets(
      'intercepts <iframe> and renders AppIframeView with 16:9 default',
      (tester) async {
        const html = '''
        <div>
          <p>Product introduction</p>
          <iframe src="https://www.youtube.com/embed/NlDHY1ckxf4" frameborder="0"></iframe>
        </div>
      ''';

        await tester.pumpWidget(wrap(const AppHtmlV2(data: html)));
        await tester.pump();

        final iframeFinder = find.byType(AppIframeView);
        expect(iframeFinder, findsOneWidget);

        final iframeWidget = tester.widget<AppIframeView>(iframeFinder);
        expect(iframeWidget.src, 'https://www.youtube.com/embed/NlDHY1ckxf4');
        expect(iframeWidget.aspectRatio, 16 / 9);
      },
    );

    testWidgets(
      'calculates custom aspect ratio from width and height attributes',
      (tester) async {
        const html = '''
        <iframe src="https://www.youtube.com/embed/12345" width="400" height="300"></iframe>
      ''';

        await tester.pumpWidget(wrap(const AppHtmlV2(data: html)));
        await tester.pump();

        final iframeFinder = find.byType(AppIframeView);
        expect(iframeFinder, findsOneWidget);

        final iframeWidget = tester.widget<AppIframeView>(iframeFinder);
        expect(iframeWidget.aspectRatio, 400 / 300);
      },
    );

    testWidgets('renders iframe from user product description HTML', (
      tester,
    ) async {
      const html = '''
<html><body><p>SMASH PYQs by Shubham Sir anchors Mains prep where it matters most: PYQs—because at least 60% of GS questions link directly or indirectly to them. From Oct 1 to Jan 31, cover all four GS papers with 600+ PYQs, alternate-day live answer writing, and micro-theme–wise “X-Factor” notes plus topper answers. Build structured content, master frameworks, and replicate proven presentations. See real PYQ linkages (GS1/GS2), repeated themes (RPA, Attorney General), and high hit ratios achieved via PYQ-centric strategy. Obtain a single-source workbook for each Microtheme and walk away with ready-made, high-quality answers.<br/>
 </p>
<p> </p>
<div>
<div><span class="embed-responsive embed-responsive-16by9 sm:w-3/4 block aspect-w-16 aspect-h-9 sm:aspect-h-7 sm:aspect-w-10"><iframe frameborder="0" height="310" src="https://www.youtube.com/embed/NlDHY1ckxf4?si=sgsPAMaX2xjOmBUw" width="560"></iframe> </span></div>
</div>
<p> </p>
<p> </p>
<p><strong>The most detailed course on PYQs </strong></p>
</body></html>
''';

      await tester.pumpWidget(
        wrap(SingleChildScrollView(child: AppHtmlV2(data: html))),
      );
      await tester.pump();

      final iframeFinder = find.byType(AppIframeView);
      expect(iframeFinder, findsOneWidget);

      final iframeWidget = tester.widget<AppIframeView>(iframeFinder);
      expect(
        iframeWidget.src,
        'https://www.youtube.com/embed/NlDHY1ckxf4?si=sgsPAMaX2xjOmBUw',
      );
      expect(iframeWidget.aspectRatio, 560 / 310);
    });

    testWidgets('ignores empty src iframe without crashing', (tester) async {
      const html = '''
        <iframe src="" frameborder="0"></iframe>
      ''';

      await tester.pumpWidget(wrap(const AppHtmlV2(data: html)));
      await tester.pump();

      expect(find.byType(AppIframeView), findsNothing);
    });

    testWidgets(
      'skips non-YouTube iframes completely without rendering AppIframeView',
      (tester) async {
        const html = '''
        <iframe src="https://player.vimeo.com/video/76979871" frameborder="0"></iframe>
        <iframe src="https://www.dailymotion.com/embed/video/x7tgad0" frameborder="0"></iframe>
        <iframe src="https://evil.com/embed/video" frameborder="0"></iframe>
        <iframe src="https://www.youtube.com/watch?v=dQw4w9WgXcQ" frameborder="0"></iframe>
      ''';

        await tester.pumpWidget(wrap(const AppHtmlV2(data: html)));
        await tester.pump();

        expect(find.byType(AppIframeView), findsNothing);
      },
    );

    group('AppHtmlV2.parseAspectRatio', () {
      test('calculates correct aspect ratio from positive numbers', () {
        expect(AppHtmlV2.parseAspectRatio('640', '360'), 640 / 360);
        expect(AppHtmlV2.parseAspectRatio('560', '315'), 560 / 315);
        expect(AppHtmlV2.parseAspectRatio('400', '300'), 4 / 3);
      });

      test('falls back to 16:9 for percentage dimensions', () {
        expect(AppHtmlV2.parseAspectRatio('100%', '300'), 16 / 9);
        expect(AppHtmlV2.parseAspectRatio('100%', '100%'), 16 / 9);
        expect(AppHtmlV2.parseAspectRatio('500', '100%'), 16 / 9);
      });

      test('falls back to 16:9 for null or empty dimensions', () {
        expect(AppHtmlV2.parseAspectRatio(null, null), 16 / 9);
        expect(AppHtmlV2.parseAspectRatio('640', null), 16 / 9);
        expect(AppHtmlV2.parseAspectRatio(null, '360'), 16 / 9);
        expect(AppHtmlV2.parseAspectRatio('', ''), 16 / 9);
      });

      test('falls back to 16:9 for zero, negative, or invalid dimensions', () {
        expect(AppHtmlV2.parseAspectRatio('0', '360'), 16 / 9);
        expect(AppHtmlV2.parseAspectRatio('640', '0'), 16 / 9);
        expect(AppHtmlV2.parseAspectRatio('-640', '360'), 16 / 9);
        expect(AppHtmlV2.parseAspectRatio('invalid', 'auto'), 16 / 9);
      });

      test('supports custom default ratio', () {
        expect(
          AppHtmlV2.parseAspectRatio(null, null, defaultRatio: 4 / 3),
          4 / 3,
        );
      });
    });
  });

  // Note: OptionCard, AssessmentOptionCard, and TestQuestionCard (question, direction,
  // and explanation) all delegate directly to AppHtmlV2 without custom image builders
  // or overrides, so dark-mode image handling here covers all exam surfaces.
  group('AppHtmlV2 Dark Mode Equation Color Inversion', () {
    Widget wrapWithConfig(Widget child, DesignConfig config) {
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

    testWidgets(
      'wraps reliably identified formula image in ColorFiltered in dark mode',
      (tester) async {
        const html = '''
        <p>If <img class="Wirisformula" src="https://d3r010pg6yymlb.cloudfront.net/institute/teammatesacademy/questions/8f5fa48f3ad940dcb50f613a829dde2e.gif" height="22" width="27" alt="22" /> then find</p>
      ''';

        await tester.pumpWidget(
          wrapWithConfig(const AppHtmlV2(data: html), DesignConfig.dark()),
        );
        await tester.pump();

        final colorFilteredFinder = find.byType(ColorFiltered);
        expect(colorFilteredFinder, findsOneWidget);
      },
    );

    testWidgets(
      'backs non-formula images with a light surface sized to image dimensions in dark mode',
      (tester) async {
        const html = '''
          <p><img height="18" src="https://example.com/qs/34a3381d50924a728cc7e389a7b0f365.gif" width="35"/></p>
          <p><img height="120" src="https://example.com/diagrams/cell.png" width="160"/></p>
          <p><img height="18" src="file:///cache/option.gif" width="42"/></p>
          <p><img class="Wirisformula" height="18" src="https://example.com/questions/formula.gif" width="35"/></p>
        ''';
        const content = Center(
          child: SizedBox(width: 320, child: AppHtmlV2(data: html)),
        );
        final lightBacking = find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox && widget.color == const Color(0xFFFFFFFF),
        );

        await tester.pumpWidget(wrapWithConfig(content, DesignConfig.dark()));
        await tester.pump();
        expect(lightBacking, findsNWidgets(3));
        expect(find.byType(ColorFiltered), findsOneWidget);

        // Verify the light backing wraps only the image dimensions, not the full container width.
        expect(tester.getSize(lightBacking.at(0)), const Size(35, 18));
        expect(tester.getSize(lightBacking.at(1)), const Size(160, 120));
        expect(tester.getSize(lightBacking.at(2)), const Size(42, 18));

        await tester.pumpWidget(
          wrapWithConfig(content, DesignConfig.defaults()),
        );
        await tester.pump();
        expect(lightBacking, findsNothing);
        expect(find.byType(ColorFiltered), findsNothing);
      },
    );

    testWidgets(
      'inverts legacy /questions/ images only when height <= 50 and inline align is set',
      (tester) async {
        const content = AppHtmlV2(
          data:
              '<p><img src="https://example.com/questions/legacy.gif" align="absmiddle" height="18" width="35"/></p>'
              '<p><img src="https://example.com/questions/unaligned.gif" height="18" width="35"/></p>'
              '<p><img src="https://example.com/questions/legacy_no_height.gif"/></p>',
        );
        final lightBacking = find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox && widget.color == const Color(0xFFFFFFFF),
        );

        await tester.pumpWidget(wrapWithConfig(content, DesignConfig.dark()));
        await tester.pump();
        expect(find.byType(ColorFiltered), findsOneWidget);
        expect(lightBacking, findsNWidgets(2));
      },
    );

    testWidgets(
      'shrinks wide image backing to fit container width and keeps inline image dimensions in dark mode',
      (tester) async {
        const html = '''
          <p><img src="https://example.com/diagrams/wide.png" width="600" height="200"/></p>
          <p>Before <img src="https://example.com/diagrams/inline.png" width="35" height="18"/> after</p>
        ''';
        const content = Center(
          child: SizedBox(width: 320, child: AppHtmlV2(data: html)),
        );
        final lightBacking = find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox && widget.color == const Color(0xFFFFFFFF),
        );

        await tester.pumpWidget(wrapWithConfig(content, DesignConfig.dark()));
        await tester.pump();
        expect(lightBacking, findsNWidgets(2));

        final wideSize = tester.getSize(lightBacking.at(0));
        expect(wideSize.width, lessThanOrEqualTo(320));
        expect(wideSize.height, greaterThan(0));
        expect(tester.getSize(lightBacking.at(1)), const Size(35, 18));
      },
    );

    testWidgets('does not wrap formula image in ColorFiltered in light mode', (
      tester,
    ) async {
      const html = '''
        <p>If <img class="Wirisformula" src="https://d3r010pg6yymlb.cloudfront.net/institute/teammatesacademy/questions/8f5fa48f3ad940dcb50f613a829dde2e.gif" height="22" width="27" alt="22" /> then find</p>
      ''';

      await tester.pumpWidget(
        wrapWithConfig(const AppHtmlV2(data: html), DesignConfig.defaults()),
      );
      await tester.pump();

      final colorFilteredFinder = find.byType(ColorFiltered);
      expect(colorFilteredFinder, findsNothing);
    });

    testWidgets(
      'does not wrap large question diagram (height > 50) in ColorFiltered in dark mode',
      (tester) async {
        const html = '''
        <p><img src="https://d2a0lhgw3cuuqb.cloudfront.net/institute/rays/questions/74ec10cab983484f9c19ecb5c6796bb8.png" height="523" width="779" alt="Diagram" /></p>
      ''';

        await tester.pumpWidget(
          wrapWithConfig(const AppHtmlV2(data: html), DesignConfig.dark()),
        );
        await tester.pump();

        final colorFilteredFinder = find.byType(ColorFiltered);
        expect(colorFilteredFinder, findsNothing);
      },
    );

    testWidgets('does not wrap question diagram without height in dark mode', (
      tester,
    ) async {
      const html = '''
        <p><img src="https://example.com/questions/heart_anatomy.png" alt="Anatomy" /></p>
      ''';

      await tester.pumpWidget(
        wrapWithConfig(const AppHtmlV2(data: html), DesignConfig.dark()),
      );
      await tester.pump();

      final colorFilteredFinder = find.byType(ColorFiltered);
      expect(colorFilteredFinder, findsNothing);
    });

    testWidgets(
      'wraps formula image with exact math class or engine even if height is over 50 in dark mode',
      (tester) async {
        const html = '''
        <p><img class="Wirisformula" src="https://example.com/matrix.png" height="65" width="120" alt="Matrix" /></p>
      ''';

        await tester.pumpWidget(
          wrapWithConfig(const AppHtmlV2(data: html), DesignConfig.dark()),
        );
        await tester.pump();

        final colorFilteredFinder = find.byType(ColorFiltered);
        expect(colorFilteredFinder, findsOneWidget);
      },
    );

    testWidgets(
      'does not wrap non-question emojis, icons, or classes containing aftermath in dark mode',
      (tester) async {
        const html = '''
        <div>
          <p><img class="aftermath-banner" src="https://example.com/banner.png" height="20" width="20" /></p>
          <p><img src="https://static.testpress.in/static/img/formula1_racing.png" height="22" width="22" /></p>
          <p><img src="https://static.testpress.in/static/img/emoji_star.gif" height="18" width="18" /></p>
        </div>
      ''';

        await tester.pumpWidget(
          wrapWithConfig(const AppHtmlV2(data: html), DesignConfig.dark()),
        );
        await tester.pump();

        final colorFilteredFinder = find.byType(ColorFiltered);
        expect(colorFilteredFinder, findsNothing);
      },
    );

    testWidgets(
      'reactively toggles ColorFiltered on theme switch without re-parsing HTML',
      (tester) async {
        const html = '''
        <p>If <img class="Wirisformula" src="https://d3r010pg6yymlb.cloudfront.net/institute/teammatesacademy/questions/8f5fa48f3ad940dcb50f613a829dde2e.gif" height="22" width="27" alt="22" /> then find</p>
      ''';

        final configNotifier = ValueNotifier<DesignConfig>(
          DesignConfig.defaults(),
        );

        await tester.pumpWidget(
          LocalizationProvider(
            child: Builder(
              builder: (context) {
                final locale = LocalizationProvider.of(context).locale;
                return ValueListenableBuilder<DesignConfig>(
                  valueListenable: configNotifier,
                  builder: (context, config, _) {
                    return WidgetsApp(
                      color: const Color(0xFF000000),
                      locale: locale,
                      localizationsDelegates: LocalizationProvider.delegates,
                      pageRouteBuilder:
                          <T>(RouteSettings settings, WidgetBuilder builder) =>
                              PageRouteBuilder<T>(
                                settings: settings,
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        builder(context),
                              ),
                      home: DesignProvider(
                        config: config,
                        child: const AppHtmlV2(data: html),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
        await tester.pump();

        // Initially Light Mode -> no ColorFiltered
        expect(find.byType(ColorFiltered), findsNothing);

        // Switch to Dark Mode dynamically -> ColorFiltered is immediately applied
        configNotifier.value = DesignConfig.dark();
        await tester.pump();
        expect(find.byType(ColorFiltered), findsOneWidget);

        // Switch back to Light Mode dynamically -> ColorFiltered is immediately removed
        configNotifier.value = DesignConfig.defaults();
        await tester.pump();
        expect(find.byType(ColorFiltered), findsNothing);
      },
    );
  });

  group('AppHtmlV2 Link Tap Handling', () {
    late UrlLauncherPlatform originalUrlLauncher;
    late _MockUrlLauncherPlatform mockUrlLauncher;

    setUp(() {
      originalUrlLauncher = UrlLauncherPlatform.instance;
      mockUrlLauncher = _MockUrlLauncherPlatform();
      UrlLauncherPlatform.instance = mockUrlLauncher;
    });

    tearDown(() {
      UrlLauncherPlatform.instance = originalUrlLauncher;
    });

    testWidgets(
      'launches http/https links externally via LaunchMode.externalApplication',
      (tester) async {
        const html =
            '<p><a href="https://instagram.com/example">Follow Now</a></p>';
        await tester.pumpWidget(wrap(const AppHtmlV2(data: html)));
        await tester.pumpAndSettle();

        final linkFinder = find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText().contains('Follow Now'),
        );
        await tester.tapAt(
          tester.getTopLeft(linkFinder) + const Offset(10, 10),
        );
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 3));

        expect(mockUrlLauncher.launchedUrls, ['https://instagram.com/example']);
        expect(mockUrlLauncher.launchedModes, [
          PreferredLaunchMode.externalApplication,
        ]);
      },
    );

    testWidgets(
      'handles launchUrl returning false gracefully without throwing',
      (tester) async {
        mockUrlLauncher.launchUrlResult = false;
        const html =
            '<p><a href="https://instagram.com/example">Follow Now</a></p>';
        await tester.pumpWidget(wrap(const AppHtmlV2(data: html)));
        await tester.pumpAndSettle();

        final linkFinder = find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText().contains('Follow Now'),
        );
        await tester.tapAt(
          tester.getTopLeft(linkFinder) + const Offset(10, 10),
        );
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 3));

        expect(mockUrlLauncher.launchedUrls, ['https://instagram.com/example']);
      },
    );

    testWidgets('ignores non-http/https schemes', (tester) async {
      const html = '<p><a href="intent://instagram.com">Open App</a></p>';
      await tester.pumpWidget(wrap(const AppHtmlV2(data: html)));
      await tester.pumpAndSettle();

      final linkFinder = find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains('Open App'),
      );
      await tester.tapAt(tester.getTopLeft(linkFinder) + const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(mockUrlLauncher.launchedUrls, isEmpty);
    });
  });
}

class _MockUrlLauncherPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform {
  final List<String> launchedUrls = [];
  final List<PreferredLaunchMode> launchedModes = [];
  bool launchUrlResult = true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launchedUrls.add(url);
    launchedModes.add(options.mode);
    return launchUrlResult;
  }
}

class _FakePlatformWebViewController extends PlatformWebViewController {
  _FakePlatformWebViewController(super.params) : super.implementation();

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setBackgroundColor(Color color) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {}

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {}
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
