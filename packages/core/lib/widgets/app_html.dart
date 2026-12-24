import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../design/design_provider.dart';
import '../design/design_config.dart';
import 'app_loading_indicator.dart';

/// Controller for [AppHtml] that allows callers to inject JavaScript into
/// the underlying WebView without triggering a full page reload.
///
/// Obtain an instance, pass it to [AppHtml.controller], then call
/// [runJavaScript] at any time after the widget is built.
class AppHtmlController {
  Future<void> Function(String js)? _runner;

  /// Evaluates [js] inside the WebView. Safe to call before the WebView is
  /// ready — the call is silently dropped if the WebView is not yet attached.
  Future<void> runJavaScript(String js) async {
    await _runner?.call(js);
  }
}

/// A premium HTML renderer for the Cortex SDK.
///
/// Uses a WebView to ensure perfect rendering of complex HTML,
/// including MathJax, Tables, and Custom Styles used in Testpress.
class AppHtml extends StatefulWidget {
  const AppHtml({
    super.key,
    required this.data,
    this.backgroundColor,
    this.textColor,
    this.fontSize = 16,
    this.padding = EdgeInsets.zero,
    this.placeholder,
    this.onHeightChanged,
    this.onMessage,
    this.controller,
    this.onPageFinished,
  });

  /// The HTML content to render.
  final String data;

  /// Optional background color. Defaults to transparent.
  final Color? backgroundColor;

  /// Optional text color. Defaults to design.colors.textPrimary.
  final Color? textColor;

  /// Base font size in pixels.
  final double fontSize;

  /// Padding around the content.
  final EdgeInsets padding;

  /// Optional placeholder to render while measuring height.
  /// This helps prevent layout jumps by providing an accurate initial height.
  final Widget? placeholder;

  /// Optional callback when the height of the content changes.
  final void Function(double)? onHeightChanged;

  /// Optional callback for receiving messages from JavaScript.
  final void Function(String)? onMessage;

  /// Optional controller for injecting JavaScript into the WebView.
  final AppHtmlController? controller;

  /// Optional callback when the page finishes loading.
  final void Function()? onPageFinished;

  @override
  State<AppHtml> createState() => _AppHtmlState();

  /// Builds the complete HTML document string loaded into the WebView.
  @visibleForTesting
  static String buildHtmlDocument({
    required String content,
    required String bgCss,
    required String txCss,
    required double fontSize,
    required bool isDark,
    String mediaBgCss = 'transparent',
  }) {
    return '''
      <!DOCTYPE html>
      <html>
        <head>
          <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
          <style>
            body {
              margin: 0;
              padding: 0;
              background-color: $bgCss;
              color: $txCss;
              font-family: -apple-system, system-ui, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
              font-size: ${fontSize}px;
              line-height: 1.5;
              overflow: hidden;
            }
            p, span, div, font, h1, h2, h3, h4, h5, h6 {
              color: $txCss !important;
            }
            /* Reset MS Word default margins and paddings to prevent white spaces around */
            p.MsoNormal, p.MsoListParagraph, p.MsoListParagraphCxSpFirst, p.MsoListParagraphCxSpMiddle, p.MsoListParagraphCxSpLast {
              margin: 0 0 8px 0 !important;
              padding: 0 !important;
            }
            #content {
              padding: 0;
              display: block;
              width: 100%;
              max-width: 100%;
              box-sizing: border-box;
            }
            #content > *:first-child {
              margin-top: 0 !important;
            }
            #content > *:last-child {
              margin-bottom: 0 !important;
            }
            img, table {
              max-width: 100% !important;
              height: auto !important;
            }
            mjx-container {
              max-width: 100% !important;
              overflow-x: auto;
              overflow-y: hidden;
              box-sizing: border-box;
              vertical-align: middle;
            }
            mjx-container[jax="CHTML"][display="true"] {
              display: block !important;
              margin: 8px 0;
            }
            video {
              display: block;
              width: 100% !important;
              max-width: 100% !important;
              height: auto !important;
              margin: 8px auto;
              object-fit: contain;
              background-color: $mediaBgCss;
              box-sizing: border-box;
            }
            iframe {
              display: block;
              width: 100% !important;
              max-width: 100% !important;
              /* Aspect-ratio governs height via height: auto so embeds stay 16:9 instead of 300x150. */
              aspect-ratio: 16 / 9;
              height: auto !important;
              border: 0;
              margin: 8px auto;
              box-sizing: border-box;
            }
            video:last-child, iframe:last-child {
              margin-bottom: 0;
            }
            table {
              border-collapse: collapse;
              width: 100%;
              margin: 8px 0;
            }
            td, th {
              border: 1px solid $txCss;
              padding: 6px;
            }
          </style>
          <script src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js" async></script>
        </head>
        <body>
          <div id="content">
            ${content.trim()}
          </div>
          <script>
            function removeEmptyNodes(container) {
              if (!container) return;
              const elements = container.querySelectorAll('p, div, span');
              elements.forEach(el => {
                // Do not remove custom option selection indicators, their descendants, or their parent wrappers
                if (el.closest('.indicator') || el.classList.contains('indicator') || el.querySelector('.indicator')) {
                  return;
                }
                const text = el.textContent.replace(/\\u00a0/g, ' ').trim();
                if (text === '' && !el.querySelector('img, iframe, video, audio, embed, math, svg, table, input, textarea')) {
                  el.remove();
                }
              });
            }

            function cleanTrailingEmptyNodes(container) {
              if (!container) return;
              let last = container.lastElementChild;
              while (last && last.textContent.trim() === '' && !last.querySelector('img, iframe, video, audio, embed, math, svg, input, textarea')) {
                last.remove();
                last = container.lastElementChild;
              }
            }

            function setupImageClickHandlers() {
              document.querySelectorAll('img').forEach(img => {
                if (img.dataset.clickedSetup) return;
                img.dataset.clickedSetup = "true";
                img.style.cursor = 'pointer';
                img.onclick = function(e) {
                  e.preventDefault();
                  e.stopPropagation();
                  if (window.ImageClickChannel) {
                    window.ImageClickChannel.postMessage(img.src);
                  }
                };
              });
            }

            function invertEquationImages() {
              var exactMathClasses = ['wirisformula', 'wirismark', 'math', 'formula', 'equation', 'latex', 'math-tex'];
              var mathEngines = ['codecogs.com', 'wiris.net', 'wiris.com', 'mimetex', 'latex.php', '/wirisformula/'];
              var inlineAligns = ['middle', 'absmiddle', 'baseline'];

              document.querySelectorAll('img').forEach(function(img) {
                var src = (img.getAttribute('src') || img.src || '').toLowerCase();
                if (!src || src.includes('emoji') || src.includes('/icon') || src.includes('avatar')) return;

                var role = (img.getAttribute('role') || '').toLowerCase();
                var hasMathAttrs = role === 'math' || img.hasAttribute('data-mathml') || img.hasAttribute('data-latex');

                var classList = (img.className || '').toLowerCase().split(/\\s+/);
                var hasMathClass = classList.some(function(c) {
                  return exactMathClasses.indexOf(c) !== -1 || c.indexOf('wiris') === 0;
                });

                var hasEngineUrl = mathEngines.some(function(engine) {
                  return src.indexOf(engine) !== -1;
                }) || src.indexOf('?formula=') !== -1 || src.indexOf('&formula=') !== -1 ||
                     src.indexOf('?latex=') !== -1 || src.indexOf('&latex=') !== -1;

                if (hasMathAttrs || hasMathClass || hasEngineUrl) {
                  img.style.filter = 'invert(1)';
                  return;
                }

                if (!src.includes('/questions/')) return;

                var heightAttr = img.getAttribute('height');
                var h = heightAttr ? parseFloat(heightAttr) : 0;
                if (!h && img.style.height) {
                  var m = img.style.height.match(/([\\d.]+)px/);
                  if (m) h = parseFloat(m[1]);
                }
                if (!h || h > 50) return;

                var align = (img.getAttribute('align') || '').toLowerCase();
                var isLegacy = src.endsWith('.png') || src.endsWith('.gif') || inlineAligns.indexOf(align) !== -1;
                if (isLegacy) {
                  img.style.filter = 'invert(1)';
                }
              });
            }

            function setupMediaSizing() {
              document.querySelectorAll('video').forEach(video => {
                if (video.dataset.mediaSized) return;
                video.dataset.mediaSized = 'true';
                const preload = (video.getAttribute('preload') || '').toLowerCase();
                if (!preload || preload === 'none') {
                  video.preload = 'metadata';
                }
                video.playsInline = true;
                video.setAttribute('playsinline', '');
                video.addEventListener('loadedmetadata', sendHeight);
                video.addEventListener('resize', sendHeight);
              });

              document.querySelectorAll('iframe').forEach(iframe => {
                if (iframe.dataset.mediaSized) return;
                iframe.dataset.mediaSized = 'true';
                const w = parseFloat(iframe.getAttribute('width') || '');
                const h = parseFloat(iframe.getAttribute('height') || '');
                if (w > 0 && h > 0) {
                  iframe.style.aspectRatio = w + ' / ' + h;
                }
                iframe.addEventListener('load', sendHeight);
              });
            }

            function findEquationContainerWidth(el) {
              let parent = el.parentElement;
              while (parent && parent !== document.body && parent.tagName.toLowerCase().startsWith('mjx-')) {
                parent = parent.parentElement;
              }
              while (parent && parent !== document.body) {
                const display = window.getComputedStyle(parent).display;
                if (display !== 'inline' && parent.clientWidth > 0) {
                  return parent.clientWidth;
                }
                parent = parent.parentElement;
              }
              const contentEl = document.getElementById('content');
              return (contentEl && contentEl.clientWidth) || window.innerWidth || 0;
            }

            function hashString(str) {
              let hash = 2166136261;
              for (let i = 0; i < str.length; i++) {
                hash ^= str.charCodeAt(i);
                hash = Math.imul(hash, 16777619);
              }
              return (hash >>> 0).toString(36);
            }

            function fitEquationsToWidth(force) {
              const baseFontSize =
                window.getComputedStyle(document.body).fontSize || '';
              document.querySelectorAll('mjx-container').forEach(mjx => {
                const availableWidth = findEquationContainerWidth(mjx);
                if (availableWidth <= 0) return;

                const fitKey =
                  Math.round(availableWidth) +
                  ':' +
                  baseFontSize +
                  ':' +
                  hashString(mjx.innerHTML);
                if (!force && mjx.dataset.fittedKey === fitKey) return;
                mjx.dataset.fittedKey = fitKey;

                mjx.style.fontSize = '';
                const mathEl = mjx.querySelector('mjx-math') || mjx;
                const naturalWidth = Math.max(
                  mathEl.getBoundingClientRect().width,
                  mjx.scrollWidth
                );
                if (naturalWidth > availableWidth) {
                  let scale = Math.max(0.5, (availableWidth - 6) / naturalWidth);
                  mjx.style.fontSize = (scale * 100).toFixed(1) + '%';
                  const renderedWidth = Math.max(
                    mathEl.getBoundingClientRect().width,
                    mjx.scrollWidth
                  );
                  if (renderedWidth > availableWidth && scale > 0.5) {
                    scale = Math.max(
                      0.5,
                      scale * ((availableWidth - 6) / renderedWidth)
                    );
                    mjx.style.fontSize = (scale * 100).toFixed(1) + '%';
                  }
                }
              });
            }

            function cleanAll() {
              removeEmptyNodes(document.getElementById('content'));
              cleanTrailingEmptyNodes(document.getElementById('content'));
              document.querySelectorAll('.option-text').forEach(el => {
                removeEmptyNodes(el);
                cleanTrailingEmptyNodes(el);
              });
              setupImageClickHandlers();
              setupMediaSizing();
              fitEquationsToWidth();
              ${isDark ? 'invertEquationImages();' : ''}
            }

            function signalReady() {
              if (window._isSignaled) return;
              window._isSignaled = true;
              cleanAll();
              if (window.HeightChannel) {
                window.HeightChannel.postMessage(JSON.stringify({
                  ready: true,
                  height: document.getElementById('content').offsetHeight
                }));
              }
            }

            // Safety fallback: if MathJax takes too long or fails to load, signal ready anyway
            setTimeout(signalReady, 1000);

            window.MathJax = {
              startup: {
                pageReady: () => {
                  return MathJax.startup.defaultPageReady().then(() => {
                    fitEquationsToWidth(true);
                    if (window._isSignaled) {
                      sendHeight();
                    } else {
                      signalReady();
                    }
                  });
                }
              }
            };

            function sendHeight() {
              setupImageClickHandlers();
              setupMediaSizing();
              fitEquationsToWidth();
              const height = document.getElementById('content').offsetHeight;
              if (window.HeightChannel) {
                window.HeightChannel.postMessage(JSON.stringify({
                  ready: false,
                  height: height
                }));
              }
            }

            // Observe content changes (like image loads) to update height
            const resizeObserver = new ResizeObserver(entries => {
              sendHeight();
            });
            resizeObserver.observe(document.getElementById('content'));

            // Initial height check
            window.onload = sendHeight;
          </script>
        </body>
      </html>
    ''';
  }
}

class _AppHtmlState extends State<AppHtml> {
  late final WebViewController _controller;
  double _height = 0.0;
  bool _isReady = false;
  bool _hasMessageChannel = false;
  String? _lastLoadedHtml;
  NavigatorState? _fullscreenNavigator;
  PageRouteBuilder<void>? _fullscreenRoute;
  VoidCallback? _hideFullscreenCallback;

  @override
  void initState() {
    super.initState();
    _setupController();
    widget.controller?._runner = (js) => _controller.runJavaScript(js);
  }

  @override
  void didUpdateWidget(AppHtml oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._runner = null;
      widget.controller?._runner = (js) => _controller.runJavaScript(js);
    }
    final didToggleMessageChannel =
        (oldWidget.onMessage == null) != (widget.onMessage == null);
    if (didToggleMessageChannel) {
      _syncMessageChannel();
    }
    if (oldWidget.data != widget.data ||
        oldWidget.fontSize != widget.fontSize ||
        oldWidget.textColor != widget.textColor ||
        oldWidget.backgroundColor != widget.backgroundColor ||
        didToggleMessageChannel) {
      _loadHtml(force: didToggleMessageChannel);
    }
  }

  @override
  void dispose() {
    final route = _fullscreenRoute;
    final navigator = _fullscreenNavigator;
    if (_hideFullscreenCallback != null || route != null) {
      final hide = _hideFullscreenCallback;
      _hideFullscreenCallback = null;
      _fullscreenRoute = null;
      _fullscreenNavigator = null;
      hide?.call();
      if (route != null && navigator != null && route.isActive) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (route.isActive) {
            navigator.removeRoute(route);
          }
        });
      }
    }
    widget.controller?._runner = null;
    super.dispose();
  }

  void _setupController() {
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
      );
    } else if (WebViewPlatform.instance is AndroidWebViewPlatform) {
      params = AndroidWebViewControllerCreationParams();
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    _controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..addJavaScriptChannel(
        'HeightChannel',
        onMessageReceived: (JavaScriptMessage message) {
          try {
            final Map<String, dynamic> data =
                jsonDecode(message.message) as Map<String, dynamic>;
            final double? height = double.tryParse(
              data['height']?.toString() ?? '',
            );
            final bool ready = data['ready'] == true || _isReady;

            if (height != null && mounted) {
              setState(() {
                _height = height;
                _isReady = ready;
              });
              widget.onHeightChanged?.call(height);
            }
          } catch (_) {
            // Safe fallback for legacy or plain-string messages
            final double? height = double.tryParse(message.message);
            if (height != null && mounted) {
              setState(() {
                _height = height;
              });
              widget.onHeightChanged?.call(height);
            }
          }
        },
      )
      ..addJavaScriptChannel(
        'ImageClickChannel',
        onMessageReceived: (JavaScriptMessage message) {
          if (mounted) {
            _showZoomableImage(context, message.message);
          }
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            _controller.runJavaScript('sendHeight();');
            widget.onPageFinished?.call();
          },
        ),
      );

    _syncMessageChannel();

    final platformController = _controller.platform;
    if (platformController is AndroidWebViewController) {
      platformController.setCustomWidgetCallbacks(
        onShowCustomWidget: _handleShowFullscreenWidget,
        onHideCustomWidget: _handleHideFullscreenWidget,
      );
    }
  }

  void _syncMessageChannel() {
    final shouldRegister = widget.onMessage != null;
    if (shouldRegister && !_hasMessageChannel) {
      _hasMessageChannel = true;
      // Register only while a Dart listener is active so window.MessageChannel
      // stays intact for embedded players such as YouTube.
      _controller.addJavaScriptChannel(
        'MessageChannel',
        onMessageReceived: (JavaScriptMessage message) {
          if (mounted) {
            widget.onMessage?.call(message.message);
          }
        },
      );
    } else if (!shouldRegister && _hasMessageChannel) {
      _hasMessageChannel = false;
      _controller.removeJavaScriptChannel('MessageChannel');
    }
  }

  void _handleShowFullscreenWidget(
    Widget customWidget,
    OnHideCustomWidgetCallback callback,
  ) {
    if (!mounted) {
      callback();
      return;
    }
    if (_fullscreenRoute != null) {
      return;
    }

    final design = Design.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    _hideFullscreenCallback = callback;
    _fullscreenNavigator = navigator;
    final route = PageRouteBuilder<void>(
      opaque: true,
      pageBuilder: (routeContext, animation, secondaryAnimation) {
        return PopScope(
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) {
              _clearFullscreenFromRoute();
            }
          },
          child: ColoredBox(
            color: design.colors.overlay.withValues(alpha: 1.0),
            child: SafeArea(child: Center(child: customWidget)),
          ),
        );
      },
    );
    _fullscreenRoute = route;
    navigator.push(route).whenComplete(_clearFullscreenFromRoute);
  }

  void _clearFullscreenFromRoute() {
    if (_fullscreenRoute == null && _hideFullscreenCallback == null) {
      return;
    }
    _fullscreenRoute = null;
    _fullscreenNavigator = null;
    final hide = _hideFullscreenCallback;
    _hideFullscreenCallback = null;
    hide?.call();
  }

  void _handleHideFullscreenWidget() {
    final route = _fullscreenRoute;
    final navigator = _fullscreenNavigator;
    _fullscreenRoute = null;
    _fullscreenNavigator = null;
    _hideFullscreenCallback = null;
    if (route == null || !mounted || !route.isActive) {
      return;
    }
    final activeNavigator =
        navigator ?? Navigator.of(context, rootNavigator: true);
    if (route.isCurrent) {
      activeNavigator.pop();
    } else {
      activeNavigator.removeRoute(route);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadHtml();
  }

  void _loadHtml({bool force = false}) {
    final design = Design.of(context);
    final bgColor = widget.backgroundColor;
    final txtColor = widget.textColor ?? design.colors.textPrimary;

    final bgCss = bgColor == null || bgColor.a == 0
        ? 'transparent'
        : _colorToRgba(bgColor);
    final txCss = _colorToRgba(txtColor);
    final mediaBgCss = _colorToRgba(
      design.colors.overlay.withValues(alpha: 1.0),
    );

    var rawHtml = widget.data;

    if (!mounted) return;

    final html = AppHtml.buildHtmlDocument(
      content: rawHtml,
      bgCss: bgCss,
      txCss: txCss,
      fontSize: widget.fontSize,
      isDark: design.isDark,
      mediaBgCss: mediaBgCss,
    );

    if (!force && _lastLoadedHtml == html) return;
    _lastLoadedHtml = html;
    _controller.loadHtmlString(html, baseUrl: 'https://testpress.in/');
  }

  String _colorToRgba(Color color) {
    return 'rgba(${color.r * 255}, ${color.g * 255}, ${color.b * 255}, ${color.a})';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: Stack(
        children: [
          // 1. Placeholder dictates height while loading
          if (!_isReady && widget.placeholder != null) widget.placeholder!,

          // 2. The actual WebView
          if (_isReady)
            AnimatedOpacity(
              opacity: 1.0,
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeIn,
              child: SizedBox(
                height: _height,
                child: WebViewWidget(controller: _controller),
              ),
            )
          else
            // Render invisibly to allow JS measurement
            Opacity(
              opacity: 0.0,
              child: SizedBox(
                height: 1,
                child: WebViewWidget(controller: _controller),
              ),
            ),
        ],
      ),
    );
  }

  bool _isValidImageUrl(String imageUrl) {
    if (imageUrl.startsWith('data:image/')) return true;
    return Uri.tryParse(imageUrl) != null;
  }

  void _showZoomableImage(BuildContext context, String imageUrl) {
    if (!_isValidImageUrl(imageUrl)) {
      return;
    }
    final design = Design.of(context);

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: design.colors.overlay.withValues(alpha: 0.8),
        pageBuilder: (context, animation, secondaryAnimation) {
          return FadeTransition(
            opacity: animation,
            child: _ZoomableImageViewer(imageUrl: imageUrl, design: design),
          );
        },
      ),
    );
  }
}

class _ZoomableImageViewer extends StatelessWidget {
  const _ZoomableImageViewer({required this.imageUrl, required this.design});

  final String imageUrl;
  final DesignConfig design;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        color: design.colors.transparent, // Transparent to catch tap
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 5.0,
                    child: Builder(
                      builder: (context) {
                        if (imageUrl.startsWith('data:image')) {
                          try {
                            final uriData = UriData.parse(imageUrl);
                            return Image.memory(
                              uriData.contentAsBytes(),
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildErrorText(design);
                              },
                            );
                          } catch (e) {
                            return _buildErrorText(design);
                          }
                        }
                        return Image.network(
                          imageUrl,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Center(
                              child: AppLoadingIndicator(
                                color: design.colors.primary.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return _buildErrorText(design);
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 24,
              right: 24,
              child: SafeArea(
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: design.colors.onPrimary.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      LucideIcons.x,
                      color: design.colors.onPrimary,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorText(DesignConfig design) {
    return Center(
      child: Text(
        'Failed to load image',
        style: TextStyle(
          color: design.colors.textInverse,
          fontSize: 14,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}
