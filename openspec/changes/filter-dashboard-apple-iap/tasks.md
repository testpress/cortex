## 1. Data Source, Schema & Repository (`packages/core`)

- [x] 1.1 Add `{bool appleIap = false}` to `DataSource.getDashboard`, `HttpDataSource.getDashboard` (sending `queryParameters: appleIap ? const {'apple_iap': 'true'} : null`), and `MockDataSource.getDashboard`.
- [x] 1.2 Add `{bool appleIap = false}` to `DashboardRepository.refreshDashboard` and forward it to `_dataSource.getDashboard(appleIap: appleIap)`.
- [x] 1.3 Regenerate Mockito mocks in `packages/core` via `dart run build_runner build --delete-conflicting-outputs`.
- [x] 1.4 Add `appleIapEnabled`, `appleProductId`, and `appleFormattedPrice` columns to `DashboardProductsTable`, bump `AppDatabase.schemaVersion` to `4` with an `onUpgrade` migration, and regenerate Drift code (`app_database.g.dart`).
- [x] 1.5 Map `appleIapEnabled`, `appleProductId`, and `appleFormattedPrice` in `DashboardRepository._toProductCompanions` and `_watchProductSection`.

## 2. Dashboard Callers (`packages/courses` & `packages/testpress`)

- [x] 2.1 Update `dashboardBootstrap` in `packages/courses/lib/providers/dashboard_providers.dart` to pass `appleIap: ref.watch(isAppleIapPlatformProvider) && (ref.watch(instituteSettingsProvider)?.appleIapEnabled ?? false)`.
- [x] 2.2 Update `dashboard_lessons_list_screen.dart` to pass the same `appleIap` flag when calling `repo.refreshDashboard`.

## 3. Tests & Verification

- [x] 3.1 Add unit tests verifying `DashboardRepository.refreshDashboard` forwards `appleIap` and `HttpDataSource.getDashboard` sends `?apple_iap=true` only when `appleIap == true`.
- [x] 3.2 Add unit tests verifying `DashboardRepository` persists and restores `appleIapEnabled`, `appleProductId`, and `appleFormattedPrice`.
- [x] 3.3 Run `flutter test` in `packages/core`, `packages/courses`, and `packages/testpress` and confirm all tests pass.
- [x] 3.4 Update `app_database_migration_test.dart` to compare `user_version` with `db.schemaVersion` instead of a hardcoded version, so schema bumps do not break it.
