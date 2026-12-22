# dashboard-products Specification

## Purpose
TBD - created by archiving change dashboard-popular-recent-products. Update Purpose after archive.
## Requirements
### Requirement: Dashboard API product parsing
`DashboardResponseDto.fromJson` SHALL parse `popular_products.products` into `popularProducts` and `recently_added_products.products` into `recentlyAddedProducts`, returning empty lists when either section is missing, null, or malformed.

#### Scenario: Parsing valid and missing product sections
- **WHEN** `/api/v3/dashboard/` returns `popular_products.products` or `recently_added_products.products`
- **THEN** `DashboardResponseDto.fromJson` SHALL map them into `popularProducts` and `recentlyAddedProducts`
- **AND** when either section is missing, null, or malformed, it SHALL default to an empty list.

### Requirement: Drift persistence
`DashboardRepository.refreshDashboard()` SHALL persist `popularProducts` and `recentlyAddedProducts` in `DashboardProductsTable` inside its Drift transaction and stream them from Drift via `watchPopularProducts()` and `watchRecentlyAddedProducts()`.

#### Scenario: Refreshing and watching dashboard products
- **WHEN** `DashboardRepository.refreshDashboard()` completes
- **THEN** `popularProducts` and `recentlyAddedProducts` SHALL be stored in `DashboardProductsTable` within the Drift transaction
- **AND** `watchPopularProducts()` and `watchRecentlyAddedProducts()` SHALL emit the persisted lists from Drift.

### Requirement: Home dashboard carousels
`PaidActiveHomeScreen` SHALL render "Popular Courses" and "Recently Added" horizontal carousels using `ProductCard` when their respective `AppConfig` flags are enabled and items (or initial loading skeleton) are present, collapsing to `SizedBox.shrink()` when empty.

#### Scenario: Rendering or collapsing dashboard product carousels
- **WHEN** `AppConfig.showPopularCoursesSection` or `AppConfig.showRecentlyAddedSection` is enabled and items are available
- **THEN** `PaidActiveHomeScreen` SHALL display the corresponding horizontal carousel using `ProductCard`
- **AND** when the flag is disabled or the section is empty, the section SHALL collapse to `SizedBox.shrink()`.

### Requirement: Dashboard Apple IAP filtering
`DashboardRepository.refreshDashboard` and `DataSource.getDashboard` SHALL accept `bool appleIap = false` and pass `?apple_iap=true` on `GET /api/v3/dashboard/` when `appleIap` is `true` (iOS with `appleIapEnabled` enabled), omitting the query parameter when `appleIap` is `false`.

#### Scenario: Dashboard refresh on iOS with Apple IAP enabled
- **WHEN** `dashboardBootstrap` or dashboard refresh runs on iOS with `instituteSettings.appleIapEnabled == true`
- **THEN** `refreshDashboard(appleIap: true)` SHALL call `getDashboard(appleIap: true)`
- **AND** `HttpDataSource.getDashboard` SHALL include `apple_iap=true` in the request query parameters.

#### Scenario: Dashboard refresh on Android or when Apple IAP is disabled
- **WHEN** `dashboardBootstrap` or dashboard refresh runs on Android or when `appleIapEnabled` is `false`
- **THEN** `refreshDashboard(appleIap: false)` SHALL call `getDashboard(appleIap: false)`
- **AND** `HttpDataSource.getDashboard` SHALL omit the `apple_iap` query parameter.

### Requirement: Dashboard product Apple IAP metadata persistence
`DashboardProductsTable` and `DashboardRepository` SHALL persist and restore `appleIapEnabled`, `appleProductId`, and `appleFormattedPrice` for cached dashboard products.

#### Scenario: Cached dashboard products preserve Apple IAP pricing metadata
- **WHEN** `DashboardRepository.refreshDashboard` saves `popularProducts` or `recentlyAddedProducts` containing `appleIapEnabled`, `appleProductId`, and `appleFormattedPrice`
- **THEN** `watchPopularProducts()` and `watchRecentlyAddedProducts()` SHALL emit `ProductDto` instances with those exact `appleIapEnabled`, `appleProductId`, and `appleFormattedPrice` values.

