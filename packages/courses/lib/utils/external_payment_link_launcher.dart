import 'package:core/core.dart';

/// Attempts to launch [product.externalPaymentUri] externally when [isSupported]
/// is `true`.
///
/// Returns `true` if handled externally (or if the caller unmounted while
/// launching), signaling that native checkout should not proceed.
Future<bool> launchExternalPaymentLink({
  required bool isSupported,
  required ProductDto product,
  required SentryService sentryService,
  required bool Function() isMounted,
}) async {
  if (!isSupported) return false;

  final paymentUri = product.externalPaymentUri;
  if (paymentUri == null) return false;

  try {
    final launched = await launchUrl(
      paymentUri,
      mode: LaunchMode.externalApplication,
    );
    // Treat an unmounted caller as handled so native checkout never opens
    // from a dismissed sheet or popped screen.
    return launched || !isMounted();
  } catch (e, st) {
    sentryService.captureException(e, stackTrace: st);
    // Same as above: skip fallback checkout if the caller already unmounted.
    return !isMounted();
  }
}
