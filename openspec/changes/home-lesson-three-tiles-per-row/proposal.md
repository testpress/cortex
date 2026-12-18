## Why

Home screen lesson thumbnail sections (`Resume Learning`, `What's New`, and `Recently Completed`) currently use `AppCarousel` with `viewportFraction: 0.45`, displaying ~2 thumbnail tiles per row with asymmetric horizontal padding. For Brilliant Pala and all Home screen users, displaying 3 thumbnail tiles per row improves content density and discoverability while requiring consistent card heights, symmetric horizontal insets, and overflow-safe text/badge layout across compact phones, tablets, and scaled system fonts.

## What Changes

- Update `LessonCardsSectionWidget` in `packages/testpress/lib/screens/dashboard/widgets/lesson_cards_section.dart`, `_DashboardProductsSection` in `packages/testpress/lib/screens/dashboard/paid_active_home_screen.dart` (Popular Courses and Recently Added), and `TopLearnersSection` in `packages/courses/lib/widgets/top_learners_section.dart` to render 3 tiles per row using a shared `HorizontalThreeTileRow` primitive in `packages/core/lib/widgets/horizontal_three_tile_row.dart`.
- Update `ProductCard` (`packages/courses/lib/widgets/store/product_card.dart`) with a `compact` mode for 3-column Home rows (`design.spacing.sm` padding, 2-line title clamp) while preserving existing 2-column Store grid behavior.
- Update `TopLearnersSection` (`_SectionHeader`, `_LearnersCarousel`, `_LearnerCard`, `_LeaderboardCard`) to align with `design.spacing.lg` outer insets, scale avatar/badge geometry cleanly for 3-column widths, and compute text-scaled card height dynamically.
- Update `LessonCardWidget` in `packages/testpress/lib/screens/dashboard/widgets/lesson_cards_section.dart` for 3-column tile widths:
  - Consistent `16:9` thumbnail aspect ratio (`BoxFit.cover`), consistent internal padding (`design.spacing.sm`), and unified fallback thumbnail for both `null`/empty `coverImage` and image load errors.
  - Safe badge positioning (`Positioned` with `AlignmentDirectional.topEnd` / `bottomEnd` and `maxLines: 1`, `TextOverflow.ellipsis`) so progress and duration badges do not clip or overflow on narrow cards or under font scaling.
  - Title (`maxLines: 2`), chapter subtitle (`maxLines: 1`), and resume duration caption (`maxLines: 1`) with `TextOverflow.ellipsis`, plus `Spacer()` before the progress bar so single-line and multi-line cards in a row share identical card height and bottom-aligned progress bars.
  - Dynamic content height calculation using `MediaQuery.textScalerOf(context)` per text style so cards never overflow at any text scale factor, and skeleton tiles match loaded tile count (3) and exact dimensions.
- Add comprehensive widget tests in `packages/testpress/test/screens/dashboard/lesson_cards_section_test.dart` covering 3-tiles-per-row geometry, compact/tablet/split-screen widths, text scaling, empty/partial/multiple/non-multiple item counts, missing thumbnails, long unbreakable titles, RTL, and skeleton parity.

## Capabilities

### Modified Capabilities
- `lms-home-paid-active`: Display 3 lesson thumbnail tiles per row across `Resume Learning`, `What's New`, and `Recently Completed` with symmetric horizontal insets, uniform card heights, and overflow-safe typography/badges.

## Impact

- `packages/testpress/lib/screens/dashboard/widgets/lesson_cards_section.dart`: Layout, sizing, and card overflow hardening for the three Home screen lesson sections.
- `packages/testpress/test/screens/dashboard/lesson_cards_section_test.dart`: New widget test suite covering layout, responsiveness, accessibility scaling, and edge cases.
