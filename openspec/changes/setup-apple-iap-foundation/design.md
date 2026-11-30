## Context

Cortex is an SDK-first Flutter monorepo where `packages/core` is the platform SDK holding payment abstractions and third-party gateway integrations, while `app/` is the consumer shell. To comply with Apple App Store Review Guideline 3.1.1 and unblock App Store Connect IAP product configuration, the iOS binary must include Apple In-App Purchase (StoreKit) capabilities.

This design covers the foundational setup: integrating the `in_app_purchase` Flutter plugin and configuring the native iOS capability, without introducing active payment logic or changing existing gateways.

## Goals / Non-Goals

**Goals:**
- Add `in_app_purchase` dependency to `packages/core/pubspec.yaml`.
- Link native StoreKit frameworks via CocoaPods in `app/ios`.
- Enable the In-App Purchase capability in `app/ios/Runner.xcodeproj` and `app/ios/Runner/Runner.entitlements`.
- Verify clean compilation on iOS without warnings or conflicts.

**Non-Goals:**
- Implementing `AppleIapHandler` or StoreKit checkout UI (handled in a subsequent change once backend APIs are finalized).
- Wiring backend order creation or receipt verification endpoints.
- Modifying Android or Web payment flows (Razorpay/PayU).

## Decisions

### 1. Add `in_app_purchase` to `packages/core` instead of `app`
- **Decision**: Declare the dependency in `packages/core/pubspec.yaml`.
- **Rationale**: Payment handlers (`razorpay_handler.dart`, `payu_handler.dart`, `payment_gateway_factory.dart`) are centralized in `packages/core`. When StoreKit handlers are implemented, they will naturally reside alongside existing handlers in `packages/core`.
- **Alternatives Considered**: Adding directly to `app/pubspec.yaml` was rejected to adhere to the SDK-first monorepo pattern.

### 2. Configure In-App Purchase Capability in Git
- **Decision**: Update `Runner.xcodeproj/project.pbxproj` and `Runner.entitlements` to explicitly include the `com.apple.InAppPurchase` entitlement.
- **Rationale**: Apple App Store Connect inspects binary entitlements upon upload. Without this entitlement, App Store Connect will not recognize the app as IAP-capable. Committing this ensures CI/CD builds produce compliant binaries.

## Risks / Trade-offs

- **[Risk] CocoaPods dependency conflict with existing pods (e.g. Razorpay Core pod)**
  - *Mitigation*: Run `pod install` and perform a dry-run build (`flutter build ios --no-codesign`) to verify dependency compatibility.
- **[Risk] Incomplete IAP submission to public App Store Review**
  - *Mitigation*: This foundation is intended for TestFlight / sandbox setup to unblock backend product configuration; public submission occurs only after end-to-end checkout wiring.
