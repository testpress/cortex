import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../design/design_provider.dart';
import 'device_orientation_helper.dart';

/// Manages HTML5/iframe fullscreen presentation and landscape orientation
/// unlocking for [WebViewController] instances.
///
/// On Android, registers [AndroidWebViewController.setCustomWidgetCallbacks] to
/// host the WebView's fullscreen custom widget in a root-navigator route.
/// Across both Android and iOS, listens to [fullscreenChannelName] JavaScript
/// messages and Android custom-widget callbacks so phones automatically enter
/// landscape during video fullscreen and restore default orientations on exit.
class WebViewFullscreenHelper {
  /// Name of the JavaScript channel used to report DOM fullscreen changes.
  static const String fullscreenChannelName = 'FullscreenChannel';

  /// JavaScript snippet that observes `fullscreenchange` and
  /// `webkitfullscreenchange` events and notifies [fullscreenChannelName].
  static const String fullscreenObserverScript =
      '''
    (function () {
      if (window.__tpFullscreenObserverAttached) return;
      window.__tpFullscreenObserverAttached = true;
      function notifyFullscreenState() {
        try {
          var isFs = !!(
            document.fullscreenElement ||
            document.webkitFullscreenElement ||
            document.mozFullScreenElement ||
            document.msFullscreenElement
          );
          if (window.$fullscreenChannelName) {
            window.$fullscreenChannelName.postMessage(isFs ? 'enter' : 'exit');
          }
        } catch (e) {}
      }
      document.addEventListener('fullscreenchange', notifyFullscreenState);
      document.addEventListener('webkitfullscreenchange', notifyFullscreenState);
    })();
  ''';

  OnHideCustomWidgetCallback? _hideFullscreenCallback;
  PageRoute<void>? _fullscreenRoute;
  NavigatorState? _fullscreenNavigator;
  bool _isInFullscreen = false;

  /// Attaches fullscreen callbacks and the JS fullscreen channel to [controller].
  void attach(
    WebViewController controller, {
    required BuildContext Function() getContext,
    required bool Function() isMounted,
  }) {
    controller.addJavaScriptChannel(
      fullscreenChannelName,
      onMessageReceived: (JavaScriptMessage message) {
        if (!isMounted()) return;
        if (message.message == 'enter') {
          _enterFullscreenOrientation();
        } else if (message.message == 'exit' && _fullscreenRoute == null) {
          _exitFullscreenOrientation();
        }
      },
    );

    final platformController = controller.platform;
    if (platformController is AndroidWebViewController) {
      platformController.setCustomWidgetCallbacks(
        onShowCustomWidget: (customWidget, callback) =>
            _handleShowFullscreenWidget(
              customWidget,
              callback,
              getContext: getContext,
              isMounted: isMounted,
            ),
        onHideCustomWidget: () => _handleHideFullscreenWidget(
          getContext: getContext,
          isMounted: isMounted,
        ),
      );
    }
  }

  /// Injects [fullscreenObserverScript] into [controller], ignoring errors if
  /// the page blocks script execution.
  Future<void> injectObserver(WebViewController controller) async {
    try {
      await controller.runJavaScript(fullscreenObserverScript);
    } catch (_) {
      // Non-fatal if the loaded page blocks script execution.
    }
  }

  void _enterFullscreenOrientation() {
    if (_isInFullscreen) return;
    _isInFullscreen = true;
    DeviceOrientationHelper.allowVideoOrientations();
  }

  void _exitFullscreenOrientation() {
    if (!_isInFullscreen) return;
    _isInFullscreen = false;
    DeviceOrientationHelper.lockToDeviceDefault();
  }

  void _handleShowFullscreenWidget(
    Widget customWidget,
    OnHideCustomWidgetCallback callback, {
    required BuildContext Function() getContext,
    required bool Function() isMounted,
  }) {
    if (!isMounted()) {
      callback();
      return;
    }
    if (_fullscreenRoute != null) {
      return;
    }

    final context = getContext();
    final design = Design.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    _hideFullscreenCallback = callback;
    _fullscreenNavigator = navigator;
    _enterFullscreenOrientation();

    final route = PageRouteBuilder<void>(
      // Keep the underlying WebView PlatformView onstage so Android does not
      // detach it and immediately exit HTML5 fullscreen.
      opaque: false,
      pageBuilder: (routeContext, animation, secondaryAnimation) {
        return PopScope(
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) {
              _clearFullscreenFromRoute();
            }
          },
          child: ColoredBox(
            color: design.colors.overlay.withValues(alpha: 1.0),
            child: SafeArea(child: SizedBox.expand(child: customWidget)),
          ),
        );
      },
    );
    _fullscreenRoute = route;
    navigator.push(route).whenComplete(_clearFullscreenFromRoute);
  }

  void _clearFullscreenFromRoute() {
    if (_fullscreenRoute == null && _hideFullscreenCallback == null) {
      _exitFullscreenOrientation();
      return;
    }
    _fullscreenRoute = null;
    _fullscreenNavigator = null;
    final hide = _hideFullscreenCallback;
    _hideFullscreenCallback = null;
    _exitFullscreenOrientation();
    hide?.call();
  }

  void _handleHideFullscreenWidget({
    required BuildContext Function() getContext,
    required bool Function() isMounted,
  }) {
    final route = _fullscreenRoute;
    final navigator = _fullscreenNavigator;
    _fullscreenRoute = null;
    _fullscreenNavigator = null;
    _hideFullscreenCallback = null;
    _exitFullscreenOrientation();
    if (route == null || !isMounted() || !route.isActive) {
      return;
    }
    final activeNavigator =
        navigator ?? Navigator.of(getContext(), rootNavigator: true);
    if (route.isCurrent) {
      activeNavigator.pop();
    } else {
      activeNavigator.removeRoute(route);
    }
  }

  /// Restores orientation if a page navigation starts while fullscreen is
  /// active (e.g. if a DOM `fullscreenchange` exit event was missed).
  void onPageStarted() {
    if (_fullscreenRoute == null) {
      _exitFullscreenOrientation();
    }
  }

  /// Cleans up any active fullscreen route and restores device orientations.
  ///
  /// Orientation is process-global, so `_exitFullscreenOrientation` is guarded
  /// by `_isInFullscreen` to avoid overriding another screen's orientation when
  /// a non-fullscreen WebView is disposed.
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
    _exitFullscreenOrientation();
  }
}
