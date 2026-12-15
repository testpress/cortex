## Why

If Cortex closes, crashes, or loses connectivity after Apple confirms a StoreKit purchase—or if a student reinstalls the app or switches devices with an unrecorded Apple purchase—transactions can remain unfinished in StoreKit's local queue or unfulfilled in Testpress. Completing Apple In-App Purchase support on iOS requires automatic recovery of unfinished transactions on app startup and a **Restore Purchases** option in iOS Settings.

## What Changes

- **Startup unfinished transaction recovery**: Listen to StoreKit's `purchaseStream` when an authenticated student launches Cortex iOS with Apple IAP enabled, automatically submitting unfinished transactions to the backend for verification/recovery and finishing them in StoreKit.
- **Restore Purchases in iOS Settings**: Add a **Restore Purchases** section in Cortex iOS Settings (hidden on Android, web, and when Apple IAP is disabled) that triggers `restorePurchases()`, submits recovered transactions to the backend, refreshes student entitlements, and displays clear status feedback (*restored*, *already available*, or *none found*).
- **Entitlement & safety guarantees**: Prevent duplicate Orders/access, avoid extending expired fixed-duration subscriptions, reject transactions belonging to another Testpress student account without deadlocking StoreKit, and leave Android and web flows unchanged.
- **Automated tests**: Add unit and widget tests covering startup unfinished-transaction recovery, duplicate/expired/foreign transaction handling, empty restores, and Settings UI states.

## Capabilities

### New Capabilities
- `apple-iap-recovery-restore`: App-startup unfinished StoreKit transaction recovery and user-initiated **Restore Purchases** in Cortex iOS Settings.

### Modified Capabilities
- None. Existing web, Android, and standard iOS purchase flows remain intact.

## Out of Scope
- Backend refund/revocation webhook handling.
- Automated institute payout or Apple commission reconciliation.

## Impact
- **`packages/core`**: Restore/recovery API endpoint & DTO contract on `DataSource` / `HttpDataSource` / `MockDataSource`, plus shared Apple IAP recovery/restore controller.
- **`packages/profile`**: **Restore Purchases** UI and state feedback in `AppSettingsScreen`.
- **`packages/testpress` / `app`**: App-startup recovery listener wiring for authenticated iOS sessions and entitlement refresh on recovery.
- **`packages/courses`**: Remove the temporary foreign-transaction QA helper from `AppleIapPurchaseController` once handled by shared recovery.
- **Android & Web**: Unchanged.
