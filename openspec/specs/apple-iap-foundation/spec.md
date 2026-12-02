# apple-iap-foundation Specification

## Purpose
TBD - created by archiving change setup-apple-iap-foundation. Update Purpose after archive.
## Requirements
### Requirement: Flutter In-App Purchase Dependency
The platform core SDK SHALL include the `in_app_purchase` package dependency.

#### Scenario: Core pubspec resolution
- **WHEN** `flutter pub get` is executed for `packages/core` and `app`
- **THEN** the `in_app_purchase` package resolves successfully without dependency conflicts

### Requirement: Native iOS In-App Purchase Capability
The iOS application project SHALL configure the In-App Purchase capability and link the native StoreKit framework.

#### Scenario: iOS Pods and Capabilities
- **WHEN** CocoaPods dependencies are updated in `app/ios`
- **THEN** CocoaPods links the `in_app_purchase_storekit` native plugin and the iOS project includes the `com.apple.InAppPurchase` capability without compilation errors

