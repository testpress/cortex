# guest-discount-quote Specification

## Purpose
TBD - created by archiving change guest-discount-quote. Update Purpose after archive.
## Requirements
### Requirement: Public discount quote API integration
The system SHALL support `POST /api/v3/orders/discount-quote/` via `DataSource.quoteDiscount` and `StoreRepository.quoteDiscount`, returning a `DiscountQuoteDto` with `originalPrice`, `discountAmount`, `discountedPrice`, `processingFee`, and `total`.

#### Scenario: Successful guest discount quote
- **WHEN** `quoteDiscount` is called with a valid product slug, coupon code, and optional `planDetailId`
- **THEN** it SHALL return the parsed `DiscountQuoteDto` without creating an order

#### Scenario: Invalid coupon code on guest quote
- **WHEN** the backend responds with 400 Bad Request for an invalid or inapplicable coupon code
- **THEN** `quoteDiscount` SHALL throw an `AppException` with the backend error detail

### Requirement: Unauthenticated coupon preview in ProductDiscountNotifier
When `isAuthenticatedProvider` is `false`, `ProductDiscountNotifier.applyCoupon` SHALL call `quoteDiscount` instead of `createOrder` and `applyCoupon`, and `removeCoupon` SHALL clear the local discount state without calling the order API.

#### Scenario: Guest applies a valid coupon on product detail
- **WHEN** an unauthenticated user applies a coupon in `ProductDiscountSheet`
- **THEN** `ProductDiscountNotifier` SHALL call `quoteDiscount` (not `createOrder`) and expose `OrderDto.fromQuote` with `isQuote == true`

#### Scenario: Guest removes an applied coupon
- **WHEN** an unauthenticated user removes an applied coupon
- **THEN** `ProductDiscountNotifier` SHALL reset its state to `null` without making any network request

### Requirement: Post-login coupon re-application on purchase
If a guest quote (`isQuote == true`) and `appliedCouponCode` remain active after login, `_handlePurchase` SHALL create a real order and apply the coupon before confirming payment.

#### Scenario: Guest quotes coupon, logs in, and taps Buy Now
- **WHEN** a user applies a coupon while unauthenticated, transitions to authenticated with the screen still mounted, and taps Buy Now
- **THEN** `_handlePurchase` SHALL call `createOrder`, `applyCoupon`, and `confirmOrder` in order, and SHALL NOT call `createAndConfirmOrder` without the coupon

