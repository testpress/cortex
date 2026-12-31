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
  void Function(HttpResponseError error)? onHttpError;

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
  ) async {
    this.onHttpError = onHttpError;
  }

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

void main() {
  late _FakeWebViewPlatform fakePlatform;
  WebViewPlatform? previousPlatform;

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
      ProviderScope(
        overrides: [festiveCampaignProvider.overrideWith((ref) async => null)],
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: FestiveVideoOverlay(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('overlay-web')), findsNothing);
    expect(fakePlatform.latestController, isNull);
  });

  testWidgets('ignores non-HTTPS overlay URLs cleanly', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          festiveCampaignProvider.overrideWith(
            (ref) async => const FestiveCampaignDto(
              occasion: 'new_year',
              videoPlayerOverlayUrl: 'http://cdn.example.com/overlay',
            ),
          ),
        ],
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: FestiveVideoOverlay(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('overlay-web')), findsNothing);
    expect(fakePlatform.latestController, isNull);
  });

  Future<void> pumpActiveOverlay(WidgetTester tester, String overlayUrl) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          festiveCampaignProvider.overrideWith(
            (ref) async => FestiveCampaignDto(
              occasion: 'new_year',
              videoPlayerOverlayUrl: overlayUrl,
            ),
          ),
        ],
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: FestiveVideoOverlay(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets(
    'loads transparent WebView when HTTPS URL is active and reveals only when festive DOM exists',
    (tester) async {
      const overlayUrl =
          'https://cdn.example.com/festives/app/video-player/?v=1.3';

      await pumpActiveOverlay(tester, overlayUrl);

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

  testWidgets(
    'keeps overlay visible on subresource HTTP 403 and hides only when overlay page fails',
    (tester) async {
      const overlayUrl =
          'https://staging.testpress.in/festives/app/video-player/?v=1.3';

      await pumpActiveOverlay(tester, overlayUrl);
      await fakePlatform.delegate?.onPageFinished?.call(overlayUrl);
      await tester.pump();

      var visibility = tester.widget<Visibility>(find.byType(Visibility));
      expect(visibility.visible, isTrue);

      // Secondary resource failure (e.g. /favicon.ico 403) must leave overlay visible.
      fakePlatform.delegate?.onHttpError?.call(
        HttpResponseError(
          request: WebResourceRequest(
            uri: Uri.parse('https://staging.testpress.in/favicon.ico'),
          ),
          response: const WebResourceResponse(uri: null, statusCode: 403),
        ),
      );
      await tester.pump();

      visibility = tester.widget<Visibility>(find.byType(Visibility));
      expect(visibility.visible, isTrue);

      // Failure on the overlay page itself hides the overlay.
      fakePlatform.delegate?.onHttpError?.call(
        HttpResponseError(
          request: WebResourceRequest(uri: Uri.parse(overlayUrl)),
          response: const WebResourceResponse(uri: null, statusCode: 403),
        ),
      );
      await tester.pump();

      visibility = tester.widget<Visibility>(find.byType(Visibility));
      expect(visibility.visible, isFalse);

      // Re-reveal, then verify missing request/response URI (e.g. iOS navigation error) also hides.
      await fakePlatform.delegate?.onPageFinished?.call(overlayUrl);
      await tester.pump();
      expect(
          tester.widget<Visibility>(find.byType(Visibility)).visible, isTrue);

      fakePlatform.delegate?.onHttpError?.call(
        const HttpResponseError(
          response: WebResourceResponse(uri: null, statusCode: 500),
        ),
      );
      await tester.pump();
      expect(
        tester.widget<Visibility>(find.byType(Visibility)).visible,
        isFalse,
      );
    },
  );
}
