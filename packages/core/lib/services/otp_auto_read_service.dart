import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_auth/smart_auth.dart';

/// Service that wraps Android's SMS User Consent API via `smart_auth`.
class OtpAutoReadService {
  OtpAutoReadService({
    Future<String?> Function()? listenForOtpOverride,
    Future<void> Function()? disposeListenerOverride,
    bool Function()? isAndroidOverride,
  }) : _listenForOtpOverride = listenForOtpOverride,
       _disposeListenerOverride = disposeListenerOverride,
       _isAndroidOverride = isAndroidOverride;

  final Future<String?> Function()? _listenForOtpOverride;
  final Future<void> Function()? _disposeListenerOverride;
  final bool Function()? _isAndroidOverride;

  bool get _isAndroid =>
      _isAndroidOverride?.call() ??
      (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  /// Listens for an incoming SMS OTP of [length] digits on Android.
  ///
  /// Returns `null` on non-Android platforms, when canceled/dismissed, or on error.
  Future<String?> listenForOtp({int length = 4}) async {
    if (!_isAndroid) return null;

    try {
      if (_listenForOtpOverride != null) {
        final raw = await _listenForOtpOverride();
        return extractOtpCode(raw, length: length);
      }

      final result = await SmartAuth.instance.getSmsWithUserConsentApi(
        matcher: '\\d{$length}',
      );
      if (kDebugMode) {
        debugPrint(
          'OtpAutoReadService: state=${result.state}, '
          'hasData=${result.hasData}, error=${result.error}',
        );
      }
      final code = result.data?.code;
      return extractOtpCode(code, length: length);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('OtpAutoReadService: exception=$e');
      }
      return null;
    }
  }

  /// Removes any active SMS User Consent listener on Android.
  Future<void> disposeListener() async {
    if (!_isAndroid) return;

    try {
      if (_disposeListenerOverride != null) {
        await _disposeListenerOverride();
        return;
      }
      await SmartAuth.instance.removeUserConsentApiListener();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('OtpAutoReadService: disposeListener exception=$e');
      }
    }
  }

  /// Extracts the first numeric OTP of [length] digits from [raw].
  static String? extractOtpCode(String? raw, {int length = 4}) {
    if (raw == null || raw.trim().isEmpty) return null;
    final match = RegExp('\\b\\d{$length}\\b').firstMatch(raw);
    return match?.group(0);
  }
}

/// Riverpod provider for [OtpAutoReadService].
final otpAutoReadServiceProvider = Provider<OtpAutoReadService>(
  (ref) => OtpAutoReadService(),
);
