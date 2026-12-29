import 'dart:async' show unawaited;
import 'dart:io' show Platform;

import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';

/// A WebView-based viewer for HTML and Embedded lesson content.
class LessonWebView extends StatefulWidget {
  const LessonWebView({
    super.key,
    this.htmlContent,
    this.description,
    this.url,
    this.padding,
  }) : assert(
          htmlContent != null || url != null,
          'Either htmlContent or url must be provided',
        );

  /// The raw HTML content or embed code to render.
  final String? htmlContent;

  /// Optional description to render below the content.
  final String? description;

  /// A direct URL to load in the WebView.
  final String? url;

  /// Optional padding around the webview.
  final EdgeInsets? padding;

  /// Default origin used when rendering HTML content strings.
  static const defaultBaseUrl = 'https://www.testpress.in';

  static const _socialShareHosts = {
    'whatsapp.com',
    'wa.me',
    'facebook.com',
    'reddit.com',
    'twitter.com',
    'x.com',
    'linkedin.com',
    'pinterest.com',
    't.me',
  };

  /// Static helper to handle navigation requests with external link delegation.
  static NavigationDecision handleNavigationRequest({
    required NavigationRequest request,
    String? initialUrl,
    Future<bool> Function(Uri, {LaunchMode mode})? urlLauncher,
  }) {
    final uri = Uri.tryParse(request.url);
    if (uri == null) return NavigationDecision.prevent;

    final host = uri.host.toLowerCase();
    final isYouTube = host == 'youtube.com' ||
        host.endsWith('.youtube.com') ||
        host == 'youtube-nocookie.com' ||
        host.endsWith('.youtube-nocookie.com') ||
        host == 'youtu.be';

    final isShareHost = _socialShareHosts.any(
      (shareHost) => host == shareHost || host.endsWith('.$shareHost'),
    );

    final rawUrl = request.url.toLowerCase();
    final isSharingYouTube = isShareHost &&
        (rawUrl.contains('youtu.be') || rawUrl.contains('youtube.com'));

    // Suppress YouTube share dialogs and non-embed YouTube targets in subframes as well,
    // while still allowing the YouTube /embed/ iframe itself to load inline.
    final isYouTubeEmbed = isYouTube && uri.path.startsWith('/embed/');
    if (!request.isMainFrame) {
      if (isSharingYouTube || (isYouTube && !isYouTubeEmbed)) {
        return NavigationDecision.prevent;
      }
      return ['http', 'https'].contains(uri.scheme)
          ? NavigationDecision.navigate
          : NavigationDecision.prevent;
    }

    if (initialUrl != null) {
      final initialHost = Uri.tryParse(initialUrl)?.host;
      // Compare host only to allow same-domain server redirects and path normalization.
      if (initialHost != null &&
          initialHost.isNotEmpty &&
          uri.host == initialHost) {
        return NavigationDecision.navigate;
      }
    }

    // Suppress outbound navigation to YouTube and social player share dialogs.
    if (isYouTube || isSharingYouTube) {
      return NavigationDecision.prevent;
    }

    if (['http', 'https'].contains(uri.scheme)) {
      final launcher = urlLauncher ?? launchUrl;
      unawaited(
        launcher(uri, mode: LaunchMode.inAppBrowserView).then((launched) {
          if (!launched) {
            SentryService().captureMessage(
              'Failed to launch external URL: $uri',
            );
          }
        }).catchError((Object error, StackTrace stackTrace) {
          SentryService().captureException(error, stackTrace: stackTrace);
        }),
      );
    }
    return NavigationDecision.prevent;
  }

  /// Default light fallback colors when [buildStyledHtml] is called without
  /// explicit theme colors.
  static const Color _documentTextColor = Color(0xFF111827);
  static const Color _documentCanvasColor = Color(0xFFFFFFFF);
  static final String _documentLinkColor =
      _colorToHexString(DesignColors.light().primary);

  static final _iframeRegex = RegExp(
    r'''(<iframe\b[^>]*?\bsrc=(["']))([^"']+)(\2)''',
    caseSensitive: false,
  );

  /// Injects `rel=0` into YouTube iframe embed URLs in raw HTML.
  static String sanitizeIframeEmbeds(String rawHtml) {
    if (rawHtml.isEmpty) return rawHtml;

    return rawHtml.replaceAllMapped(_iframeRegex, (match) {
      final prefix = match.group(1)!;
      final rawSrc = match.group(3)!;
      final suffix = match.group(4)!;

      // Unescape &amp; in query strings so URI parsing correctly detects parameters
      final unescapedSrc = rawSrc.replaceAll('&amp;', '&');
      final sanitized = AppIframeView.sanitizeYouTubeEmbedUrl(unescapedSrc);
      // Re-escape & as &amp; in the HTML attribute
      final escapedSrc = sanitized.replaceAll('&', '&amp;');

      return '$prefix$escapedSrc$suffix';
    });
  }

  /// Formats raw HTML with responsive styling and typography.
  static String buildStyledHtml({
    required String? htmlContent,
    String? description,
    Color? backgroundColor,
    Color? textColor,
    Color? linkColor,
  }) {
    final textHex = _colorToHexString(textColor ?? _documentTextColor);
    final backgroundHex =
        _colorToHexString(backgroundColor ?? _documentCanvasColor);
    final primaryHex =
        linkColor != null ? _colorToHexString(linkColor) : _documentLinkColor;

    final sanitizedContent =
        htmlContent != null ? sanitizeIframeEmbeds(htmlContent) : '';
    final sanitizedDescription = description != null && description.isNotEmpty
        ? sanitizeIframeEmbeds(description)
        : null;

    return '''
      <!DOCTYPE html>
      <html>
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
          <style>
            html, body { 
              margin: 0; 
              padding: 0; 
              background-color: $backgroundHex !important; 
              color: $textHex;
              font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
              line-height: 1.6;
              font-size: 15px;
              -webkit-user-select: none;
              -webkit-touch-callout: none;
              overflow-x: hidden;
              word-wrap: break-word;
              overflow-wrap: break-word;
            }
            img, video { max-width: 100%; height: auto; }
            iframe { 
              width: 100% !important; 
              height: auto !important;
              aspect-ratio: 16 / 9 !important; 
              border: none; 
              border-radius: 8px;
            }
            table {
              max-width: 100% !important;
              display: block;
              overflow-x: auto;
              -webkit-overflow-scrolling: touch;
            }
            .content-wrapper { padding: 16px; }
            p { margin-top: 0; margin-bottom: 12px; }
            a { color: $primaryHex; text-decoration: none; }
          </style>
        </head>
        <body>
          <div class="content-wrapper">
            $sanitizedContent
            ${sanitizedDescription != null ? '<div style="margin-top: 16px;">$sanitizedDescription</div>' : ''}
          </div>
        </body>
      </html>
    ''';
  }

  static String _colorToHexString(Color color) {
    return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
  }

  @override
  State<LessonWebView> createState() => _LessonWebViewState();
}

class _LessonWebViewState extends State<LessonWebView> {
  late final WebViewController _controller;
  final _fullscreenHelper = WebViewFullscreenHelper();
  String? _lastLoadedUrl;
  String? _lastLoadedHtml;
  (String?, String?)? _lastContentSignature;
  (Color, Color, Color, bool)? _lastThemeSignature;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            _fullscreenHelper.onPageStarted();
          },
          onPageFinished: (url) {
            _applyInputFocusStabilityFix();
            _applyChatDomCompaction();
            _applyDarkModeContrastFix();
            _fullscreenHelper.injectObserver(_controller);
          },
          onWebResourceError: (error) {},
          onNavigationRequest: (request) =>
              LessonWebView.handleNavigationRequest(
            request: request,
            // Fallback to defaultBaseUrl allows HTML origin to load inline;
            // in-content testpress.in links will also navigate inline.
            initialUrl: widget.url ?? LessonWebView.defaultBaseUrl,
          ),
        ),
      );
    _fullscreenHelper.attach(
      _controller,
      getContext: () => context,
      isMounted: () => mounted,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final design = Design.of(context);
    _controller.setBackgroundColor(design.colors.surface);

    final themeSignature = (
      design.colors.surface,
      design.colors.textPrimary,
      design.colors.primary,
      design.isDark,
    );

    if (widget.url != null || _lastContentSignature == null) {
      _loadContent();
      return;
    }

    if (_lastThemeSignature != themeSignature) {
      _lastThemeSignature = themeSignature;
      _applyThemeColorsViaJs(design);
      _applyDarkModeContrastFix();
    }
  }

  @override
  void dispose() {
    _fullscreenHelper.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(LessonWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.htmlContent != widget.htmlContent ||
        oldWidget.description != widget.description ||
        oldWidget.url != widget.url) {
      _loadContent();
    }
  }

  Future<void> _loadContent({bool force = false}) async {
    final targetUrl = widget.url;
    if (targetUrl != null) {
      if (!force && _lastLoadedUrl == targetUrl) return;
      final headers = <String, String>{};
      try {
        final uri = Uri.parse(targetUrl);
        if (uri.scheme != 'https') {
          // Only attach JWT over HTTPS to prevent token leakage in plaintext.
          throw FormatException('Non-HTTPS URL, skipping auth header');
        }
        final apiBaseUrl = AppConfig.apiBaseUrl;
        if (apiBaseUrl.isEmpty) {
          throw FormatException('apiBaseUrl is empty, skipping auth header');
        }
        final apiUri = Uri.parse(apiBaseUrl);
        if (apiUri.host.isEmpty) {
          throw FormatException('apiBaseUrl has no host, skipping auth header');
        }
        if (uri.host == apiUri.host) {
          final token = await AuthLocalDataSource().getToken();
          if (token != null && token.isNotEmpty) {
            headers['Authorization'] = 'JWT $token';
          }
        }
      } catch (e, st) {
        SentryService().captureException(e, stackTrace: st);
        // Fall back to unauthenticated request if URL is non-HTTPS, apiBaseUrl is empty,
        // secure storage read fails, or URL is malformed.
      }

      if (!mounted) return;
      await _controller.loadRequest(Uri.parse(targetUrl), headers: headers);
      _lastLoadedUrl = targetUrl;
      _lastLoadedHtml = null;
      return;
    }

    final design = Design.of(context);
    final contentSignature = (widget.htmlContent, widget.description);
    final themeSignature = (
      design.colors.surface,
      design.colors.textPrimary,
      design.colors.primary,
      design.isDark,
    );
    // We use defaultBaseUrl to provide a valid HTTPS origin.
    // This fixes YouTube Error 153 where local file:// or null origins are blocked.
    final styledHtml = LessonWebView.buildStyledHtml(
      htmlContent: widget.htmlContent,
      description: widget.description,
      backgroundColor: design.colors.surface,
      textColor: design.colors.textPrimary,
      linkColor: design.colors.primary,
    );
    if (!force &&
        _lastContentSignature == contentSignature &&
        _lastLoadedHtml == styledHtml) {
      return;
    }

    await _controller.loadHtmlString(
      styledHtml,
      baseUrl: LessonWebView.defaultBaseUrl,
    );
    _lastLoadedHtml = styledHtml;
    _lastLoadedUrl = null;
    _lastContentSignature = contentSignature;
    _lastThemeSignature = themeSignature;
  }

  Future<void> _applyInputFocusStabilityFix() async {
    if (widget.url == null || !Platform.isIOS) return;

    const script = '''
      (function () {
        try {
          var viewport = document.querySelector('meta[name="viewport"]');
          if (!viewport) {
            viewport = document.createElement('meta');
            viewport.name = 'viewport';
            document.head.appendChild(viewport);
          }
          viewport.setAttribute(
            'content',
            'width=device-width, initial-scale=1, maximum-scale=1, viewport-fit=cover'
          );

          var style = document.getElementById('tp-ios-input-zoom-fix');
          if (!style) {
            style = document.createElement('style');
            style.id = 'tp-ios-input-zoom-fix';
            style.innerHTML = `
              input, textarea, select {
                font-size: 16px !important;
              }
            `;
            document.head.appendChild(style);
          }
        } catch (e) {}
      })();
    ''';

    try {
      await _controller.runJavaScript(script);
    } catch (e, st) {
      SentryService().captureException(e, stackTrace: st);
      // Non-fatal: page may block script execution.
    }
  }

  Future<void> _applyChatDomCompaction() async {
    if (widget.url == null) return;

    const script = '''
      (function () {
        try {
          var style = document.getElementById('tp-chat-dom-compaction');
          if (!style) {
            style = document.createElement('style');
            style.id = 'tp-chat-dom-compaction';
            style.innerHTML = `
              html, body {
                margin: 0 !important;
                padding: 0 !important;
              }

              /* Keep composer compact so message history gets more room */
              textarea,
              input[type="text"] {
                font-size: 16px !important;
              }

              textarea {
                min-height: 44px !important;
                max-height: 96px !important;
              }

              form {
                margin: 0 !important;
              }

              /* Trim oversized section spacing frequently used in embeds */
              .container,
              .content,
              .chat-container,
              .chat-wrapper,
              .live-chat,
              main {
                padding-top: 0 !important;
                margin-top: 0 !important;
              }
            `;
            document.head.appendChild(style);
          }
        } catch (e) {}
      })();
    ''';

    try {
      await _controller.runJavaScript(script);
    } catch (e, st) {
      SentryService().captureException(e, stackTrace: st);
      // Non-fatal if the host page blocks runtime styling.
    }
  }

  Future<void> _applyThemeColorsViaJs(DesignConfig design) async {
    if (widget.url != null || !mounted) return;
    final bgHex = LessonWebView._colorToHexString(design.colors.surface);
    final textHex = LessonWebView._colorToHexString(design.colors.textPrimary);
    final linkHex = LessonWebView._colorToHexString(design.colors.primary);
    final script = '''
      (function () {
        try {
          if (document.documentElement) {
            document.documentElement.style.setProperty('background-color', '$bgHex', 'important');
          }
          if (document.body) {
            document.body.style.setProperty('background-color', '$bgHex', 'important');
            document.body.style.setProperty('color', '$textHex');
          }
          var links = document.querySelectorAll('.content-wrapper a');
          for (var i = 0; i < links.length; i++) {
            links[i].style.color = '$linkHex';
          }
        } catch (e) {}
      })();
    ''';
    try {
      await _controller.runJavaScript(script);
    } catch (_) {}
  }

  /// Remaps near-neutral dark inline text colors in dark mode to [textPrimary]
  /// in a single O(n) top-down DOM pass while preserving intentional colored
  /// highlights and elements on light backgrounds, and restores original colors
  /// when switching back to light mode.
  Future<void> _applyDarkModeContrastFix() async {
    if (widget.url != null || !mounted) return;
    final design = Design.of(context);
    final isDark = design.isDark;
    final textHex = LessonWebView._colorToHexString(design.colors.textPrimary);
    final darkTextHex = LessonWebView._colorToHexString(
      LessonWebView._documentTextColor,
    );

    final script = '''
      (function () {
        try {
          window.__tpIsDark = $isDark;
          window.__tpTextHex = '$textHex';
          window.__tpDarkTextHex = '$darkTextHex';

          function parseRgba(str) {
            var m = str && str.match(/rgba?\\((\\d+),\\s*(\\d+),\\s*(\\d+)(?:,\\s*([\\d.]+))?\\)/);
            if (!m) return null;
            return [
              parseInt(m[1], 10),
              parseInt(m[2], 10),
              parseInt(m[3], 10),
              m[4] !== undefined ? parseFloat(m[4]) : 1
            ];
          }
          function luminance(c) {
            return (0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]) / 255;
          }

          var tagSet = {
            P: 1, SPAN: 1, DIV: 1, LI: 1, TD: 1, TH: 1, FONT: 1,
            H1: 1, H2: 1, H3: 1, H4: 1, H5: 1, H6: 1, STRONG: 1,
            EM: 1, B: 1, I: 1, U: 1, MARK: 1, BLOCKQUOTE: 1,
            CODE: 1, PRE: 1, LABEL: 1, DT: 1, DD: 1
          };

          function walk(el, inLightBg) {
            if (!el || el.nodeType !== 1) return;
            var style = getComputedStyle(el);
            var bg = parseRgba(style.backgroundColor);
            var currentLightBg = (bg && bg[3] > 0.2) ? (luminance(bg) > 0.5) : inLightBg;

            if (tagSet[el.tagName]) {
              if (!window.__tpIsDark) {
                if (el.dataset.tpOrigColor !== undefined) {
                  if (el.dataset.tpOrigColor === '') {
                    el.style.removeProperty('color');
                  } else {
                    el.style.setProperty('color', el.dataset.tpOrigColor);
                  }
                  delete el.dataset.tpOrigColor;
                }
              } else {
                var fg = parseRgba(style.color);
                if (fg) {
                  var spread = Math.max(fg[0], fg[1], fg[2]) - Math.min(fg[0], fg[1], fg[2]);
                  if (spread < 40) {
                    if (currentLightBg && luminance(fg) > 0.5) {
                      if (el.dataset.tpOrigColor === undefined) {
                        el.dataset.tpOrigColor = el.style.color || '';
                      }
                      el.style.setProperty('color', window.__tpDarkTextHex, 'important');
                    } else if (!currentLightBg && luminance(fg) < 0.35) {
                      if (el.dataset.tpOrigColor === undefined) {
                        el.dataset.tpOrigColor = el.style.color || '';
                      }
                      el.style.setProperty('color', window.__tpTextHex, 'important');
                    }
                  }
                }
              }
            }

            var children = el.children;
            for (var i = 0; i < children.length; i++) {
              walk(children[i], currentLightBg);
            }
          }

          var root = document.querySelector('.content-wrapper');
          if (!root) return;
          walk(root, false);

          function hasLightAncestorBg(node) {
            var cur = node && node.nodeType === 1 ? node : (node ? node.parentElement : null);
            while (cur && cur !== document.body) {
              var bg = parseRgba(getComputedStyle(cur).backgroundColor);
              if (bg && bg[3] > 0.2) {
                return luminance(bg) > 0.5;
              }
              cur = cur.parentElement;
            }
            return false;
          }

          if (!window.__tpContrastObserver && typeof MutationObserver !== 'undefined') {
            window.__tpContrastObserver = new MutationObserver(function (mutations) {
              if (!window.__tpIsDark) return;
              for (var i = 0; i < mutations.length; i++) {
                var added = mutations[i].addedNodes;
                if (!added || !added.length) continue;
                var parentLightBg = hasLightAncestorBg(mutations[i].target);
                for (var j = 0; j < added.length; j++) {
                  if (added[j].nodeType === 1) {
                    walk(added[j], parentLightBg);
                  }
                }
              }
            });
            window.__tpContrastObserver.observe(root, { childList: true, subtree: true });
          }
        } catch (e) {}
      })();
    ''';

    try {
      await _controller.runJavaScript(script);
    } catch (_) {
      // Non-fatal if script execution is blocked.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.padding ?? EdgeInsets.zero,
      child: WebViewWidget(controller: _controller),
    );
  }
}
