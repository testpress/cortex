## 1. Core Overlay Hooks

- [x] 1.1 Keep optional nullable `pillOverlayBuilder` in `AppTabBar` (`packages/core/lib/widgets/app_tab_bar.dart`) and add optional nullable `itemOverlayBuilder` in `AppNavigationRail` (`packages/core/lib/widgets/app_navigation_rail.dart`) with `IgnorePointer` and `ExcludeSemantics`.
- [x] 1.2 Add optional nullable `edgeOverlayBuilder` in `AppDrawer` (`packages/core/lib/widgets/app_drawer.dart`) rendered over the unclipped drawer container with `IgnorePointer` and `ExcludeSemantics`.
- [x] 1.3 Add `AppSearchBarDecoration` (`InheritedWidget`) in `packages/core/lib/widgets/app_search_bar.dart` so `AppSearchBar` renders an optional non-interactive hanger overlay on its right side without changing its `48px` height.

## 2. Testpress Tab Pops, Assets, Homepage Snowman, Sidebar Santa & Search Hanger

- [x] 2.1 Simplify `ChristmasTabBarOverlay` in `packages/testpress/lib/widgets/christmas_decorations.dart` to keep the active-tab holiday halo (`_ActiveTabGlowPainter`) and multi-color tap pops (`_TabSparklesPainter`) while removing the top wire and fairy bulbs.
- [x] 2.2 Bundle `assets/christmas_snowman.json` and `assets/christmas_drawer_santa.json` with `lottie` in `packages/testpress/pubspec.yaml`, enlarge `DashboardSnowman`, remove `DashboardSantaGreeting` from `DashboardHeaderWidget`, and add `DashboardDrawerSanta` sliding vertically top-to-bottom and bottom-to-top in `DashboardDrawer`.
- [x] 2.3 Bundle `assets/christmas_search_hanger.json`, add `SearchBarChristmasOverlay`, and provide `AppSearchBarDecoration` from `ChristmasSplash`.
- [x] 2.4 Wire `iconBuilder` in `NavTab.toTabItem` and `pillOverlayBuilder` in `_AppShellBuilder` inside `packages/testpress/lib/navigation/app_router.dart` gated on `christmasDecorationsEnabled`.

## 3. Verification

- [x] 3.1 Update widget tests in `packages/core/test/widgets/` and `packages/testpress/test/widgets/christmas_tab_decorations_test.dart`, then verify with `dart format`, `flutter analyze`, and `flutter test` on affected packages.
