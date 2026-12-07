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

