## ADDED Requirements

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
