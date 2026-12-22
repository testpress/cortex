## 1. OpenSpec & Architecture Verification
- [x] 1.1 Create OpenSpec change artifacts (`proposal.md`, `design.md`, `tasks.md`, `specs/lms-home-paid-active/spec.md`).
- [x] 1.2 Verify `LessonCardsSectionWidget` and `LessonCardWidget` boundaries against `packages/core/docs/ai_context.md` and `.github/workflows/pr-review.yml`.

## 2. Layout & Card Implementation
- [x] 2.1 Update `LessonCardsSectionWidget._buildCarouselSection` in `packages/testpress/lib/screens/dashboard/widgets/lesson_cards_section.dart` to compute 3-tile width with symmetric `design.spacing.lg` horizontal padding and `design.spacing.sm` tile gap, using `ListView.separated` wrapped in `AppSemantics.scrollableList`.
- [x] 2.2 Update height calculation in `LessonCardsSectionWidget` to account for `MediaQuery.textScalerOf(context)`, 2-line title, 1-line subtitle, optional resume metadata/progress bar, and shadow margin without clipping.
- [x] 2.3 Update `LessonCardWidget` for consistent internal padding (`design.spacing.sm`), 2-line title truncation, 1-line subtitle/caption truncation, bottom-aligned progress bar, overflow-safe directional badges, and shared fallback thumbnail for null/error images.

## 3. Tests & Review
- [x] 3.1 Add focused widget tests in `packages/testpress/test/screens/dashboard/lesson_cards_section_test.dart` covering 3 tiles per row, compact/tablet/split-screen widths, text scaling, empty/partial/multiple/non-multiple counts, missing thumbnails, long titles, RTL, and skeleton parity.
## 4. Follow-Up: Popular Courses, Recently Added & Top Learners Consistency
- [x] 4.1 Extract shared `HorizontalThreeTileRow` and `ThreeTileRowMetrics` in `packages/core/lib/widgets/horizontal_three_tile_row.dart` (exported via `core.dart`) and reuse in `LessonCardsSectionWidget`.
- [x] 4.2 Update `ProductCard` (`compact` option) and `_DashboardProductsSection` (Popular Courses & Recently Added) to use `HorizontalThreeTileRow`, uniform card heights, 2-line title truncation, and 3-tile skeleton parity.
- [x] 4.3 Update `TopLearnersSection` (`_SectionHeader`, `_LearnersCarousel`, `_LearnerCard`, `_LeaderboardCard`) to use `HorizontalThreeTileRow`, `design.spacing.lg` horizontal alignment, responsive 3-column avatar/badge sizing, and text-scaled card height.
- [x] 4.4 Add widget tests for Popular Courses, Recently Added, and Top Learners 3-tile consistency and edge cases, then perform code review and inspect final `git diff`.
