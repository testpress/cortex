# Design: Installment External Payment Link Redirect

## Approach
1. Move the external payment link launch logic out of `_ProductDetailScreenState._tryLaunchExternalPaymentLink` into `packages/courses/lib/utils/external_payment_link_launcher.dart` (`launchExternalPaymentLink`) as a pure Riverpod-free helper taking `isSupported`, `product`, `sentryService`, and `isMounted` so callers read providers synchronously before any `await`.
2. Inside `ProductInstallmentSheet._startInstallmentPayment`:
   - Keep the existing authentication guard (`!isAuthenticatedProvider` closes the sheet and pushes `/login`).
   - Guard duplicate taps with `_isLaunchingExternalPayment`.
   - Read `externalPaymentLinkSupportedProvider` and `sentryServiceProvider` before awaiting `launchExternalPaymentLink`.
   - If handled externally (or if the sheet unmounted during launch, intentionally skipping fallback just like `ProductDetailScreen`), close the sheet (`widget.onClose()`) when mounted and return without calling `PaymentProcessingScreen.start`.
   - If unsupported (iOS / web), absent (`externalPaymentUri == null`), or `launchUrl` fails while mounted, proceed with normal `PaymentProcessingScreen` installment checkout.
