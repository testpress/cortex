import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Attempts to launch [product.externalPaymentUri] externally when supported.
///
/// Returns `true` if handled externally (or if the caller unmounted),
/// signaling that native checkout should not proceed.
Future<bool> launchExternalPaymentLink({
  required WidgetRef ref,
  required ProductDto product,
  required bool Function() isMounted,
}) async {
  if (!ref.read(externalPaymentLinkSupportedProvider)) {
    return false;
  }

  final paymentUri = product.externalPaymentUri;
  if (paymentUri == null) return false;

  try {
    final launched = await launchUrl(
      paymentUri,
      mode: LaunchMode.externalApplication,
    );
    return launched || !isMounted();
  } catch (e, st) {
    ref.read(sentryServiceProvider).captureException(e, stackTrace: st);
    return !isMounted();
  }
}
