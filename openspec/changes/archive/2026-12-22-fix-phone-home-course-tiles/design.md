## Context

PR #477 introduced `HorizontalThreeTileRow` and switched `LessonCardsSectionWidget`, `DashboardProductsSection`, and `TopLearnersSection` unconditionally to 3 tiles per row. On phones (`< 600dp`), 3 tiles per row leaves ~104–112dp per card, making titles, badges, and avatars congested.

## Goals / Non-Goals

- **Goals:**
  - Preserve 3 tiles per row on tablets/iPads and unfolded foldables (`DeviceOrientationHelper.isTablet(size)` and `availableWidth >= design.layout.tabletBreakpoint`).
  - Restore the prior ~2-tile phone layout on phones, folded foldables, and narrow split-screen windows.
  - Reuse `DeviceOrientationHelper` and `Design.of(context).layout.tabletBreakpoint` without inventing a new breakpoint system.
  - Keep WCAG 2.5.5 48×48dp `"View All"` touch targets, skeleton semantics exclusion, RTL support, and text-scale overflow safety across both phone and tablet layouts.
- **Non-Goals:**
  - Changing `AppCarousel`, `ProductCard` in the Store grid, or data layer providers.

## Decisions

1. **Shared Tablet Predicate (`ThreeTileRowMetrics.isTabletLayout`)**
   - Returns `DeviceOrientationHelper.isTablet(MediaQuery.sizeOf(context)) && availableWidth >= Design.of(context).layout.tabletBreakpoint`.
   - Checking both `MediaQuery.sizeOf(context).shortestSide >= 600` and `availableWidth >= 600` ensures:
     - Phones in portrait (`390×844`) or landscape (`852×393`) use the phone layout.
     - Tablets in split-screen (`375×1024`) fall back to the phone layout instead of cramping 3 tiles into 375dp.
     - Tablets in portrait (`768×1024`), landscape (`1024×768`), and unfolded foldables (`673×841`) use the 3-tile tablet layout.

2. **Per-Section Responsive Branching**
   - `LessonCardsSectionWidget`: `HorizontalThreeTileRow` + `LessonCardWidget(compact: true)` on tablet; `AppCarousel(viewportFraction: 0.45)` + `LessonCardWidget(compact: false)` on phone.
   - `DashboardProductsSection`: `HorizontalThreeTileRow` + `ProductCard(compact: true)` on tablet; `SingleChildScrollView` + `Row` (`cardWidth = math.max(0.0, (constraints.maxWidth * 0.45) - design.spacing.md)`) + `ProductCard(compact: false)` on phone.
   - `TopLearnersSection`: `HorizontalThreeTileRow` + `design.spacing.lg` header/leaderboard padding on tablet; `ListView.separated` (`cardWidth = math.max(160.0, availableWidthForCards / math.max(1, learners.length))`) + `design.spacing.md` header/leaderboard padding on phone, with text-scale-aware height (`>= 200.0`).
