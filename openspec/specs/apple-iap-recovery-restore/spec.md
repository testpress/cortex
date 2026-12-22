# apple-iap-recovery-restore Specification

## Purpose
TBD - created by archiving change add-apple-iap-recovery-restore. Update Purpose after archive.
## Requirements
### Requirement: App-Startup Unfinished Transaction Recovery
When an authenticated student launches Cortex on iOS while Apple IAP is enabled, the app SHALL listen to StoreKit's `purchaseStream`, resubmit any unfinished `purchased` or `restored` transactions to the backend for verification/recovery, finish verified transactions via `completePurchase`, and refresh student entitlements.

#### Scenario: Unfinished transaction is recovered on app restart
- **WHEN** Cortex restarts on iOS for an authenticated student with Apple IAP enabled and StoreKit emits an unfinished `PurchaseStatus.purchased` or `PurchaseStatus.restored` transaction
- **THEN** the recovery controller SHALL submit the transaction to the backend recovery endpoint, call `completePurchase` after verification succeeds, and refresh course/store entitlements

#### Scenario: Foreign-account transaction does not grant access or deadlock StoreKit
- **WHEN** StoreKit emits an unfinished transaction that `RestoreAppleIAPView` reports as rejected (`failed_count > 0` / `rejectedCount > 0` in the HTTP 200 response)
- **THEN** the app SHALL NOT grant course access, SHALL safely finish the local StoreKit transaction so subsequent purchases for the current student are not deadlocked, and SHALL surface a clear non-crashing state when triggered interactively

#### Scenario: Temporary verification failure leaves transaction retryable
- **WHEN** backend recovery fails due to a transient network or server error
- **THEN** the app SHALL NOT call `completePurchase`, allowing StoreKit to re-deliver the transaction on the next launch or restore attempt

### Requirement: Restore Purchases in iOS Settings
`AppSettingsScreen` SHALL display a **Restore Purchases** action on iOS when Apple IAP is enabled, trigger StoreKit restoration, submit returned transactions for backend verification/recovery, refresh entitlements, and display clear restoration outcomes.

#### Scenario: Restore Purchases visibility is gated to iOS with Apple IAP enabled
- **WHEN** `AppSettingsScreen` renders on iOS with `appleIapEnabled` set to `true`
- **THEN** it SHALL display the **Restore Purchases** option, whereas on Android, web, or when `appleIapEnabled` is `false` it SHALL hide the option

#### Scenario: Successful restoration unlocks missing purchases without duplicates
- **WHEN** a student taps **Restore Purchases** and StoreKit emits one or more restorable transactions
- **THEN** the app SHALL submit them to the backend recovery endpoint, call `completePurchase`, refresh student entitlements, and display a clear confirmation message indicating purchases were restored or are already active

#### Scenario: Empty restore shows clear feedback
- **WHEN** a student taps **Restore Purchases** and StoreKit emits no recoverable transactions
- **THEN** the app SHALL clear the loading state and inform the student that no recoverable purchases were found

#### Scenario: Existing entitlements on new device or reinstall require no manual restore
- **WHEN** a student logs in on a new device or after reinstalling Cortex with existing valid Testpress entitlements
- **THEN** the backend entitlement APIs SHALL continue showing **Start Learning** automatically without requiring **Restore Purchases**

