## MODIFIED Requirements

### Requirement: Home Screen Lesson Thumbnail Row Layout
The system SHALL display 3 tiles per row on tablets/iPads and restore the ~2-tile phone layout on phones and narrow viewports across `Resume Learning`, `What's New`, `Recently Completed`, `Popular Courses`, `Recently Added`, and `Top Learners`.

#### Scenario: Tablet 3-tiles-per-row layout
- **WHEN** the Home screen renders on a tablet or unfolded foldable (`DeviceOrientationHelper.isTablet(MediaQuery.sizeOf(context))` is `true` and available width `>= design.layout.tabletBreakpoint`)
- **THEN** each section MUST render 3 tiles per row with symmetric `design.spacing.lg` outer insets, `design.spacing.sm` inter-tile gaps, uniform card heights, and 3-tile skeleton parity.

#### Scenario: Phone and narrow viewport layout restoration
- **WHEN** the Home screen renders on a phone or narrow split-screen viewport (`shortestSide < 600` or available width `< 600`)
- **THEN** lesson sections MUST use `AppCarousel(viewportFraction: 0.45)` with `design.spacing.md` leading item padding
- **AND** Popular Courses and Recently Added MUST use the `constraints.maxWidth * 0.45 - design.spacing.md` horizontal `Row` with `ProductCard(compact: false)`
- **AND** Top Learners MUST use the `math.max(160.0, ...)` `ListView.separated` layout with `design.spacing.md` horizontal padding.
