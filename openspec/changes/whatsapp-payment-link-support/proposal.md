## Why

Institutes such as Delhi IAS Academy collect course payments offline via WhatsApp rather than through an online payment gateway. The backend now exposes an optional `payment_link` attribute on `/api/v3/products/<slug>` (e.g., a `https://wa.me/...` link), so Cortex needs to launch that link externally on non-iOS platforms when the user taps Buy Now. iOS must skip `payment_link` and keep the standard in-app checkout flow to comply with Apple App Store guidelines.

## What Changes

- Add optional `paymentLink` (`payment_link`) field and JSON serialization (`fromJson` / `toJson`) to `ProductDto` in `packages/core/lib/data/models/store_models.dart`.
- Update `ProductDetailScreen._initiatePurchase` in `packages/courses/lib/screens/store/product_detail_screen.dart` to launch valid `http`/`https` `paymentLink` URLs externally (`LaunchMode.externalApplication`) on non-iOS platforms (`defaultTargetPlatform != TargetPlatform.iOS`) before entering plan selection or `PaymentProcessingScreen`, falling back to native checkout if launching fails or the link is invalid.
- Add unit tests in `packages/core/test/data/models/product_dto_test.dart` and widget tests in `packages/courses/test/screens/store/product_detail_screen_test.dart` covering Android external launch, iOS skip behavior, and fallback.

## Capabilities

### Modified Capabilities
- `store-purchasing`: Support optional `payment_link` on `ProductDto` to launch an external purchase/WhatsApp link on non-iOS platforms while skipping `payment_link` on iOS.

## Impact

- `packages/core/lib/data/models/store_models.dart`: Add `paymentLink` field and JSON mapping to `ProductDto`.
- `packages/courses/lib/screens/store/product_detail_screen.dart`: Launch valid external `paymentLink` on non-iOS platforms before native checkout.
- `packages/core/test/data/models/product_dto_test.dart`: Unit tests for `payment_link` parsing and serialization.
- `packages/courses/test/screens/store/product_detail_screen_test.dart`: Widget tests for external launch, iOS skip, and fallback behavior.
