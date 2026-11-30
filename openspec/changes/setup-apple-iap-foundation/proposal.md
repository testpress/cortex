## Why

Apple App Store Review requires apps that provide digital learning content (courses, exams, subscriptions) to support Apple In-App Purchases (IAP) on iOS. Apple App Store Connect and backend product automation require an initial iOS build containing the StoreKit capability before IAP products can be linked, verified, and configured in App Store Connect. 

This change establishes the initial baseline foundation by adding the Flutter `in_app_purchase` dependency to `packages/core` and enabling the native In-App Purchase capability in `app/ios`, without altering existing payment gateways (Razorpay, PayU) or business logic.

## What Changes

- Add `in_app_purchase` to `packages/core/pubspec.yaml`.
- Update CocoaPods dependencies (`Podfile.lock`) in `app/ios` to link the native StoreKit plugin.
- Configure the In-App Purchase entitlement and capability in `app/ios/Runner.xcodeproj` and `app/ios/Runner/Runner.entitlements`.
- Validate that the iOS target builds cleanly with the new native capability.

## Capabilities

### New Capabilities
- `apple-iap-foundation`: Introduces the `in_app_purchase` dependency and native iOS StoreKit build capabilities required for subsequent IAP checkout and StoreKit integration.

### Modified Capabilities
<!-- None: Existing payment gateways and checkout logic are untouched in this foundation phase. -->

## Impact

- **Affected Code**: `packages/core/pubspec.yaml`, `app/ios/Podfile.lock`, `app/ios/Runner.xcodeproj/project.pbxproj`, `app/ios/Runner/Runner.entitlements`.
- **APIs & Dependencies**: Added `in_app_purchase` package.
- **Platforms**: iOS build configuration updated to include the StoreKit entitlement.
