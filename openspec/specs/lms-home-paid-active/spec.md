# Specs: LMS Paid Active User Home Screen (`lms-home-paid-active`)

## Purpose
This specification documents the requirements and specific design rules for the Paid Active User Home Screen (`PaidActiveHomeScreen`), which serves as the primary dashboard for enrolled students in the LMS.
## Requirements
### Requirement: Today's Schedule Smart Grouping
The system SHALL group the user's daily schedule into contextual sections within the `TodaySnapshot` component.

#### Scenario: Live class takes precedence in "Now & Next"
- **WHEN** there is a class with status `live`
- **THEN** it MUST be shown first in the "Now & Next" section with a distinctive "LIVE" badge

#### Scenario: Upcoming classes are separated from immediate next
- **WHEN** there are multiple upcoming classes
- **THEN** only the first one appears in "Now & Next", while the others appear in the "Later Today" section

#### Scenario: Gated accessibility
- **GIVEN** the client configuration has `showTodaySchedule` set to `false`
- **WHEN** the `PaidActiveHomeScreen` is rendered
- **THEN** the `TodaySnapshot` section MUST be hidden from the UI
- **AND** any associated data fetching for this section SHOULD be bypassed

---

### Requirement: Visual Status Indicators
All carousel items MUST display icons and status tags that match their content type and current state.

#### Scenario: Assignment progress visualization
- **WHEN** an assignment has a `progress` value
- **THEN** the system MUST display a 4-segmented progress bar
- **AND** segments MUST be color-coded (Red for overdue, Amber for pending, Slate for empty)

---

### Requirement: Learning Momentum Visualization
The system SHALL provide a visual summary of the user's weekly study activity.

#### Scenario: Intensity-based color mapping
- **WHEN** a day in the 7-day strip is rendered
- **THEN** its color MUST reflect the minutes studied using a linear interpolation of the `primary` color
- **AND** 0 mins MUST use the `surfaceVariant` color token

#### Scenario: Streak reinforcement
- **WHEN** the user has a study streak of 2 days or more
- **THEN** the system MUST display the "Flame" icon and streak count in the `StudyMomentum` card
- **AND** the label MUST be localized using `streakMomentumLabel(count)`

#### Scenario: Semantic subject insights
- **WHEN** strongest or weak subject cards are rendered
- **THEN** they MUST use `SubjectColors` from `design.subjectPalette`
- **AND** "Strongest" MUST use Emerald (Index 2) and "Need Focus" MUST use Amber (Index 6)

---

### Requirement: Fast-tracked Actions
The system SHALL provide a `ContextualHeroCard` and `QuickAccess` grid for friction-free navigation.

#### Scenario: Contextual action for live class
- **WHEN** a class is currently `live`
- **THEN** the `ContextualHeroCard` MUST display "Join Live Class" as its primary CTA

#### Scenario: Adaptive shortcut colors
- **WHEN** items in the `QuickAccessGrid` are rendered
- **THEN** background and icon colors MUST be resolved from `design.shortcutPalette.atIndex(index)`

#### Scenario: Gated Quick Access
- **GIVEN** the client configuration has `showQuickAccess` set to `false`
- **WHEN** the `PaidActiveHomeScreen` is rendered
- **THEN** the `QuickAccessGrid` MUST NOT be visible

#### Scenario: Gated Contextual Hero
- **GIVEN** the client configuration has `showContextualHero` set to `false`
- **WHEN** the `PaidActiveHomeScreen` is rendered
- **THEN** the `ContextualHeroCard` MUST NOT be displayed

---

### Requirement: Top App Bar & Navigation Access
The system SHALL provide a persistent top app bar (DashboardHeader) with access to global navigation options, including the navigation drawer.

#### Scenario: Hamburger Menu Placeholder
- **WHEN** the `DashboardHeader` is rendered
- **THEN** it MUST include a hamburger menu icon (`Icons.menu_rounded`)
- **AND** the actual menu sidebar functionality is deferred to a separate/future spec change.

#### Scenario: Daily Questions Drawer Item
- **GIVEN** `instituteSettings.qotdEnabled` is `true`
- **WHEN** the `DashboardDrawer` is rendered
- **THEN** it MUST include a "Daily Questions" item with a calendar icon
- **AND** tapping it MUST route the user to the `/qotd` screen.

### Requirement: Offline-First Scaffold Architecture
The system SHALL organize data models and UI state following an offline-first repository pattern utilizing Riverpod providers.

#### Scenario: Mock Provider Usage
- **WHEN** the `TodaySnapshot` and `StudyMomentum` components render
- **THEN** they MUST strictly read data from Riverpod mock providers (`todayClassesProvider`, `studyMomentumProvider`) to prepare the UI for the future Drift DB offline-first data layer (completed in `lms-data-layer`).

#### Scenario: Localization implementation
- **WHEN** rendering dynamic text components (headers, captions, badges)
- **THEN** they MUST use `L10n.of(context)` for all user-facing strings to support internationalization.

#### Scenario: Temporary Hardcoded Data Models
- **WHEN** reading `PromotionalBanners` and `QuickAccessGrid`
- **THEN** these components rely on mock data objects but use dynamic UI rendering logic, awaiting the full database integration.
- **BUT** for `HeroBannerCarousel`, the Learners section, and the **"What's New" section**, the system MUST now fetch live data from the backend/database cache.

#### Scenario: Single Learners Provider
- **WHEN** the Learners section renders
- **THEN** it MUST consume data from the single `learnersProvider`
- **AND** the UI component itself MUST partition the single list into the top 3 (podium) and the remaining list (ranks 4-10) without requiring separate backend or provider calls.

#### Scenario: What's New Feed Connectivity
- **WHEN** the "What's New" section renders on the home screen
- **THEN** it MUST consume data from the `whatsNewLessonsProvider`
- **AND** it MUST reflect real lesson metadata (Title, Chapter Name, Content Type) instead of hardcoded mock data.

### Requirement: Pixel-Perfect Component Spacing and Backgrounds
The system SHALL replicate exact component spacing without leaving empty gaps when section widgets are empty.

#### Scenario: Native self-contained component margins without external spacers
- **WHEN** section components (`TopCarouselSectionWidget`, `ContextualHeroSectionWidget`, `TodayScheduleSectionWidget`) are rendered
- **THEN** they MUST contain their own bottom margin/padding internally when content is present
- **AND** external `SizedBox` height widgets MUST NOT be placed between section roots in `_HomeLayout`
- **AND** when a section component contains no data (e.g. no banners or live classes), it MUST evaluate to `SizedBox.shrink()` with `0px` vertical margin/height.

### Requirement: Granular Iconography and Visuals
The system SHALL match exact iconography and visual masking definitions.

#### Scenario: Avatar Masking
- **WHEN** circular Learner avatars are rendered in the `TopLearnersSection`
- **THEN** they MUST use `DecorationImage` injected into a `BoxDecoration` to clip correctly, rather than a raw `Image.network` widget.

#### Scenario: "Ask Doubt" Icon
- **WHEN** the "Ask Doubt" shortcut is listed in the `QuickAccessGrid`
- **THEN** it MUST use `Icons.live_help_outlined` to accurately simulate the `MessageCircleQuestion` bubble visual from Figma.

#### Scenario: Specific Divider Tones
- **WHEN** rendering the horizontal dividers in the `StudyMomentumGrid` learning stats
- **THEN** the dividers MUST use `#E2E8F0` (`slate-200`) in light mode and `#1F2937` (`slate-800`) in dark mode explicitly to enhance contrast visibility.

---

### Requirement: Domain-Specific Layout Behavior
The system SHALL use a single, unified widget order for the dashboard scroll body, regardless of whether a banner logo is configured.

#### Scenario: Sticky branding for specialized institutes
- **GIVEN** a client configuration with an active institute banner (e.g., Brilliant)
- **WHEN** the user scrolls the home screen
- **THEN** the `InstituteBanner` MUST remain fixed (sticky) at the top
- **AND** the `DashboardHeader` MUST scroll with the content
- **BUT** for standard clients without a banner, the `DashboardHeader` MUST remain fixed at the top

#### Scenario: Unified widget order for all clients
- **WHEN** the dashboard scroll body is rendered for any client
- **THEN** the widget order MUST follow this fixed sequence:
  1. Contextual Hero Card (if `showContextualHero` is `true`)
  2. Today's Schedule (if `showTodaySchedule` is `true`)
  3. Lesson Cards Section
  4. Updates & Announcements
  5. Study Momentum
  6. Top Learners
  7. Quick Access Grid (if `showQuickAccess` is `true`)
- **AND** this order MUST NOT be forked or altered based on the presence of a banner logo or any client URL string

#### Scenario: Study Momentum shown for all clients
- **WHEN** the dashboard scroll body is rendered
- **THEN** the `StudyMomentumGrid` MUST be included in the widget list for all clients
- **AND** if the server returns no momentum data, the widget MUST self-hide (return `SizedBox.shrink()`)
- **AND** the `isBrilliantPala` URL string check MUST NOT be used to conditionally hide this section

### Requirement: Smooth Loading Experience (Skeletonization)
The home screen SHALL provide a smooth, flicker-free loading experience by utilizing structural skeletons while data is being fetched.

#### Scenario: Home screen initial load with skeletons
- **WHEN** the `PaidActiveHomeScreen` is first rendered and data providers are in a loading or empty state
- **THEN** the screen MUST display `Skeletonizer` placeholders for the `HeroBannerCarousel`, `LessonCardsSection`, and `TopLearnersSection`
- **AND** the screen MUST remain scrollable to allow users to explore the layout structure immediately

### Requirement: Hero Banner Interaction
The system SHALL pause the hero banner auto-play timer while the user is actively interacting with the carousel.

#### Scenario: User touches the hero banner
- **WHEN** the user presses down on the hero banner
- **THEN** the auto-play timer MUST pause
- **AND** it MUST resume only when the user releases or cancels the touch

### Requirement: Smooth Horizontal Scrolling
The system SHALL provide smooth, continuous scrolling for horizontal carousels (e.g., `AppCarousel`) without forcing step-by-step page snapping.

#### Scenario: User scrolls horizontal list
- **WHEN** the user swipes horizontally on a lesson cards section or any `AppCarousel`
- **THEN** the list MUST scroll smoothly and continuously
- **AND** it MUST NOT snap forcefully to page boundaries

### Requirement: Dynamic Header Title
The system SHALL display the actual institute name as the dashboard header title when no banner logo is configured.

#### Scenario: Institute name available
- **WHEN** `isBannerPresent` is `false`
- **AND** `InstituteSettings.current?.name` is non-empty
- **THEN** the `DashboardHeader` title MUST display the institute name from `InstituteSettings`

#### Scenario: Institute name unavailable
- **WHEN** `isBannerPresent` is `false`
- **AND** `InstituteSettings.current` is `null` or `name` is empty
- **THEN** the `DashboardHeader` title MUST fall back to the localized `homeHeaderTitle` string

### Requirement: Unified Semantic Typography
The system SHALL resolve all text elements on the dashboard home screen components primarily through semantic `AppText` constructors to enforce typographic consistency.

#### Scenario: Dashboard text components rendering
- **WHEN** rendering category section headers, card titles, chapter subtitles, metadata captions, or progress badges on the home screen
- **THEN** they MUST be built using the respective `AppText` semantic constructor (e.g., `AppText.title`, `AppText.cardTitle`, `AppText.cardSubtitle`, `AppText.cardCaption`, `AppText.labelSmall`)
- **AND** they MUST NOT use raw `Text` widgets with manual style configurations.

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

#### Scenario: Three tiles per row with symmetric horizontal insets
- **WHEN** `LessonCardsSectionWidget` renders `Resume Learning`, `What's New`, or `Recently Completed` with 3 or more items
- **THEN** 3 tiles MUST fit within the available row width with symmetric leading and trailing horizontal padding (`design.spacing.lg`) and uniform inter-tile spacing (`design.spacing.sm`)
- **AND** additional items beyond 3 MUST remain horizontally scrollable.

#### Scenario: Consistent card geometry and height parity
- **WHEN** cards in a row have varying title lengths (single-line vs. multi-line), optional chapter subtitles, or missing thumbnails
- **THEN** all cards in that row MUST render with identical width, identical height, identical internal padding, and a `16:9` thumbnail aspect ratio.

#### Scenario: Overflow-safe typography and badges under compact widths and text scaling
- **WHEN** the section is rendered on compact viewports (e.g., 320px width) or with elevated system text scaling
- **THEN** lesson titles MUST clamp to at most 2 lines with ellipsis, chapter subtitles and duration captions MUST clamp to 1 line with ellipsis, overlay badges MUST not overflow thumbnail bounds, and card content MUST NOT cause bottom overflow errors.

#### Scenario: Partial rows, empty sections, and skeleton parity
- **WHEN** a section has 0 items and is not loading
- **THEN** the section MUST collapse to `SizedBox.shrink()`
- **WHEN** a section has 1 or 2 items
- **THEN** it MUST render those items at the same 3-column tile width without stretching
- **WHEN** a section is in its initial skeleton loading state
- **THEN** it MUST render 3 skeleton tiles matching the exact width and height of loaded tiles.

