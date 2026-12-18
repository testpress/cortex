import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Manages authentication state persisted by embedded WebViews.
class WebViewSessionService {
  WebViewSessionService({Future<bool> Function()? clearCookies})
    : _clearCookies = clearCookies ?? WebViewCookieManager().clearCookies;

  final Future<bool> Function() _clearCookies;

  /// Clears cookies shared by all WebViews in the application.
  Future<void> clearSession() async {
    await _clearCookies();
  }
}

final webViewSessionServiceProvider = Provider<WebViewSessionService>(
  (ref) => WebViewSessionService(),
);
