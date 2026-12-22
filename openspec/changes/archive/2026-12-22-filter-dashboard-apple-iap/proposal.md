## Why

On iOS when Apple In-App Purchase (`appleIapEnabled`) is enabled, `GET /api/v3/dashboard/` currently does not pass `?apple_iap=true`, so the dashboard displays non-IAP products with web pricing that should not be shown on iOS. The backend (`testpress_python#13405`) now supports filtering `popular_products` and `recently_added_products` on `GET /api/v3/dashboard/` via `?apple_iap=true`.

## What Changes

- Add an optional `bool appleIap = false` parameter to `DataSource.getDashboard`, `HttpDataSource.getDashboard`, `MockDataSource.getDashboard`, and `DashboardRepository.refreshDashboard`.
- When `appleIap` is `true`, `HttpDataSource.getDashboard` sends `?apple_iap=true` on `GET /api/v3/dashboard/`; when `false` (Android, Web, or institutes with `appleIapEnabled == false`), no `apple_iap` query parameter is sent.
- Pass `appleIap` from `dashboardBootstrap` (`packages/courses/lib/providers/dashboard_providers.dart`) and `dashboard_lessons_list_screen.dart` using `isAppleIapPlatformProvider` and `instituteSettingsProvider?.appleIapEnabled`.
- Persist `appleIapEnabled`, `appleProductId`, and `appleFormattedPrice` in `DashboardProductsTable` (with a Drift schema migration to v4) and map them in `DashboardRepository` so dashboard `ProductCard`s display StoreKit/Apple IAP pricing instead of falling back to web prices.
- Regenerate `packages/core` Drift/Mockito generated files and update unit tests for `HttpDataSource` and `DashboardRepository`.

## Capabilities

### New Capabilities
- None

### Modified Capabilities
- `dashboard-products`: Dashboard product sync passes `?apple_iap=true` on iOS when `appleIapEnabled` is enabled so only Apple IAP-eligible products are fetched and cached.

## Impact

- `packages/core/lib/data/sources/data_source.dart`
- `packages/core/lib/data/sources/http_data_source.dart`
- `packages/core/lib/data/sources/mock_data_source.dart`
- `packages/core/lib/data/repositories/dashboard_repository.dart`
- `packages/courses/lib/providers/dashboard_providers.dart`
- `packages/testpress/lib/screens/dashboard/dashboard_lessons_list_screen.dart`
- `packages/core/test/` (`*.mocks.dart`, `dashboard_repository_test.dart`, `http_data_source_test.dart` if applicable)
