## 1. Shared Launcher & Screen Integration (`packages/courses`)

- [x] 1.1 Extract `launchExternalPaymentLink` into `packages/courses/lib/utils/external_payment_link_launcher.dart` and reuse it in `ProductDetailScreen`.
- [x] 1.2 Update `ProductInstallmentSheet._startInstallmentPayment` to launch `product.externalPaymentUri` via `launchExternalPaymentLink` before starting `PaymentProcessingScreen` (with double-tap guard and sheet close).

## 2. Tests & Verification

- [x] 2.1 Add widget tests in `packages/courses/test/widgets/store/product_installment_sheet_test.dart` for Android WhatsApp launch (plan + ongoing), iOS bypass, and fallback when `launchUrl` returns `false`.
- [x] 2.2 Run `dart format`, `flutter analyze`, and `flutter test` on `packages/courses`.
