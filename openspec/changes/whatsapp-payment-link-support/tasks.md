## 1. ProductDto & Core Capability (`packages/core`)

- [x] 1.1 Add optional `final String? paymentLink;` field, constructor parameter, `fromJson` (`json['payment_link'] as String?`), `toJson` (`'payment_link': paymentLink`), `withAppleIapPlansOnly()` forwarding, and `externalPaymentUri` getter in `packages/core/lib/data/models/store_models.dart`.
- [x] 1.2 Add `externalPaymentLinkSupportedProvider` (Android-only capability gate) in `packages/core/lib/payment/external_payment_link_capability.dart` and export it via `packages/core/lib/payment/payment.dart`.
- [x] 1.3 Add unit tests in `packages/core/test/data/models/product_dto_test.dart` verifying `payment_link` parsing/serialization, `withAppleIapPlansOnly()` preservation, and `externalPaymentUri` validation for valid, whitespace-padded, and invalid links.

## 2. External Payment Link Launch (`packages/courses`)

- [x] 2.1 Add `plugin_platform_interface` and `url_launcher_platform_interface` to `dev_dependencies` in `packages/courses/pubspec.yaml`.
- [x] 2.2 Update `ProductDetailScreen._initiatePurchase` in `packages/courses/lib/screens/store/product_detail_screen.dart` to return `Future<void>`, guard double taps with `_isLaunchingExternalPayment`, check `externalPaymentLinkSupportedProvider` and `product.externalPaymentUri`, and launch via `launchUrl(..., mode: LaunchMode.externalApplication)` on Android only.
- [x] 2.3 Add widget tests in `packages/courses/test/screens/store/product_detail_screen_test.dart` (mocking `UrlLauncherPlatform`) verifying: valid `paymentLink` launches externally on Android with zero `createAndConfirmOrder` calls, `paymentLink` is skipped on `TargetPlatform.iOS`, failed launches fall back to native checkout, and double taps do not trigger duplicate launches.

## 3. Verification

- [x] 3.1 Run `flutter analyze` and `flutter test` for `packages/core` and `packages/courses` and confirm all checks pass.
