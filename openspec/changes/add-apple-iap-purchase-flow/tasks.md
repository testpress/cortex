## 1. Core SDK StoreKit Service & Models (`packages/core`)

- [x] 1.1 Extend `ProductDto`, `PriceDto`, `PlanDetailDto`, `OrderDto`, and `InstituteSettings` with optional Apple IAP fields (`appleProductId`, `appleFormattedPrice`, `appleIapEnabled`, `appAccountToken`) and backward-compatible JSON parsing
- [x] 1.2 Create `AppleIapService` (and injectable `AppleIapClient` interface + Riverpod provider) wrapping `isAvailable`, `queryProductDetails`, `purchaseStream`, `buyNonConsumable`, `restorePurchases`, and `completePurchase`
- [x] 1.3 Add `apple_iap=true` product filtering, `priceId` / `paymentMethod` support on `createOrder`, and `verifyAppleIap` endpoint/data-source methods
- [x] 1.4 Export `AppleIapService` and related types from `packages/core/lib/core.dart`

## 2. Courses Repository & Providers (`packages/courses`)

- [x] 2.1 Add Apple IAP Order initiation (`initiateAppleIapOrder` returning pending Order + student `appAccountToken`) and transaction verification (`verifyAppleIapTransaction`) to `StoreRepository`
- [x] 2.2 Add `AppleIapPurchaseController` and `AppleIapCatalogNotifier` in `apple_iap_providers.dart` to batch-load localized StoreKit `ProductDetails`, handle `storekit_duplicate_product_object` recovery, and coordinate purchase states (`idle`, `loading`, `pending`, `verifying`, `success`, `cancelled`, `error`)
- [x] 2.3 Pass `apple_iap=true` in `StoreProducts` / `StoreRepository.fetchProducts` on iOS

## 3. Store, Dashboard & Product Detail UI (`packages/courses`, `packages/testpress`)

- [x] 3.1 Update `ProductList`, `PaidActiveHomeScreen`, and `ProductCard` to batch-query `appleIapCatalogProvider`, show localized StoreKit prices (or `defaultAppleFormattedPrice` fallback), and hide web strikethrough prices on iOS
- [x] 3.2 Update `ProductDetailScreen`, `ProductPlanSection`, and `ProductPlanCard` to display localized StoreKit prices (with backend `apple_iap` fallback), hide coupons/discounts/installments, and block external payment gateway fallback when Apple IAP is active on iOS
- [x] 3.3 Show **Start Learning** instead of **Buy Now** when the student already has valid product access
- [x] 3.4 Wire purchase button to initiate pending Order, launch StoreKit with `applicationUserName`, verify transactions, finish StoreKit purchases, refresh store/courses, and display lifecycle states

## 4. Verification

- [x] 4.1 Add unit tests in `packages/core/test/services/apple_iap_service_test.dart` covering `AppleIapService` and Apple IAP DTO parsing
- [x] 4.2 Add widget tests in `packages/courses/test/widgets/store/product_card_test.dart` covering iOS localized/fallback pricing vs Android/web pricing
- [x] 4.3 Add widget tests in `packages/courses/test/screens/store/product_detail_screen_test.dart` covering localized/fallback prices, **Start Learning** state, unavailable IAP blocking fallback, purchase lifecycle states, and Android/web regression preservation
