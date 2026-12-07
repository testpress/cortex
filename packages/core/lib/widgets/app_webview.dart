import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:webview_flutter/webview_flutter.dart';
export 'package:webview_flutter/webview_flutter.dart'
    show NavigationDecision, NavigationRequest, WebViewController;
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:file_picker/file_picker.dart';
import '../design/design_provider.dart';
import '../design/design_config.dart';
import '../data/auth/auth_provider.dart';
import '../data/services/sentry_service.dart';
import '../widgets/app_error_view.dart';
import '../widgets/app_header.dart';
import '../widgets/app_back_button.dart';
import '../accessibility/app_semantics.dart';
import '../localization/l10n_helper.dart';

/// A platform-neutral web page viewer.
///
/// Displays a web page with loading progress and error handling.
class AppWebView extends ConsumerStatefulWidget {
  const AppWebView({
    super.key,
    required this.url,
    this.title,
    this.requestedWithHeader,
    this.permissions,
    this.mediaMode = false,
    this.showHeader = false,
    this.useSafeArea = true,
    this.initialHtml,
    this.htmlBaseUrl,
    this.javaScriptChannels = const {},
    this.onNavigationRequest,
    this.onPageFinished,
    this.onWebViewCreated,
  });

  /// Identifies requests that should use the Testpress portal's in-app layout.
  static const testpressAppRequestedWith = 'TestpressApp';

  final String url;
  final String? title;

  /// Optional `X-Requested-With` value for the page's initial request.
  ///
  /// Replaces any value already set for this header. This widget does not
  /// reapply it to redirects or subresource requests.
  final String? requestedWithHeader;

  final List<Permission>? permissions;
  final bool mediaMode;
  final bool showHeader;
  final bool useSafeArea;
  final String? initialHtml;
  final String? htmlBaseUrl;

  /// Channels registered before the first page loads.
  ///
  /// Channel names are fixed for the lifetime of this WebView. Callbacks for
  /// registered names can change on rebuild. Use a new widget key to change
  /// the set of registered names.
  final Map<String, ValueChanged<String>> javaScriptChannels;
  final FutureOr<NavigationDecision> Function(NavigationRequest request)?
  onNavigationRequest;
  final void Function(String url)? onPageFinished;
  final void Function(WebViewController controller)? onWebViewCreated;

  /// Helper to construct headers with auth token for secure requests.
  @visibleForTesting
  static Map<String, String> buildHeaders({
    required Uri requestUri,
    required String requestUrl,
    required String initialUrl,
    required String? token,
  }) {
    final headers = <String, String>{};
    if (requestUri.scheme != 'https') return headers;

    final initialUri = Uri.tryParse(initialUrl);
    if (initialUri == null || requestUri.host != initialUri.host) {
      return headers;
    }

    if (requestUrl != initialUrl) return headers;

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'JWT $token';
    }
    return headers;
  }

  @override
  ConsumerState<AppWebView> createState() => _AppWebViewState();
}

class _AppWebViewState extends ConsumerState<AppWebView> {
  late final WebViewController _controller;
  late final Future<void> _channelsReady = Future.wait(
    widget.javaScriptChannels.keys.map(
      (name) => _controller.addJavaScriptChannel(
        name,
        onMessageReceived: (message) {
          if (mounted) widget.javaScriptChannels[name]?.call(message.message);
        },
      ),
    ),
  );
  final ValueNotifier<int> _progress = ValueNotifier<int>(0);
  final ValueNotifier<bool> _hasError = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _setupController();
    _initWebView();
  }

  Future<void> _initWebView() async {
    final permissions = widget.permissions;
    if (permissions != null && permissions.isNotEmpty) {
      await permissions.request();
    }

    try {
      final defaultUa = await _controller.getUserAgent() ?? '';
      final appIdentifier = Platform.isAndroid
          ? 'TestpressAndroidApp/WebView flutter-app'
          : 'TestpressiOSApp/WebView flutter-app';
      if (!defaultUa.contains('TestpressAndroidApp') &&
          !defaultUa.contains('TestpressiOSApp')) {
        final newUa = defaultUa.isEmpty
            ? appIdentifier
            : '$defaultUa $appIdentifier';
        await _controller.setUserAgent(newUa);
      }
    } catch (e, stackTrace) {
      ref
          .read(sentryServiceProvider)
          .captureException(
            e,
            stackTrace: stackTrace,
            tags: const {'feature': 'webview_user_agent'},
          );
    }
    if (mounted) {
      _loadUrl(widget.url);
    }
  }

  @override
  void didUpdateWidget(covariant AppWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url ||
        oldWidget.requestedWithHeader != widget.requestedWithHeader ||
        oldWidget.initialHtml != widget.initialHtml ||
        oldWidget.htmlBaseUrl != widget.htmlBaseUrl) {
      _progress.value = 0;
      _hasError.value = false;
      _initWebView();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _hasError.dispose();
    super.dispose();
  }

  void _setupController() {
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else if (WebViewPlatform.instance is AndroidWebViewPlatform) {
      params = AndroidWebViewControllerCreationParams();
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    _controller =
        WebViewController.fromPlatformCreationParams(
            params,
            onPermissionRequest:
                (WebViewPlatform.instance is WebKitWebViewPlatform ||
                    WebViewPlatform.instance is AndroidWebViewPlatform)
                ? (request) {
                    if (widget.mediaMode) {
                      request.grant();
                    } else {
                      request.deny();
                    }
                  }
                : null,
          )
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setNavigationDelegate(
            NavigationDelegate(
              onProgress: (progress) {
                _progress.value = progress;
              },
              onPageStarted: (_) {
                _hasError.value = false;
                _progress.value = 0;
              },
              onPageFinished: (url) async {
                if (widget.mediaMode) {
                  try {
                    await _controller.runJavaScript('''
              document.documentElement.style.margin = '0';
              document.documentElement.style.padding = '0';
              document.body.style.margin = '0';
              document.body.style.padding = '0';
              var style = document.createElement('style');
              style.innerHTML = 'body, html { margin: 0 !important; padding-top: 0 !important; } .container, .content, main, #content { padding-top: 0 !important; margin-top: 0 !important; }';
              document.head.appendChild(style);
            ''');
                  } catch (_) {}
                }
                try {
                  await _controller.runJavaScript('''
              document.addEventListener('click', function(e) {
                var target = e.target.closest('a');
                if (target && target.href) {
                  if (target.getAttribute('target') === '_blank') {
                    target.removeAttribute('target');
                  }
                }
              }, true);
            ''');
                } catch (_) {}
                widget.onPageFinished?.call(url);
              },
              onWebResourceError: (error) {
                final failedUrl = error.url;
                if (error.errorCode != -999 &&
                    (error.isForMainFrame == true ||
                        _isEmbeddedPage(
                          failedUrl == null ? null : Uri.tryParse(failedUrl),
                        ))) {
                  _hasError.value = true;
                }
              },
              onHttpError: (error) {
                if (_isEmbeddedPage(
                  error.request?.uri ?? error.response?.uri,
                )) {
                  _hasError.value = true;
                }
              },
              onNavigationRequest: (request) {
                final uri = Uri.tryParse(request.url);
                if (uri != null && !['http', 'https'].contains(uri.scheme)) {
                  return NavigationDecision.prevent;
                }
                if (widget.onNavigationRequest != null) {
                  return widget.onNavigationRequest!(request);
                }
                return NavigationDecision.navigate;
              },
            ),
          );

    final platform = _controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setOnShowFileSelector((params) async {
        try {
          final result = await FilePicker.pickFiles(
            allowMultiple: params.mode == FileSelectorMode.openMultiple,
          );
          if (result != null && result.paths.isNotEmpty) {
            return result.paths
                .whereType<String>()
                .map(
                  (path) =>
                      path.startsWith('content://') ||
                          path.startsWith('file://')
                      ? path
                      : Uri.file(path).toString(),
                )
                .toList();
          }
        } catch (e, st) {
          ref.read(sentryServiceProvider).captureException(e, stackTrace: st);
        }
        return <String>[];
      });
    }
    widget.onWebViewCreated?.call(_controller);
  }

  bool _isEmbeddedPage(Uri? uri) {
    return widget.initialHtml != null &&
        uri != null &&
        uri.removeFragment() == Uri.tryParse(widget.url)?.removeFragment();
  }

  Future<Map<String, String>> _buildHeaders(Uri uri, String url) async {
    final authDataSource = ref.read(authLocalDataSourceProvider);
    final token = await authDataSource.getToken();

    if (!mounted || url != widget.url) return <String, String>{};

    final headers = AppWebView.buildHeaders(
      requestUri: uri,
      requestUrl: url,
      initialUrl: widget.url,
      token: token,
    );
    if (headers.containsKey('Authorization')) {
      headers['X-Device-Type'] = 'mobile_app';
    }
    final requestedWith = widget.requestedWithHeader;
    if (requestedWith != null) {
      headers['X-Requested-With'] = requestedWith;
    }
    return headers;
  }

  Future<void> _loadUrl(String url) async {
    final uri = Uri.tryParse(url);

    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      _hasError.value = true;
      return;
    }

    final html = widget.initialHtml;
    final baseUrl = widget.htmlBaseUrl;
    try {
      await _channelsReady;
      if (!mounted ||
          url != widget.url ||
          html != widget.initialHtml ||
          baseUrl != widget.htmlBaseUrl) {
        return;
      }
      if (html != null) {
        await _controller.loadHtmlString(html, baseUrl: baseUrl);
      } else {
        final headers = await _buildHeaders(uri, url);
        if (!mounted || url != widget.url || widget.initialHtml != null) return;
        await _controller.loadRequest(uri, headers: headers);
      }
    } catch (error, stackTrace) {
      if (!mounted ||
          url != widget.url ||
          html != widget.initialHtml ||
          baseUrl != widget.htmlBaseUrl) {
        return;
      }
      _hasError.value = true;
      // Platform errors may contain an authenticated URL or inline HTML.
      unawaited(
        ref
            .read(sentryServiceProvider)
            .captureException(
              StateError('WebView page load failed'),
              stackTrace: stackTrace,
              tags: {
                'feature': 'webview_load',
                'error_type': error.runtimeType.toString(),
              },
            ),
      );
    }
  }

  Widget _buildProgressBar(DesignConfig design) {
    return ValueListenableBuilder<int>(
      valueListenable: _progress,
      builder: (context, progress, child) {
        return ValueListenableBuilder<bool>(
          valueListenable: _hasError,
          builder: (context, hasError, child) {
            if (progress < 100 && !hasError) {
              final double value = progress / 100.0;
              return AppSemantics.progressValue(
                value: value,
                label: L10n.of(context).labelPageLoadProgress,
                child: Container(
                  height: 3,
                  width: double.infinity,
                  alignment: Alignment.centerLeft,
                  color: design.colors.surfaceVariant,
                  child: FractionallySizedBox(
                    widthFactor: value,
                    child: Container(color: design.colors.primary),
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        );
      },
    );
  }

  Widget _buildWebViewStack() {
    return Stack(
      fit: StackFit
          .expand, // Forces tight constraints on the WebView platform view
      children: [
        WebViewWidget(controller: _controller),
        ValueListenableBuilder<bool>(
          valueListenable: _hasError,
          builder: (context, hasError, child) {
            if (hasError) {
              return AppErrorView(
                onRetry: () {
                  _hasError.value = false;
                  _progress.value = 0;
                  _loadUrl(widget.url);
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    Widget content = Column(
      children: [
        if (widget.showHeader)
          AppHeader(
            title: widget.title ?? '',
            leading: AppBackButton(
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
        _buildProgressBar(design),
        Expanded(child: _buildWebViewStack()),
      ],
    );

    if (widget.useSafeArea) {
      content = SafeArea(child: content);
    }

    return Container(color: design.colors.canvas, child: content);
  }
}
