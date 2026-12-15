## Context

Cortex iOS already supports initiating Apple In-App Purchases on `ProductDetailScreen` via `AppleIapService` (`packages/core`) and `AppleIapPurchaseController` (`packages/courses`). However, `AppleIapPurchaseController` is `autoDispose` and scoped to a single product screen, so unfinished StoreKit transactions from a crashed, force-closed, or offline session are not picked up when the app restarts. Additionally, `AppSettingsScreen` (`packages/profile`) does not yet expose a **Restore Purchases** action.

Because `packages/profile` depends on `packages/core` and not `packages/courses`, shared recovery state and API contracts belong in `packages/core`, while app-startup listener wiring lives in the app/shell layer (`packages/testpress`). On the backend, the existing `/api/v3/orders/{id}/verify-apple-iap/` endpoint requires an `order_id`, whereas startup recovery and **Restore Purchases** only have StoreKit's `signed_transaction_info` (JWS), requiring a dedicated restore/recovery endpoint contract (with `MockDataSource` support until the backend view exposing `apple_iap_recovery.py` is deployed).

## Goals / Non-Goals

**Goals:**
- Recover and finish unfinished StoreKit transactions automatically when an authenticated student launches Cortex iOS with Apple IAP enabled.
- Add a **Restore Purchases** option in `AppSettingsScreen` on iOS (gated by `appleIapEnabled`) with clear loading and outcome states (*restored*, *already available*, *none found*, *error*).
- Provide a clean `DataSource` / `HttpDataSource` / `MockDataSource` contract for orderless Apple IAP transaction recovery/restoration.
- Preserve existing Android and web behavior and prevent duplicate Orders, duplicate entitlements, or extension of expired fixed-duration subscriptions.

**Non-Goals:**
- Implementing backend refund/revocation webhook handling.
- Changing Android or web purchase or settings flows.

## Decisions

### 1. Shared Recovery Controller in `packages/core`
- **Decision**: Place `AppleIapRecoveryController` (and its `AppleIapRecoveryState`) in `packages/core`, using `AppleIapService` and `DataSource`. Implemented as a `StateNotifier` with a manual `StateNotifierProvider` rather than `@riverpod` codegen.
- **Rationale**: Both `packages/testpress` (app-startup listener) and `packages/profile` (`AppSettingsScreen` Restore Purchases) depend on `packages/core` without depending on `packages/courses`. Keeping it as a `StateNotifier` with constructor-injected dependencies (`iapService`, `dataSource`, `restoreTimeout`) also allows direct unit testing in `packages/core` without `ProviderContainer` boilerplate.

### 2. Orderless Restore Endpoint Contract with `MockDataSource` Support
- **Decision**: Add `restoreAppleIap(List<String> signedTransactions)` (or per-transaction `restoreAppleIapTransaction(String signedTransactionInfo)`) to `DataSource` / `HttpDataSource` targeting `POST /api/v3/orders/restore-apple-iap/`, returning a typed `AppleIapRestoreResultDto` (`restoredCount`, `alreadyActiveCount`, `expiredCount`, `rejectedCount`, `message`), with `MockDataSource` returning realistic responses.
- **Rationale**: Startup recovery and StoreKit restoration do not have an `order_id`. Defining a typed `DataSource` boundary lets Flutter implementation and tests proceed immediately and adapt cleanly if the backend endpoint path or response keys vary slightly.

### 3. Coordinated `purchaseStream` Handling vs. Active Purchase Flow
- **Decision**: Keep `AppleIapRecoveryController` active at the app level when authenticated on iOS (`appleIapEnabled == true`), and skip/ignore transactions currently owned by an active `AppleIapPurchaseController` purchase (or coordinate via `AppleIapService`) so startup recovery and interactive checkout never race on the same `PurchaseDetails`.
- **Rationale**: Prevents duplicate backend calls when a user taps Buy on `ProductDetailScreen` while the startup recovery listener is also subscribed to `purchaseStream`.

### 4. Empty-Restore Timeout & Sequential Batch Queueing
- **Decision**: When the user taps **Restore Purchases**, trigger `AppleIapService.restorePurchases(...)` and await StoreKit's `purchaseStream` emission with a bounded timeout (e.g., 3 seconds). Once StoreKit emits eligible transactions, await any in-flight `restoreAppleIap` backend verification without the 3-second cap. Queue concurrent `purchaseStream` batches and drain them sequentially so no emitted transactions are dropped.
- **Rationale**: `in_app_purchase_storekit` may complete `restorePurchases()` without emitting on `purchaseStream` when the Apple ID has no restorable items, so a bounded stream-emission timeout prevents an infinite spinner. Separating stream-emission timeout from backend HTTP duration prevents slow networks from prematurely reporting *"No recoverable purchases found."* while `restoreAppleIap` is still in flight.

### 5. `RestoreAppleIAPView` Contract & Durable Transaction Finishing
- **Decision**: Rely on the backend `RestoreAppleIAPView` (`POST /api/v3/orders/restore-apple-iap/`) HTTP `200` summary contract where per-transaction conflicts/wrong-account rejections are aggregated in `failed_count` (`rejectedCount`), rather than string-matching or expecting a separate `error_code` on thrown exceptions. On any non-throwing `restoreAppleIap` response, finish all `eligible` purchases in the batch via `completePurchase` (including transactions counted in `rejectedCount` or `expiredCount`).
- **Rationale**: In `testpress_python`, `_restore_single_apple_iap_transaction` catches `AppleIAPTransactionConflictError` and `AppleIAPError` per transaction and returns HTTP `200` with `failed_count` (`rejectedCount > 0`), while batch-level exceptions return HTTP `400` (`{"detail": ...}`) without `error_code`. Finishing all eligible purchases on a non-throwing `restoreAppleIap` response ensures StoreKit does not repeatedly re-deliver permanently expired or foreign-account transactions on every launch; only transient/batch errors (where `restoreAppleIap` throws) leave transactions unfinished for automatic retry.

## Risks / Trade-offs

- **[Risk] Backend restore endpoint not yet exposed on `testpress_python`**: PR 8 implemented `apple_iap_recovery.py` for webhooks but has not yet exposed a client-facing `/api/v3/orders/restore-apple-iap/` view.
  - *Mitigation*: Isolate the endpoint path and payload in `ApiEndpoints` and `HttpDataSource`, and test all Flutter states against `MockDataSource` and fake `AppleIapClient`.
- **[Risk] Concurrent `purchaseStream` listeners**: Both `AppleIapPurchaseController` and `AppleIapRecoveryController` listen to `purchaseStream`.
  - *Mitigation*: Track in-flight active product IDs or route stream events cleanly so active product purchases are verified by `AppleIapPurchaseController` while orphaned/restored transactions are handled by `AppleIapRecoveryController`.
