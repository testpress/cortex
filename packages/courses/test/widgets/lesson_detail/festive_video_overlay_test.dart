// ignore_for_file: depend_on_referenced_packages

import 'dart:async';

import 'package:core/core.dart';
import 'package:courses/widgets/lesson_detail/festive_video_overlay.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

class _FakeController extends PlatformWebViewController {
  _FakeController(super.params, this.platform) : super.implementation();

  final _FakeWebViewPlatform platform;
  Uri? loadedUri;
  Color? backgroundColor;

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setBackgroundColor(Color color) async {
    backgroundColor = color;
  }

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {
    platform.delegate = handler as _FakeDelegate;
  }

  @override
  Future<void> loadRequest(LoadRequestParams params) async {
    loadedUri = params.uri;
    platform.latestController = this;
  }

  @override
  Future<Object> runJavaScriptReturningResult(String javaScript) async {
    return platform.domHasFestiveArt;
  }
}

class _FakeDelegate extends PlatformNavigationDelegate {
  _FakeDelegate(super.params) : super.implementation();

  FutureOr<void> Function(String url)? onPageFinished;
  void Function(WebResourceError error)? onWebResourceError;

  @override
  Future<void> setOnPageFinished(
    void Function(String url) onPageFinished,
  ) async {
    this.onPageFinished = onPageFinished;
  }

  @override
  Future<void> setOnWebResourceError(
    void Function(WebResourceError error) onWebResourceError,
  ) async {
    this.onWebResourceError = onWebResourceError;
  }

  @override
  Future<void> setOnHttpError(
    void Function(HttpResponseError error) onHttpError,
  ) async {}

  @override
  Future<void> setOnNavigationRequest(
    FutureOr<NavigationDecision> Function(NavigationRequest request)
        onNavigationRequest,
  ) async {}

  @override
  Future<void> setOnProgress(void Function(int progress) onProgress) async {}

  @override
  Future<void> setOnPageStarted(
    void Function(String url) onPageStarted,
  ) async {}

  @override
  Future<void> setOnUrlChange(
      void Function(UrlChange change) onUrlChange) async {}

  @override
  Future<void> setOnHttpAuthRequest(
    void Function(HttpAuthRequest request) onHttpAuthRequest,
  ) async {}
}

class _FakeWidget extends PlatformWebViewWidget {
  _FakeWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox(key: Key('overlay-web'));
}

class _FakeWebViewPlatform extends WebViewPlatform {
  _FakeController? latestController;
  _FakeDelegate? delegate;
  bool domHasFestiveArt = true;

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) =>
      _FakeController(params, this);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) =>
      _FakeDelegate(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) =>
      _FakeWidget(params);
}

class _StaticFestiveCampaign extends FestiveCampaign {
  _StaticFestiveCampaign(this._initial);

  final FestiveCampaignDto? _initial;

  @override
  FestiveCampaignDto? build() => _initial;
}

void main() {
  late _FakeWebViewPlatform fakePlatform;
  late WebViewPlatform? previousPlatform;

  setUp(() {
    previousPlatform = WebViewPlatform.instance;
    fakePlatform = _FakeWebViewPlatform();
    WebViewPlatform.instance = fakePlatform;
  });

  tearDown(() {
    if (previousPlatform != null) {
      WebViewPlatform.instance = previousPlatform;
    }
  });

  testWidgets('hides when no active overlay URL is provided', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: FestiveVideoOverlay(),
        ),
      ),
    );

    expect(find.byKey(const Key('overlay-web')), findsNothing);
    expect(fakePlatform.latestController, isNull);
  });

  testWidgets('hides when allowlist is empty or rejects foreign overlay host', (
    tester,
  ) async {
    const overlayUrl =
        'https://rays.testpress.in/festives/app/video-player/?v=1.3';

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          festiveCampaignProvider.overrideWith(
            () => _StaticFestiveCampaign(
              const FestiveCampaignDto(
                occasion: 'new_year',
                videoPlayerOverlayUrl: overlayUrl,
              ),
            ),
          ),
        ],
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: FestiveVideoOverlay(),
        ),
      ),
    );

    expect(find.byKey(const Key('overlay-web')), findsNothing);
    expect(fakePlatform.latestController, isNull);
  });

  testWidgets(
    'loads transparent WebView when URL is active and reveals only when festive DOM exists',
    (tester) async {
      const overlayUrl =
          'https://rays.testpress.in/festives/app/video-player/?v=1.3';

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            festiveCampaignProvider.overrideWith(
              () => _StaticFestiveCampaign(
                const FestiveCampaignDto(
                  occasion: 'new_year',
                  videoPlayerOverlayUrl: overlayUrl,
                ),
              ),
            ),
          ],
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: FestiveVideoOverlay(
              apiBaseUrl: 'https://rays.testpress.in',
            ),
          ),
        ),
      );

      expect(fakePlatform.latestController?.loadedUri.toString(), overlayUrl);
      expect(
        fakePlatform.latestController?.backgroundColor,
        const Color(0x00000000),
      );

      var visibility = tester.widget<Visibility>(find.byType(Visibility));
      expect(visibility.visible, isFalse);

      await fakePlatform.delegate?.onPageFinished?.call(overlayUrl);
      await tester.pump();

      visibility = tester.widget<Visibility>(find.byType(Visibility));
      expect(visibility.visible, isTrue);

      // Verify main-frame load failure hides overlay safely.
      fakePlatform.delegate?.onWebResourceError?.call(
        const WebResourceError(
          errorCode: -2,
          description: 'net::ERR_INTERNET_DISCONNECTED',
          isForMainFrame: true,
        ),
      );
      await tester.pump();

      visibility = tester.widget<Visibility>(find.byType(Visibility));
      expect(visibility.visible, isFalse);
    },
  );
}
