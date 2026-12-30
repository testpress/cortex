import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Non-interactive transparent WebView overlay for backend festive video art.
///
/// Renders [FestiveCampaignDto.validVideoOverlayUri] over video playback and
/// stays invisible if no campaign is active, the DOM lacks `[data-festive-video]`,
/// or loading fails offline.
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

  @override
  void dispose() {
    _controller = null;
    super.dispose();
  }

  void _syncController(Uri? uri) {
    if (uri == null || WebViewPlatform.instance == null) {
      _loadedUri = null;
      _controller = null;
      _visible = false;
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
              setState(() => _visible = false);
            }
          },
          onHttpError: (error) {
            if (mounted && _loadedUri == uri) {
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
    } catch (_) {
      if (mounted && _loadedUri == expectedUri && _visible) {
        setState(() => _visible = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final campaign = ref.watch(festiveCampaignProvider);
    final uri = campaign?.validVideoOverlayUri;
    _syncController(uri);

    if (uri == null || _controller == null) {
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
