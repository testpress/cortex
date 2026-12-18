# apple-iap-purchase-flow Specification

## Purpose
TBD - created by archiving change add-apple-iap-purchase-flow. Update Purpose after archive.
## Requirements
### Requirement: Core StoreKit Service Abstraction
`packages/core` SHALL provide an `AppleIapService` wrapping `in_app_purchase` to query StoreKit product details, listen to `purchaseStream`, initiate purchases with `applicationUsername`, and complete verified transactions.

#### Scenario: Query localized product details from StoreKit
- **WHEN** `AppleIapService` queries StoreKit with a set of Apple product IDs and StoreKit is available
- **THEN** it SHALL return the matching localized `ProductDetails` (including formatted localized price and currency) keyed by product ID

#### Scenario: Initiate purchase with student account token
- **WHEN** a purchase is initiated for a StoreKit `ProductDetails` with a student account token
- **THEN** `AppleIapService` SHALL call `buyNonConsumable` passing `applicationUsername` set to the student account token

### Requirement: iOS Apple IAP Purchase UI and Localized Pricing
When Apple IAP is enabled on iOS, `ProductDetailScreen` and plan selection widgets SHALL display localized prices returned by StoreKit, hide unsupported checkout options (coupons, discounts, installments, external payment gateways), and show **Start Learning** for already-entitled products.

#### Scenario: Localized StoreKit price displayed on iOS when Apple IAP is enabled
- **WHEN** `ProductDetailScreen` loads an eligible product with an Apple Product ID on iOS while Apple IAP is enabled
- **THEN** the UI SHALL show a price skeleton placeholder while StoreKit `ProductDetails` is loading (when no backend `apple_iap` formatted price is present) instead of flashing the regular web `₹` price, SHALL display the localized price returned by StoreKit (or fall back to the option's `apple_iap` formatted/selling price from the backend), SHALL hide the web strikethrough price when an Apple IAP price or loading placeholder is shown, and SHALL NOT render coupon, discount, or installment buttons

#### Scenario: Store list and dashboard cards show Apple IAP price on iOS
- **WHEN** `StoreProducts` fetches products on iOS while Apple IAP is enabled, or `ProductList` / `PaidActiveHomeScreen` / `ProductCard` renders Apple IAP-enabled products on iOS
- **THEN** `StoreProducts` SHALL pass `apple_iap=true` to the products API on iOS, the app SHALL batch-query StoreKit `ProductDetails` for the list's `appleProductId`s on iOS, and `ProductCard` SHALL show a price skeleton placeholder while StoreKit is loading (when no `defaultAppleFormattedPrice` is present) and then display StoreKit's localized price (or `defaultAppleFormattedPrice` fallback, hiding the web strikethrough price) when available, while Android and web continue showing regular prices

#### Scenario: Start Learning shown for already-entitled product
- **WHEN** a student already has valid access to the product
- **THEN** `ProductDetailScreen` SHALL display the **Start Learning** action instead of **Buy Now** or **Proceed to Buy**

#### Scenario: Unavailable IAP blocks external gateway fallback
- **WHEN** Apple IAP is enabled on iOS and a paid product has no valid/available StoreKit product configuration
- **THEN** `ProductDetailScreen` SHALL NOT fall back to Razorpay, PayU, or any external payment gateway

#### Scenario: Plans without Apple IAP product configuration are hidden on iOS
- **WHEN** `ProductDetailScreen` (or its plan selection, comparison, or subscription sheet widgets) renders a plan-based product on iOS while Apple IAP is enabled
- **THEN** any plan detail whose `apple_iap` (`appleProductId`) is `null` or empty (and any plan with no remaining eligible plan details) SHALL be excluded on iOS, while Android and web continue displaying all plans unchanged

### Requirement: End-to-End Purchase State Handling and Verification
Tapping the purchase action on iOS when Apple IAP is enabled SHALL initiate a pending Order (passing `plan_detail_id` for plan-based options or `order_items[0].price` for price-based options), launch the StoreKit sheet, submit completed transactions for backend verification, complete the StoreKit transaction, and update UI states while leaving Android and web flows unchanged.

#### Scenario: Successful purchase verification completes Order and grants access
- **WHEN** StoreKit emits a `PurchaseStatus.purchased` update for an initiated Apple IAP purchase whose `appAccountToken` matches the active order's `appAccountToken`
- **THEN** the app SHALL submit the transaction details for backend verification, call `completePurchase` after verification succeeds, refresh store/course entitlements, transition immediately to **Start Learning** (when the product has linked courses) without flashing **Buy Now**, and display the success state

#### Scenario: Cancelled or failed purchase does not grant access
- **WHEN** StoreKit emits `PurchaseStatus.canceled` or `PurchaseStatus.error`
- **THEN** the app SHALL clear the loading state, display a localized toast message via `AppToast` (and keep persistent unavailable/pending notices inline), and SHALL NOT grant product access

#### Scenario: Pending StoreKit transaction recovers instead of deadlocking
- **WHEN** `buyNonConsumable` fails with `storekit_duplicate_product_object` because an unfinished transaction is already in StoreKit's queue
- **THEN** the app SHALL trigger `restorePurchases` and SHALL only verify a `PurchaseStatus.restored` transaction against the active order when its `appAccountToken` matches the active order's `appAccountToken`

#### Scenario: Stale or unmapped stream updates are ignored before purchase
- **WHEN** StoreKit emits a purchase update while no order is active (`_activeOrderId == null`) or for a different product ID
- **THEN** `AppleIapPurchaseController` SHALL ignore the update rather than failing with a missing active order error

#### Scenario: Failed verification preserves transaction for retry
- **WHEN** backend verification fails for a completed StoreKit transaction
- **THEN** `AppleIapPurchaseController` SHALL NOT call `completePurchase` (so StoreKit retains the unfinished transaction for re-delivery/recovery), SHALL document this behavior, and SHALL allow retrying verification via `retryVerification()` or tapping the purchase action again

#### Scenario: Android and web purchase flows remain unchanged
- **WHEN** `ProductDetailScreen` is used on Android or web
- **THEN** existing payment gateway checkout, coupons, discounts, and installment flows SHALL continue functioning unchanged

