# Design: Installment External Payment Link Redirect

## Approach
1. Move the external payment link launch logic out of `_ProductDetailScreenState._tryLaunchExternalPaymentLink` into `packages/courses/lib/utils/external_payment_link_launcher.dart` (`launchExternalPaymentLink`).
2. Inside `ProductInstallmentSheet._startInstallmentPayment`:
   - Keep the existing authentication guard (`!isAuthenticatedProvider` closes the sheet and pushes `/login`).
   - Guard duplicate taps with `_isLaunchingExternalPayment`.
   - Call `launchExternalPaymentLink(ref: ref, product: widget.product, isMounted: () => mounted)`.
   - If handled externally (returns `true`), close the sheet (`widget.onClose()`) and return without calling `PaymentProcessingScreen.start`.
   - If unsupported (iOS / web), absent (`externalPaymentUri == null`), or `launchUrl` returns `false`, proceed with normal `PaymentProcessingScreen` installment checkout.
