# Spec: Dashboard Products Sections

## Requirements

### Requirement: Dashboard API product parsing
`DashboardResponseDto.fromJson` SHALL parse `popular_products.products` into `popularProducts` and `recently_added_products.products` into `recentlyAddedProducts`, returning empty lists when either section is missing, null, or malformed.

### Requirement: Drift persistence
`DashboardRepository.refreshDashboard()` SHALL persist `popularProducts` and `recentlyAddedProducts` in `DashboardProductsTable` inside its Drift transaction and stream them from Drift via `watchPopularProducts()` and `watchRecentlyAddedProducts()`.

### Requirement: Home dashboard carousels
`PaidActiveHomeScreen` SHALL render "Popular Courses" and "Recently Added" horizontal carousels using `ProductCard` when their respective `AppConfig` flags are enabled and items (or initial loading skeleton) are present, collapsing to `SizedBox.shrink()` when empty.
