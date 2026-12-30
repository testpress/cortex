import 'dart:developer' as dev;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Non-interactive transparent WebView overlay for backend festive video art.
///
/// Renders [FestiveCampaignDto.validVideoOverlayUri] over video playback and
/// stays invisible if no campaign is active, the host is outside the app's
/// configured allowlist, the DOM lacks `[data-festive-video]`, or loading fails.
class FestiveVideoOverlay extends ConsumerStatefulWidget {
  const FestiveVideoOverlay({super.key, this.apiBaseUrl});

  /// Optional base URL override for validating the overlay host in tests.
  final String? apiBaseUrl;

  @override
  ConsumerState<FestiveVideoOverlay> createState() =>
      _FestiveVideoOverlayState();
}

class _FestiveVideoOverlayState extends ConsumerState<FestiveVideoOverlay> {
  WebViewController? _controller;
  Uri? _loadedUri;
  bool _visible = false;
  bool _initialized = false;

  Uri? _resolveOverlayUri(FestiveCampaignDto? campaign) {
    if (campaign == null) return null;
    final override = widget.apiBaseUrl;
    final uri = override != null
        ? campaign.validVideoOverlayUriFor(apiBaseUrl: override)
        : campaign.validVideoOverlayUri;
    if (uri == null && campaign.videoPlayerOverlayUrl != null) {
      dev.log(
        'Festive video overlay URL rejected by host allowlist: '
        '${campaign.videoPlayerOverlayUrl}',
      );
    }
    return uri;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _syncController(
        _resolveOverlayUri(ref.read(festiveCampaignProvider)),
        notify: false,
      );
    }
  }

  @override
  void dispose() {
    _controller = null;
    super.dispose();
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
            if (mounted && _loadedUri == uri) {
              dev.log(
                'Festive video overlay HTTP error: ${error.response?.statusCode}',
              );
              setState(() => _visible = false);
            }
          },
          onNavigationRequest: (request) {
            final requested = Uri.tryParse(request.url);
            if (requested != null &&
                requested.scheme == uri.scheme &&
                requested.authority == uri.authority &&
                requested.path == uri.path) {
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
    ref.listen<FestiveCampaignDto?>(festiveCampaignProvider, (_, next) {
      _syncController(_resolveOverlayUri(next));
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
