import 'dart:developer' as dev;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Non-interactive transparent WebView overlay for backend festive video art.
///
/// Renders [FestiveCampaignDto.validVideoOverlayUri] over online video playback
/// and stays invisible if no campaign is active, the DOM lacks
/// `[data-festive-video]`, or loading fails.
class FestiveVideoOverlay extends ConsumerStatefulWidget {
  const FestiveVideoOverlay({super.key});

  @override
  ConsumerState<FestiveVideoOverlay> createState() =>
      _FestiveVideoOverlayState();
}

class _FestiveVideoOverlayState extends ConsumerState<FestiveVideoOverlay> {
  WebViewController? _controller;
  Uri? _loadedUri;
  bool _visible = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final campaign = ref.read(festiveCampaignProvider).valueOrNull;
      _syncController(campaign?.validVideoOverlayUri, notify: false);
    }
  }

  @override
  void dispose() {
    _controller = null;
    super.dispose();
  }

  static bool _matchesOverlayPage(Uri candidate, Uri overlayUri) =>
      candidate.scheme == overlayUri.scheme &&
      candidate.authority == overlayUri.authority &&
      candidate.path == overlayUri.path;

  static bool _isOverlayPageHttpError(
    HttpResponseError error,
    Uri overlayUri,
  ) {
    final failedUri = error.request?.uri ?? error.response?.uri;
    return failedUri == null || _matchesOverlayPage(failedUri, overlayUri);
  }

  void _syncController(Uri? uri, {bool notify = true}) {
    if (uri == null || WebViewPlatform.instance == null) {
      if (_controller != null || _loadedUri != null || _visible) {
        _loadedUri = null;
        _controller = null;
        _visible = false;
        if (notify && mounted) setState(() {});
      }
      return;
    }
    if (_loadedUri == uri && _controller != null) return;

    _loadedUri = uri;
    _visible = false;

    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => _verifyOverlayContent(uri),
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted && _loadedUri == uri) {
              dev.log(
                'Festive video overlay failed to load',
                error: error.description,
              );
              setState(() => _visible = false);
            }
          },
          onHttpError: (error) {
            if (mounted &&
                _loadedUri == uri &&
                _isOverlayPageHttpError(error, uri)) {
              dev.log(
                'Festive video overlay HTTP error: ${error.response?.statusCode}',
              );
              setState(() => _visible = false);
            }
          },
          onNavigationRequest: (request) {
            final requested = Uri.tryParse(request.url);
            if (requested != null && _matchesOverlayPage(requested, uri)) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      );
    _controller = controller;
    controller.loadRequest(uri);
    if (notify && mounted) setState(() {});
  }

  Future<void> _verifyOverlayContent(Uri expectedUri) async {
    final controller = _controller;
    if (controller == null || !mounted || _loadedUri != expectedUri) return;
    try {
      final result = await controller.runJavaScriptReturningResult(
        "Boolean(document.querySelector('[data-festive-video]'))",
      );
      if (!mounted || _loadedUri != expectedUri) return;
      final hasArt = result == true || result == 'true';
      if (_visible != hasArt) {
        setState(() => _visible = hasArt);
      }
    } catch (error, stackTrace) {
      dev.log(
        'Festive video overlay DOM verification failed',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted && _loadedUri == expectedUri && _visible) {
        setState(() => _visible = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<FestiveCampaignDto?>>(festiveCampaignProvider, (
      _,
      next,
    ) {
      _syncController(next.valueOrNull?.validVideoOverlayUri);
    });

    if (_loadedUri == null || _controller == null) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: ExcludeSemantics(
        child: Visibility(
          visible: _visible,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: WebViewWidget(controller: _controller!),
        ),
      ),
    );
  }
}
