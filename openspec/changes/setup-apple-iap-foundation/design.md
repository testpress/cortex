## Context

Cortex is an SDK-first Flutter monorepo where `packages/core` is the platform SDK holding payment abstractions and third-party gateway integrations, while `app/` is the consumer shell. To comply with Apple App Store Review Guideline 3.1.1 and unblock App Store Connect IAP product configuration, the iOS binary must include Apple In-App Purchase (StoreKit) capabilities.

This design covers the foundational setup: integrating the `in_app_purchase` Flutter plugin and configuring the native iOS capability, without introducing active payment logic or changing existing gateways.

## Goals / Non-Goals

**Goals:**
- Add `in_app_purchase` dependency to `packages/core/pubspec.yaml`.
- Link native StoreKit frameworks via CocoaPods in `app/ios`.
- Enable the In-App Purchase capability in `app/ios/Runner.xcodeproj`.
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
- **Decision**: Update `Runner.xcodeproj/project.pbxproj` to explicitly include the `com.apple.InAppPurchase` SystemCapability on the Runner target.
- **Rationale**: In-App Purchase does not use a key in `.entitlements`; it is configured via target capabilities in `project.pbxproj` and provisioned automatically for the App ID in the Apple Developer portal. Committing this in Git ensures Xcode recognizes the capability consistently across environments.

### 3. Intentionally Unconsumed in Dart Layer for Foundation Phase
- **Decision**: Declare `in_app_purchase` in `packages/core/pubspec.yaml` without active Dart imports in this change.
- **Rationale**: Flutter's build tool only injects native plugins (`in_app_purchase_storekit`) into CocoaPods if the package is declared in the pubspec dependency graph. Declaring it now allows the iOS binary to link StoreKit and be recognized by App Store Connect. The active Dart consumer (`AppleIapHandler`) will be wired in the subsequent checkout implementation change.

## Risks / Trade-offs

- **[Risk] CocoaPods dependency conflict with existing pods (e.g. Razorpay Core pod)**
  - *Mitigation*: Run `pod install` and perform a dry-run build (`flutter build ios --no-codesign`) to verify dependency compatibility.
- **[Risk] Incomplete IAP submission to public App Store Review**
  - *Mitigation*: This foundation is intended for TestFlight / sandbox setup to unblock backend product configuration; public submission occurs only after end-to-end checkout wiring.

## Verification Evidence

- **Static Analysis**: `cd packages/core && flutter analyze` passed with 0 issues.
- **CocoaPods Integration**: `pod install` completed with 0 errors, successfully linking `in_app_purchase_storekit (0.0.1)`.
- **iOS Build Validation**: `cd app && flutter build ios --no-codesign` compiled and linked cleanly (`✓ Built build/ios/iphoneos/Runner.app (94.8MB)`) alongside Razorpay and PayU pods.
- **Live Simulator Execution**: Compiled and launched on iPhone 16 iOS Simulator, live-querying StoreKit with `InAppPurchase.instance.isAvailable() == true`.
