# ADR 0009: Apple In-App Purchase Integration & Platform Exception

## Context
Apple App Store Review guidelines require digital course and subscription purchases inside Cortex iOS to use StoreKit (Apple In-App Purchases), and prohibit linking or falling back to external payment gateways, coupon codes, discounts, or installment plans on iOS. Meanwhile, Android and Web must continue using Razorpay, PayU, coupons, discounts, and installments unchanged.

This introduces two architectural questions:
1. Adding the `in_app_purchase` Flutter plugin to `packages/core`.
2. Branching store UI and checkout behavior on iOS, which is a business-compliance exception to [ADR 0001: Neutral UI Philosophy](./0001-neutral-ui.md).

## Decision
- **StoreKit abstraction in `packages/core`:** We add `in_app_purchase` to `packages/core` rather than maintaining custom Swift StoreKit 2 `MethodChannel` bindings. All StoreKit calls are wrapped behind `AppleIapService` and an injectable `AppleIapClient` interface for testability.
- **Centralized iOS platform gating:** The business-rule check (`!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS`) is centralized in `isAppleIapPlatformProvider` in `packages/courses/lib/providers/apple_iap_providers.dart` rather than duplicated across store screens, cards, and providers.
- **Intentional in-memory catalog cache:** `AppleIapCatalog` keeps `_queriedIds`, `_pendingIds`, and `Map<String, ProductDetails>` in memory because StoreKit `ProductDetails` represent live App Store storefront data and are not stored in Drift.
- **Scoped exception to ADR 0001:** Platform-specific StoreKit pricing, checkout, and hidden external payment options apply strictly to Apple IAP flows when enabled on iOS; all shared UI primitives remain platform-neutral.
- **Server-side token validation:** Backend verification (`validate_student_account_token` in `testpress_python` / `VerifyAppleIAPOrderView`) requires `appAccountToken` to be present on the verified Apple transaction and to match the student/institute token before completing the Order, so client-side non-JWS fallbacks cannot bypass ownership checks.

## Consequences
- **Benefit:** Restores compliant iOS app deployments without custom native StoreKit wrapper maintenance.
- **Benefit:** Keeps platform branching in a single Riverpod provider (`isAppleIapPlatformProvider`) that is easy to override in widget and unit tests.
- **Tradeoff:** `packages/core` carries `in_app_purchase` as a dependency, and iOS store screens diverge from Android/Web checkout options as required by App Store policy.
