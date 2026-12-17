## 1. ProductDto Payment Link (`packages/core`)

- [x] 1.1 Add optional `final String? paymentLink;` field, constructor parameter, `fromJson` (`json['payment_link'] as String?`), and `toJson` (`'payment_link': paymentLink`) in `packages/core/lib/data/models/store_models.dart`.
- [x] 1.2 Add unit tests in `packages/core/test/data/models/product_dto_test.dart` verifying `payment_link` parsing in `fromJson`, preservation in `toJson`, and null default when omitted.

## 2. External Payment Link Launch (`packages/courses`)

- [x] 2.1 Update `ProductDetailScreen._initiatePurchase` in `packages/courses/lib/screens/store/product_detail_screen.dart` to validate and launch `product.paymentLink` via `launchUrl(..., mode: LaunchMode.externalApplication)` only when `defaultTargetPlatform == TargetPlatform.android`, returning early if `launched || !mounted` and falling back to native checkout otherwise.
- [x] 2.2 Add widget tests in `packages/courses/test/screens/store/product_detail_screen_test.dart` (mocking `UrlLauncherPlatform`) verifying: valid `paymentLink` launches externally on Android with zero `createAndConfirmOrder` calls, `paymentLink` is skipped on `TargetPlatform.iOS`, and invalid/failed launches fall back to native checkout.

## 3. Verification

- [x] 3.1 Run `flutter test packages/core/test/data/models/product_dto_test.dart` and `flutter test packages/courses/test/screens/store/product_detail_screen_test.dart` and confirm all tests pass.
