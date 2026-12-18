## Context

`LessonCardsSectionWidget` renders the three Home screen lesson sections (`Resume Learning`, `What's New`, `Recently Completed`) inside `PaidActiveHomeScreen`. Previously, `_buildCarouselSection` used `AppCarousel(viewportFraction: 0.45, padEnds: false, itemPadding: EdgeInsets.only(left: design.spacing.md))`, which showed ~2.2 cards per row, left 0px trailing padding on the right edge, and used fixed base heights (`80.0` / `50.0`) that could clip or overflow on narrower cards or scaled text.

## Goals / Non-Goals

- **Goals:**
  - Display 3 full thumbnail tiles per row across `Resume Learning`, `What's New`, and `Recently Completed` on all supported form factors (compact phones, standard phones, foldables, tablets, split-screen, portrait and landscape).
  - Maintain symmetric horizontal insets (`design.spacing.lg` on leading and trailing ends, matching section headers) and consistent inter-tile gaps (`design.spacing.sm`).
  - Guarantee identical card heights, `16:9` thumbnail aspect ratios, and consistent internal padding across all cards in a row.
  - Prevent text overflow, badge collision, or bottom clipping under large system text scaling, ultra-long unbreakable titles, missing thumbnails, and RTL layouts.
  - Ensure skeleton loading tiles (3 tiles per visible section) match loaded tile dimensions.
- **Non-Goals:**
  - Changing `AppCarousel` in `packages/core` (used by banners and today's snapshot).
  - Modifying `DashboardLessonsListScreen` ("View All" list view) or data layer repositories/providers.

## Decisions

1. **Horizontal `ListView.separated` instead of `AppCarousel` (`PageView`)**
   - `PageView` with `padEnds: false` and `viewportFraction` lays out every page at `viewportFraction * width` from `x = 0`, making symmetric outer insets (`design.spacing.lg` on both edges) and exact 3-tile viewport fitting impossible without asymmetric trailing clipping.
   - `ListView.separated` with `scrollDirection: Axis.horizontal`, `physics: const BouncingScrollPhysics()`, `padding: EdgeInsets.symmetric(horizontal: design.spacing.lg)`, and `separatorBuilder` of `design.spacing.sm` gives exact symmetric insets, RTL-aware scrolling, lazy virtualization, and immediate recalculation on rotation/resize inside `LayoutBuilder`.
   - Wrapped with `AppSemantics.scrollableList(itemCount: ..., label: title)` for screen reader accessibility.

2. **Responsive Tile Width & Dynamic Text-Scaled Height**
   - `tileWidth = math.max(0.0, (constraints.maxWidth - (horizontalPadding * 2) - (tileSpacing * 2)) / 3)` ensures 3 tiles + 2 gaps + 2 outer insets fit the available width cleanly across 320px–1024px+ viewports without negative sizes.
   - Content height is computed from fixed vertical chrome (padding, gaps, progress bar, safety buffer) plus `textScaler.scale(...)` applied to `cardTitle` (2 lines), `cardSubtitle` (1 line), and `cardCaption` (1 line when `showMetadata` is true), clamped to at least scale `1.0` so cards never clip at `0.85` or `>= 1.0` text scales.

3. **Card Overflow & Visual Parity Hardening**
   - `LessonCardWidget` uses uniform `EdgeInsets.all(design.spacing.sm)` padding across all three sections.
   - `lesson.title` uses `maxLines: 2` with `TextOverflow.ellipsis`; `chapterTitle` and resume duration caption use `maxLines: 1` with `TextOverflow.ellipsis`.
   - `Spacer()` (with a minimum `SizedBox(height: design.spacing.xs)`) keeps the progress bar bottom-aligned across cards even when `chapterTitle` or `remainingDuration` is absent.
   - Overlay badges use `Positioned` constrained to both left and right edges with `Align(alignment: AlignmentDirectional.topEnd / bottomEnd)` and `maxLines: 1, overflow: TextOverflow.ellipsis` to prevent overflow on narrow cards or large text scales.
   - Missing/null/empty `coverImage` and `CachedNetworkImage.errorWidget` share a single fallback placeholder helper.
