## Context

Testpress already supports paid product browsing and checkout in Cortex via `StoreRepository`, `ProductList`, `ProductCard`, and `ProductDetailScreen` (`packages/courses`), backed by `/api/v3/products/` and `/api/v3/orders/` (`packages/core`). On Android and web, checkout creates an Order and launches Razorpay or PayU with support for coupons, discounts, and installments.

On iOS, Apple requires digital course and subscription purchases to use StoreKit In-App Purchases. When Apple IAP is enabled, the backend exposes `apple_iap` metadata (`apple_product_id`, `formatted_price`/`selling_price`) on eligible products, prices, and subscription plan details, accepts `payment_method: 'apple_iap'` on `POST /api/v3/orders/` (returning an `app_account_token`), and verifies StoreKit's signed JWS transaction via `POST /api/v3/orders/{id}/verify-apple-iap/`. This change connects Cortex iOS to those endpoints through `in_app_purchase` while keeping Android and web checkout untouched.

## Goals / Non-Goals

**Goals:**
- Encapsulate `in_app_purchase` StoreKit operations (`isAvailable`, `queryProductDetails`, `purchaseStream`, `buyNonConsumable`, `restorePurchases`, `completePurchase`) in a testable `AppleIapService` inside `packages/core`.
- Extend store and institute DTOs (`ProductDto`, `PriceDto`, `PlanDetailDto`, `OrderDto`, `InstituteSettings`) with backward-compatible Apple IAP fields.
- Display localized StoreKit prices (with backend `apple_iap` formatted/selling price fallback) on iOS Store, Dashboard, and Product Detail screens, and show **Start Learning** for already-entitled products.
- Initiate pending Orders with `appAccountToken`, launch StoreKit, verify transactions on the backend, finish StoreKit transactions, and surface loading, pending, cancelled, failed, and success states.
- Keep Android and web payment flows completely unchanged.

**Non-Goals:**
- App-startup unfinished transaction recovery and **Restore Purchases** in settings.
- Automated price sync, coupons, discounts, installments, or discounted subscription upgrades on iOS IAP.
- Changing Android or web checkout flows.

## Decisions

### 1. SDK-First StoreKit Abstraction in `packages/core`
- **Decision**: Place `AppleIapService` and an injectable `AppleIapClient` interface (`StoreKitIapClient` by default) in `packages/core` rather than calling `InAppPurchase.instance` directly inside `packages/courses`.
- **Rationale**: Keeps platform plugin dependencies in the core SDK, enables deterministic unit and widget testing via fakes, and allows future recovery and restore features in settings to reuse the same service.

### 2. Shared `buyNonConsumable` Mapping with `applicationUserName`
- **Decision**: Route both lifetime products (non-consumable) and fixed-duration subscriptions (non-renewing) through `buyNonConsumable`, passing the backend `appAccountToken` as `applicationUserName`.
- **Rationale**: Matches `in_app_purchase`'s API for non-consumable and non-renewing products and binds every StoreKit transaction to the student's stable Testpress token for verification and webhook recovery.

### 3. Batch Catalog Querying & Backend Price Fallback
- **Decision**: Filter Store listings with `apple_iap=true` on iOS, batch-query StoreKit `ProductDetails` via `appleIapCatalogProvider` for Store/Dashboard grids, and fall back to backend `apple_iap` formatted/selling prices (hiding web strikethrough prices) until StoreKit responds. `AppleIapCatalog` intentionally keeps an in-memory cache (`_queriedIds`, `_pendingIds`, and `Map<String, ProductDetails>`) because StoreKit `ProductDetails` hold live App Store storefront objects and aren't persisted in Drift.
- **Rationale**: Prevents Store/Dashboard cards from flashing web INR prices on iOS before StoreKit queries resolve and avoids redundant StoreKit IPC round-trips within a session.

### 4. Gated iOS-Only Activation & No Gateway Fallback
- **Decision**: Activate Apple IAP UI and StoreKit checkout only on iOS when `appleIapEnabled` is true; hide coupons, discounts, and installments, and block Razorpay/PayU fallback if StoreKit is unavailable or unconfigured.
- **Rationale**: Prevents App Store guideline violations on iOS while guaranteeing zero regression on Android and web.

### 5. Duplicate Pending Transaction Recovery
- **Decision**: Catch `storekit_duplicate_product_object` during `buyNonConsumable` and trigger `restorePurchases(applicationUserName: ...)` so StoreKit re-delivers the pending transaction for verification and `completePurchase`.
- **Rationale**: Avoids deadlocking students when an earlier unfinished StoreKit transaction exists in the local queue.

## Risks / Trade-offs

- **[Risk] Backend `apple_iap` metadata shape variations**: Some endpoints nest `apple_product_id` under `apple_iap` while others may return it flat.
  - *Mitigation*: Isolate defensive parsing helpers (`_extractAppleProductId`, `_extractAppleIapFormattedPrice`) in `store_models.dart`.
- **[Risk] StoreKit unavailable in iOS Simulator**: Simulator builds without a StoreKit configuration return `isAvailable() == false` or empty `ProductDetails`.
  - *Mitigation*: Surface clear unavailable/error states in the UI without crashing or falling back to external payment gateways.
