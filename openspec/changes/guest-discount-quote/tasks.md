## 1. Core API & Models

- [x] 1.1 Add `ApiEndpoints.discountQuote` in `packages/core/lib/network/api_endpoints.dart`.
- [x] 1.2 Add `DiscountQuoteDto`, `OrderDto.fromQuote`, and `OrderDto.isQuote` in `packages/core/lib/data/models/store_models.dart`.
- [x] 1.3 Add `quoteDiscount` to `DataSource`, `HttpDataSource`, and `MockDataSource`.

## 2. Store Repository, Provider & UI

- [x] 2.1 Add `quoteDiscount` to `StoreRepository` in `packages/courses/lib/repositories/store_repository.dart`.
- [x] 2.2 Update `ProductDiscountNotifier.applyCoupon` in `packages/courses/lib/providers/store_providers.dart` to use `quoteDiscount` when `!isAuthenticatedProvider`.
- [x] 2.3 Guard `!discountOrder.isQuote` and re-apply `appliedCouponCode` via `createOrder` → `applyCoupon` → `confirmOrder` in `ProductDetailScreen._handlePurchase`.

## 3. Verification

- [x] 3.1 Add unit tests for `ProductDiscountNotifier` guest quote / error / remove flows in `packages/courses/test/providers/store_providers_test.dart`.
- [x] 3.2 Add widget test for guest quote → login → Buy Now call order in `packages/courses/test/screens/store/product_detail_screen_test.dart`, and run `flutter test` + `flutter analyze`.
