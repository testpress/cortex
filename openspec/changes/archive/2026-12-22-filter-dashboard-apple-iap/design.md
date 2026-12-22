## Context

`GET /api/v3/products/` already receives `?apple_iap=true` when on iOS with `instituteSettings.appleIapEnabled == true` (via `StoreProducts`). `GET /api/v3/dashboard/` currently sends no `apple_iap` query parameter, causing non-IAP products with web pricing to appear in `popular_products` and `recently_added_products` on iOS.

## Goals / Non-Goals

- **Goals:**
  - Pass `apple_iap=true` on `GET /api/v3/dashboard/` when running on iOS with `appleIapEnabled == true`.
  - Keep Android, Web, and non-IAP institutes completely unchanged (no `apple_iap` query parameter sent).
- **Non-Goals:**
  - Persisting nested `prices` / `plans` tables in `DashboardProductsTable` (dashboard cards only need the top-level Apple IAP fields; the detail screen fetches full product details by slug).

## Decisions

1. **Optional `bool appleIap = false` parameter on `getDashboard` and `refreshDashboard`:**
   - Mirrors `DataSource.getProducts({..., bool appleIap = false})`.
   - `HttpDataSource.getDashboard({bool appleIap = false})` passes `queryParameters: appleIap ? const {'apple_iap': 'true'} : null`.
   - `DashboardRepository.refreshDashboard({bool appleIap = false})` forwards `appleIap` to `_dataSource.getDashboard(appleIap: appleIap)`.
2. **Centralized gate in callers:**
   - `dashboardBootstrap` (`packages/courses/lib/providers/dashboard_providers.dart`) reads/watches `isAppleIapPlatformProvider` and `instituteSettingsProvider` and passes `appleIap: isIos && (settings?.appleIapEnabled ?? false)`.
   - `dashboard_lessons_list_screen.dart` passes the same flag when refreshing the dashboard.

## Risks / Trade-offs

3. **Persist Apple IAP summary fields in `DashboardProductsTable`:**
   - Add `appleIapEnabled` (default `false`), `appleProductId` (nullable), and `appleFormattedPrice` (nullable) columns to `DashboardProductsTable` and bump `AppDatabase.schemaVersion` from `3` to `4` with an `onUpgrade` migration.
   - Map these fields in `DashboardRepository._toProductCompanions` and `DashboardRepository._watchProductSection` so `ProductCard` on the dashboard receives `appleIapEnabled` and `defaultAppleProductId` / `defaultAppleFormattedPrice`.
