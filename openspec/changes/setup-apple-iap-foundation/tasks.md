## 1. Add In-App Purchase Dependency

- [x] 1.1 Add `in_app_purchase` to `packages/core/pubspec.yaml`
- [x] 1.2 Run `flutter pub get` in `packages/core` and `app` to resolve dependencies

## 2. Configure iOS Native Capabilities & CocoaPods

- [x] 2.1 Update CocoaPods in `app/ios` (`pod install`) to link `in_app_purchase_storekit`
- [x] 2.2 Configure In-App Purchase capability and entitlements in `app/ios/Runner.xcodeproj` and `Runner.entitlements`

## 3. Verification

- [x] 3.1 Validate iOS compilation and dependency linking
