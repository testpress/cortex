import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Capability gate for external payment links (such as WhatsApp purchase links).
///
/// Restricted to Android because iOS App Store guidelines prohibit
/// redirecting digital course purchases to external payment channels; iOS
/// continues to use in-app checkout or Apple In-App Purchase.
final externalPaymentLinkSupportedProvider = Provider<bool>((ref) {
  return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
});
