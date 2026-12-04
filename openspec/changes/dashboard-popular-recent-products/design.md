# Design: Dashboard Popular & Recently Added Products

## Data Flow
1. **DTO (`DashboardResponseDto`)**:
   - Parse `popular_products.products` and `recently_added_products.products` using `ProductDto.fromJson`.
   - Default to `const []` and return empty lists when sections are missing or malformed.
2. **Persistence (`AppDatabase` + `DashboardRepository`)**:
   - Store both sections in `DashboardProductsTable` keyed by `{productId, sectionType}` (`DashboardProductSectionType.popular` and `recentlyAdded`), bumping `schemaVersion` to `3`.
   - `DashboardRepository.refreshDashboard()` wipes and inserts both sections inside the existing Drift transaction.
   - `watchPopularProducts()` and `watchRecentlyAddedProducts()` stream directly from Drift so offline cold starts and `hasCachedDashboard` stay consistent.
3. **UI (`PaidActiveHomeScreen`)**:
   - Gate sections with `AppConfig.showPopularCoursesSection` and `AppConfig.showRecentlyAddedSection` (both `true` by default).
   - Render `_DashboardProductsSection` with `ProductCard` at `(constraints.maxWidth * 0.45) - design.spacing.md` (clamped with `math.max(0.0, ...)`), matching the width of "What's New" cards, and collapse to `SizedBox.shrink()` when empty.
