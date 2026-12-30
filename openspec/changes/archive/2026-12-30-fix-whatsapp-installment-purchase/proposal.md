# Change: Redirect Installment Checkout to External Payment Link (WhatsApp)

## Why
Products configured with `payment_link` (such as Delhi IAS Academy's WhatsApp purchase links) already redirect to WhatsApp on standard **Buy Now** checkout (`_initiatePurchase`), but tapping Pay inside `ProductInstallmentSheet` (`_startInstallmentPayment`) bypasses `externalPaymentUri` and opens the online payment gateway (`PaymentProcessingScreen`). The client requested that installment purchases also redirect to WhatsApp when `payment_link` is set.

## What Changes
- Extract a shared external payment link launch helper (`launchExternalPaymentLink`) in `packages/courses/lib/utils/external_payment_link_launcher.dart` so `ProductDetailScreen` and `ProductInstallmentSheet` share the exact same platform gate (`externalPaymentLinkSupportedProvider`), URL launch, and Sentry error-capture behavior without duplicating logic.
- Update `ProductInstallmentSheet._startInstallmentPayment` to launch `product.externalPaymentUri` on supported platforms (Android) before falling back to `PaymentProcessingScreen`, closing the sheet cleanly and guarding against duplicate taps while launching.
- Update OpenSpec specs (`store-installments`) and add widget tests covering Android WhatsApp redirect, iOS exclusion, and fallback behavior inside `product_installment_sheet_test.dart`.

## Impact
- Affected packages: `packages/courses` only.
- Affected specs: `store-installments`.
