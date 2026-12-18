# ADR 0010: Apple IAP Startup Recovery & Restore Architecture

## Context
Building on [ADR 0009](./0009-apple-iap-integration.md) (which placed `in_app_purchase` and `AppleIapService` in `packages/core` to avoid maintaining custom Swift StoreKit 2 `MethodChannel` bindings), `AppleIapPurchaseController` is `autoDispose` and scoped to a single product screen. Unfinished StoreKit transactions from a crashed, force-closed, or offline session still need to be recovered at app startup, and Settings (`packages/profile`) needs a **Restore Purchases** action without depending on `packages/courses`.

## Decision
- **Shared recovery controller and startup listener:** Place `AppleIapRecoveryController` in `packages/core` so both `packages/testpress` (startup) and `packages/profile` (`AppSettingsScreen`) can share it without cross-feature dependencies. Wire startup listening and entitlement refresh in a dedicated `appleIapRecoveryCoordinatorProvider` (`@Riverpod(keepAlive: true)`) in `packages/testpress` gated on authentication, iOS platform, and `appleIapEnabled`.
- **`restoredEpoch` invalidation:** `AppleIapRecoveryState` exposes an integer `restoredEpoch` incremented only when `restoreAppleIap` reports newly recovered purchases (`recovered_count > 0`). `appleIapRecoveryCoordinatorProvider` listens for `restoredEpoch` increments to run `StoreRepository.clearAll()`, invalidate `storeProductsProvider` and `storeCategoriesProvider`, and refresh `courseListProvider`, keeping `packages/core` decoupled from `packages/courses` providers.
- **Complete-all-after-success policy:** Once `POST /api/v3/orders/restore-apple-iap/` returns a non-throwing HTTP `200` response, all eligible transactions in the batch are finished via `completePurchase`—including transactions counted in `failed_count` (wrong-account/invalid) or `expired_count`—so StoreKit does not re-deliver permanently rejected or expired transactions on every launch. Per the backend contract (`testpress_python`), `failed_count` covers only permanent domain errors (`AppleIAPTransactionConflictError` / `AppleIAPError`), whereas transient/DB errors return `5xx` so Flutter leaves those transactions unfinished for StoreKit retry.

## Consequences
- **Benefit:** Unfinished transactions recover automatically on launch without coupling `packages/core` or `packages/profile` to `packages/courses`.
- **Benefit:** `restoredEpoch` provides a single monotonic signal to refresh store and course state across packages.
- **Tradeoff:** Rejected or expired transactions are finished on a `200` response and will not auto-retry on launch (users can still trigger **Restore Purchases** manually from Settings).
