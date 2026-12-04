# Proposal: Dashboard Popular & Recently Added Products

## Problem
Newly registered users with no enrolled courses or attempt history see an empty Home dashboard below the greeting when `resume_learning`, `whats_new`, and `completed_learning` are empty, even though `/api/v3/dashboard/` already returns `popular_products` and `recently_added_products`.

## Goal
Parse, persist, and display `popular_products` ("Popular Courses") and `recently_added_products` ("Recently Added") on `PaidActiveHomeScreen` using the existing `ProductCard` widget.

## Scope
- `packages/core`: Parse `popular_products` and `recently_added_products` in `DashboardResponseDto`, persist both sections in Drift (`DashboardProductsTable`), stream them from `DashboardRepository`, add `AppConfig` feature flags (defaulting to `true`), and add localization strings.
- `packages/courses`: Expose `popularProductsProvider` and `recentlyAddedProductsProvider` and export `ProductCard`.
- `packages/testpress`: Render both horizontal carousels on `PaidActiveHomeScreen` matching the existing dashboard card width.
