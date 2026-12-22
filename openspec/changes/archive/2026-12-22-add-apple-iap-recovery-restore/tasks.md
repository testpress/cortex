## 1. Core API Contract & Recovery Controller (`packages/core`)

- [x] 1.1 Add `AppleIapRestoreResultDto` in `store_models.dart` and `restoreAppleIap` endpoint/method on `ApiEndpoints`, `DataSource`, `HttpDataSource`, and `MockDataSource`
- [x] 1.2 Add `AppleIapRecoveryController` and `appleIapRecoveryControllerProvider` in `packages/core` to handle startup `purchaseStream` recovery, manual `restorePurchases()` with empty-restore timeout, and safe `completePurchase()` handling for verified and foreign-account transactions

## 2. App-Startup Recovery & Store Coordination (`packages/testpress`, `packages/courses`)

- [x] 2.1 Wire `appleIapRecoveryControllerProvider` at authenticated iOS app startup (gated on `appleIapEnabled == true`) and refresh course/store entitlements when recovery restores access
- [x] 2.2 Coordinate active `AppleIapPurchaseController` purchases with `AppleIapRecoveryController` so interactive purchases are not double-processed, and remove the temporary foreign-transaction QA helper from `AppleIapPurchaseController`

## 3. Restore Purchases in Settings (`packages/profile`)

- [x] 3.1 Add a **Restore Purchases** section in `AppSettingsScreen` shown only on iOS when `instituteSettingsProvider?.appleIapEnabled == true`
- [x] 3.2 Wire loading state and clear outcome feedback (*restored*, *already available*, *no recoverable purchases found*, *error*) in `AppSettingsScreen`

## 4. Verification

- [x] 4.1 Add unit tests in `packages/core/test/services/` covering startup unfinished-transaction recovery, duplicate/expired/foreign transaction handling, transient error retryability, and empty restore timeout
- [x] 4.2 Add widget tests in `packages/profile/test/` covering `AppSettingsScreen` **Restore Purchases** visibility (iOS + enabled vs. Android/disabled) and restore result states
