## Why

Syed's seasonal Christmas branch (PR `#497`) decorates the launcher icon, startup splash, and Home dashboard, while the primary navigation tabs (`Home`, `Study`, `Exams`, `Store`, `Profile`, etc.) remain undecorated. Iteration feedback confirmed that the active holly ornament and multi-color tap pops work well, whereas a Santa hat overlay, white top snow rim, and top fairy-light string on the pill bar do not fit cleanly. Additionally, adding an animated snowman Lottie graphic in the top-right corner of the Home greeting area enriches the dashboard without overlapping the header's Santa greeting or student details.

## What Changes

- Keep the optional `pillOverlayBuilder` callback on `AppTabBar` (`packages/core/lib/widgets/app_tab_bar.dart`) and add an optional `itemOverlayBuilder` callback on `AppNavigationRail` (`packages/core/lib/widgets/app_navigation_rail.dart`) so seasonal overlays align directly with both portrait pill tabs and landscape navigation rail items without duplicating layout math.
- Extend `packages/core/lib/widgets/app_drawer.dart` with an optional nullable `edgeOverlayBuilder` callback so `DashboardDrawer` can mount a non-interactive seasonal decoration anchored along the sidebar's right vertical border without adding dependencies to `packages/core`.
- Extend `packages/core/lib/widgets/app_search_bar.dart` with an optional `AppSearchBarDecoration` `InheritedWidget` (`rightOverlayBuilder`) so every `AppSearchBar` across the app (`Study`, `Store`, `Chapters`, `Custom Exam`, `Forum`, `Doubts` — leaving Home untouched since Home has no search bar) renders a non-interactive hanging ornament overlay on its right side without domain packages importing `testpress`.
- Extend `packages/testpress/lib/widgets/christmas_decorations.dart` (reusing `christmasDecorationsEnabled`, `_allowsMotion`, `Design.of(context).colors`, and shared `_drawSparkle`) with:
  - `ChristmasTabIcon`: overlays a crisp vector holly-leaves-and-berries ornament on the top-right corner of the active tab icon that plays a one-shot pop-and-jingle bounce on tab selection across both `AppTabBar` and `AppNavigationRail`.
  - `ChristmasTabBarOverlay`: paints a soft festive active-tab glow (`_ActiveTabGlowPainter`) and a multi-color Christmas star + confetti pop burst (`_TabSparklesPainter`) above the newly active tab on tap (without top wire or bulb lighting, and resting at 0% idle animation after 550ms), alongside `ChristmasRailItemOverlay` sharing the same glow and sparkle painters for landscape `AppNavigationRail` tabs.
  - `DashboardSnowman`: renders the bundled `assets/christmas_snowman.json` Lottie animation non-interactively via `lottie` when `christmasAppearance` is active on Home, tightly fitted (`144×132`) to crop wide blank horizontal margins and looping smoothly while visible with motion enabled (`animate: false`, `repeat: false` under reduced motion).
  - `DashboardDrawerSanta`: renders `assets/christmas_drawer_santa.json` along the right vertical edge of `DashboardDrawer` (`AppDrawer.edgeOverlayBuilder`) whenever `christmasDecorationsEnabled` is true, sliding vertically from top to bottom and back from bottom to top each time the sidebar opens (settling cleanly with zero active loops afterwards, or static under reduced motion).
  - `SearchBarChristmasOverlay`: renders `assets/christmas_search_hanger.json` hanging on the right side of every `AppSearchBar` via `AppSearchBarDecoration` provided by `ChristmasSplash` when `christmasDecorationsEnabled` is true.
- Keep `iconBuilder`, `pillOverlayBuilder`, and `AppNavigationRail.itemOverlayBuilder` wired in `packages/testpress/lib/navigation/app_router.dart` only when `christmasDecorationsEnabled` is true, wire `christmasAppearance` from `PaidActiveHomeScreen` into `GreetingSectionWidget` so `DashboardSnowman` aligns cleanly on the top-right beside `HomeGreetingSection`, and omit `DashboardSantaGreeting` from `DashboardHeaderWidget` so a Santa overlay does not appear above the snowman.
- Update widget tests in `packages/testpress/test/widgets/christmas_tab_decorations_test.dart` for the holly ornament, colorful tab overlay, homepage top-right snowman, sidebar Santa, search bar hanger, reduced-motion safety, and disabled-season pass-through.

## Capabilities

### New Capabilities
- `christmas-tab-decorations`: Seasonal holly active-tab ornament, festive active halo, multi-color tap pops, homepage top-right Lottie snowman, sidebar Santa, and search bar hanger integrated using `isChristmasSeason`.

## Impact

- **Core SDK UI**: `packages/core/lib/widgets/app_tab_bar.dart` (optional nullable `pillOverlayBuilder`), `packages/core/lib/widgets/app_navigation_rail.dart` (optional nullable `itemOverlayBuilder`), `packages/core/lib/widgets/app_drawer.dart` (optional nullable `edgeOverlayBuilder`), `packages/core/lib/widgets/app_search_bar.dart` (optional `AppSearchBarDecoration`).
- **Testpress Seasonal UI & Assets**: `packages/testpress/pubspec.yaml`, `packages/testpress/assets/christmas_snowman.json`, `packages/testpress/assets/christmas_drawer_santa.json`, `packages/testpress/assets/christmas_search_hanger.json`, `packages/testpress/lib/widgets/christmas_decorations.dart`, `packages/testpress/lib/widgets/dashboard_drawer.dart`.
- **Navigation & Home Dashboard**: `packages/testpress/lib/navigation/app_router.dart`, `packages/testpress/lib/screens/dashboard/paid_active_home_screen.dart`, `packages/testpress/lib/screens/dashboard/widgets/dashboard_header_widget.dart`, `packages/testpress/lib/screens/dashboard/widgets/greeting_section_widget.dart`.
- **Tests**: `packages/core/test/widgets/app_tab_bar_test.dart`, `packages/testpress/test/widgets/christmas_tab_decorations_test.dart`.
