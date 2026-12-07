## Why

The backend added a public `POST /api/v3/orders/discount-quote/` endpoint so prospective/unauthenticated users can preview coupon discounts without creating an `Order`. Currently, `ProductDiscountNotifier.applyCoupon` always calls `createOrder` + `applyCoupon`, both of which require authentication and fail for logged-out users.

## What Changes

- Add `ApiEndpoints.discountQuote` (`'/api/v3/orders/discount-quote/'`), `DiscountQuoteDto`, and `quoteDiscount` across `DataSource`, `HttpDataSource`, `MockDataSource`, and `StoreRepository`.
- Add `OrderDto.fromQuote` and `isQuote` on `OrderDto` so guest quotes do not rely on raw sentinel checks.
- Update `ProductDiscountNotifier.applyCoupon` to use `quoteDiscount` when `!isAuthenticatedProvider`.
- Update `ProductDetailScreen._handlePurchase` to re-apply a surviving `appliedCouponCode` via `createOrder` → `applyCoupon` → `confirmOrder` if a guest quote persists across login.
- Add unit and widget tests covering guest discount quote, invalid coupon error handling, coupon removal, and post-login coupon re-application.

## Capabilities

### New Capabilities
- `guest-discount-quote`: Public coupon discount quote preview for unauthenticated store users using `POST /api/v3/orders/discount-quote/`.

### Modified Capabilities
<!-- None -->

## Impact

- `packages/core/lib/network/api_endpoints.dart`
- `packages/core/lib/data/models/store_models.dart`
- `packages/core/lib/data/sources/data_source.dart`, `http_data_source.dart`, `mock_data_source.dart`
- `packages/courses/lib/repositories/store_repository.dart`
- `packages/courses/lib/providers/store_providers.dart`
- `packages/courses/lib/screens/store/product_detail_screen.dart`
- Tests in `packages/courses/test/`
