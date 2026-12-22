## Why

PR #477 updated all Home screen lesson, product, and top-learner carousels to a 3-tiles-per-row layout across all screen sizes. While 3 tiles per row works well on tablets/iPads, it makes phones and narrow viewports look cramped. We need to keep the 3-tiles-per-row layout on tablets/iPads while restoring the less-congested previous phone layout on phones and narrow viewports.

## What Changes

- Add `ThreeTileRowMetrics.isTabletLayout(BuildContext context, double availableWidth)` in `packages/core/lib/widgets/horizontal_three_tile_row.dart` using `DeviceOrientationHelper.isTablet(MediaQuery.sizeOf(context))` and `Design.of(context).layout.tabletBreakpoint` (`600.0`).
- Update `LessonCardsSectionWidget` and `LessonCardWidget` (`packages/testpress/lib/screens/dashboard/widgets/lesson_cards_section.dart`) to render the 3-tile `HorizontalThreeTileRow` + compact card layout on tablets and restore the `AppCarousel(viewportFraction: 0.45)` phone layout on phones/narrow viewports, keeping skeleton semantics exclusion and 48×48dp `"View All"` touch targets.
- Update `DashboardProductsSection` (`packages/testpress/lib/screens/dashboard/paid_active_home_screen.dart`) to render `HorizontalThreeTileRow` + `ProductCard(compact: true)` on tablets and restore the `constraints.maxWidth * 0.45 - design.spacing.md` horizontal `Row` + `ProductCard(compact: false)` on phones/narrow viewports.
- Update `TopLearnersSection` (`packages/courses/lib/widgets/top_learners_section.dart`) to render `HorizontalThreeTileRow` with `design.spacing.lg` alignment on tablets and restore the `math.max(160.0, ...)` `ListView.separated` with `design.spacing.md` alignment and text-scale-safe height on phones/narrow viewports.
- Update widget tests in `packages/testpress/test/screens/dashboard/` and `packages/courses/test/widgets/` to verify both phone and tablet layouts, split-screen/orientation edge cases, text scaling, and skeleton parity.

## Capabilities

### Modified Capabilities
- `lms-home-paid-active`: Render 3 tiles per row on tablets/iPads (`>= 600dp` shortest side and available width) and restore the prior ~2-tile phone layout on phones and narrow viewports across all Home sections.

## Impact

- `packages/core/lib/widgets/horizontal_three_tile_row.dart`: Add `isTabletLayout` helper reusing `DeviceOrientationHelper` and `DesignLayout.tabletBreakpoint`.
- `packages/testpress/lib/screens/dashboard/widgets/lesson_cards_section.dart`: Responsive phone vs. tablet layout.
- `packages/testpress/lib/screens/dashboard/paid_active_home_screen.dart`: Responsive phone vs. tablet layout for Popular Courses & Recently Added.
- `packages/courses/lib/widgets/top_learners_section.dart`: Responsive phone vs. tablet layout for Top Learners.
- `packages/testpress/test/screens/dashboard/` & `packages/courses/test/widgets/`: Updated widget tests.
