## 1. Breakpoint & Shared Helper
- [x] 1.1 Add `ThreeTileRowMetrics.isTabletLayout(BuildContext context, double availableWidth)` in `packages/core/lib/widgets/horizontal_three_tile_row.dart` using `DeviceOrientationHelper.isTablet` and `design.layout.tabletBreakpoint`.

## 2. Responsive Phone vs. Tablet Home Sections
- [x] 2.1 Update `LessonCardsSectionWidget` and `LessonCardWidget` in `packages/testpress/lib/screens/dashboard/widgets/lesson_cards_section.dart` to use 3-tile layout on tablets and restore the `AppCarousel(viewportFraction: 0.45)` layout on phones.
- [x] 2.2 Update `DashboardProductsSection` in `packages/testpress/lib/screens/dashboard/paid_active_home_screen.dart` to use `HorizontalThreeTileRow` + `ProductCard(compact: true)` on tablets and restore the `0.45` horizontal `Row` + `ProductCard(compact: false)` on phones.
- [x] 2.3 Update `TopLearnersSection` in `packages/courses/lib/widgets/top_learners_section.dart` to use `HorizontalThreeTileRow` on tablets and restore the `160.0` min-width `ListView.separated` layout on phones.

## 3. Tests & Review
- [x] 3.1 Update widget tests in `lesson_cards_section_test.dart`, `home_products_section_test.dart`, and `top_learners_section_test.dart` for phone vs. tablet switching and edge cases.
- [x] 3.2 Run `flutter analyze`, `dart format --output=none --set-exit-if-changed`, independent code review, and final `git diff` inspection.
