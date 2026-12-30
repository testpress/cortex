import 'dart:async';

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
  OverlayEntry? _fullscreenOverlay;
  Timer? _orientationTimer;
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
        } else if (message.message == 'exit' && _fullscreenOverlay == null) {
          _exitFullscreenOrientation();
        }
      },
    );

    final platformController = controller.platform;
    if (platformController is AndroidWebViewController) {
      platformController.setMediaPlaybackRequiresUserGesture(false);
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
    DeviceOrientationHelper.lockToLandscape();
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
    if (_fullscreenOverlay != null) {
      return;
    }

    final context = getContext();
    final design = Design.of(context);
    final overlay = Overlay.of(context, rootOverlay: true);
    final hasRouter = Router.maybeOf(context) != null;
    _hideFullscreenCallback = callback;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) {
        final content = ColoredBox(
          color: design.colors.overlay.withValues(alpha: 1.0),
          child: SafeArea(child: SizedBox.expand(child: customWidget)),
        );
        if (!hasRouter) return content;
        return BackButtonListener(
          onBackButtonPressed: () async {
            _clearFullscreenFromOverlay();
            return true;
          },
          child: content,
        );
      },
    );
    _fullscreenOverlay = entry;
    overlay.insert(entry);
    // Let the fullscreen PlatformView finish attaching its surface before
    // rotating the Activity, so Chromium does not pause on surface loss.
    _orientationTimer?.cancel();
    _orientationTimer = Timer(const Duration(milliseconds: 150), () {
      if (_fullscreenOverlay == entry && isMounted()) {
        _enterFullscreenOrientation();
      }
    });
  }

  void _clearFullscreenFromOverlay() {
    _orientationTimer?.cancel();
    _orientationTimer = null;
    final entry = _fullscreenOverlay;
    final hide = _hideFullscreenCallback;
    _fullscreenOverlay = null;
    _hideFullscreenCallback = null;
    entry?.remove();
    _exitFullscreenOrientation();
    hide?.call();
  }

  void _handleHideFullscreenWidget({
    required BuildContext Function() getContext,
    required bool Function() isMounted,
  }) {
    _orientationTimer?.cancel();
    _orientationTimer = null;
    final entry = _fullscreenOverlay;
    _fullscreenOverlay = null;
    _hideFullscreenCallback = null;
    entry?.remove();
    _exitFullscreenOrientation();
  }

  /// Restores orientation if a page navigation starts while fullscreen is
  /// active (e.g. if a DOM `fullscreenchange` exit event was missed).
  void onPageStarted() {
    if (_fullscreenOverlay == null) {
      _exitFullscreenOrientation();
    }
  }

  /// Cleans up any active fullscreen overlay and restores device orientations.
  ///
  /// Orientation is process-global, so `_exitFullscreenOrientation` is guarded
  /// by `_isInFullscreen` to avoid overriding another screen's orientation when
  /// a non-fullscreen WebView is disposed.
  void dispose() {
    _orientationTimer?.cancel();
    _orientationTimer = null;
    final entry = _fullscreenOverlay;
    final hide = _hideFullscreenCallback;
    _fullscreenOverlay = null;
    _hideFullscreenCallback = null;
    entry?.remove();
    hide?.call();
    _exitFullscreenOrientation();
  }
}
