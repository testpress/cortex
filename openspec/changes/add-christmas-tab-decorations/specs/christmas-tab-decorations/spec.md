## ADDED Requirements

### Requirement: Seasonal Active Tab Holly Ornament
When `christmasDecorationsEnabled` is true, primary navigation tabs (`NavTab`) SHALL render `ChristmasTabIcon` via `AppTabItem.iconBuilder`, placing a non-interactive vector holly leaf-and-berry accent on the top-right corner of the active tab icon without altering icon or label layout bounds, and animating a one-shot bounce when a tab becomes active while motion is permitted.

#### Scenario: Active tab displays bouncing holly ornament during Christmas season
- **WHEN** `christmasDecorationsEnabled` is true and the user switches from one navigation tab to another (`isActive` becomes `true`) with motion enabled
- **THEN** the newly active tab renders the vector holly ornament (`CustomPaint`) playing a one-shot bounce animation while inactive tabs render only their standard icon and label

#### Scenario: Reduced motion disables bounce without breaking layout
- **WHEN** `christmasDecorationsEnabled` is true and `MediaQuery.disableAnimationsOf(context)` is true
- **THEN** the active tab shows the static holly ornament with no bounce controller running

### Requirement: Active Glow and Multi-Color Tap Pops on Navigation Bar and Rail
When `christmasDecorationsEnabled` is true, `AppTabBar` SHALL render `ChristmasTabBarOverlay` via `pillOverlayBuilder` and landscape `AppNavigationRail` SHALL render `ChristmasRailItemOverlay` via `itemOverlayBuilder` inside `IgnorePointer` and `ExcludeSemantics` overlays, painting a subtle active-tab holiday halo without top fairy lights and playing a single-shot multi-color sparkle-and-confetti pop burst above the newly active tab whenever selection changes with motion enabled.

#### Scenario: Switching tabs plays multi-color pop burst in portrait bar and landscape rail
- **WHEN** `christmasDecorationsEnabled` is true and the active tab changes in either `AppTabBar` (portrait) or `AppNavigationRail` (landscape) with motion enabled
- **THEN** `ChristmasTabBarOverlay` / `ChristmasRailItemOverlay` paints the active-tab halo and a 550ms one-shot multi-color Christmas pop burst over the newly active tab without painting top wire or bulb lighting, and stops animating when complete

#### Scenario: Disabled outside Christmas season
- **WHEN** `christmasDecorationsEnabled` is false
- **THEN** `NavTab.toTabItem` leaves `iconBuilder` null and `_AppShellBuilder` passes no `pillOverlayBuilder` to `AppTabBar` or `itemOverlayBuilder` to `AppNavigationRail`, rendering the exact standard navigation bar and rail

### Requirement: Homepage Top-Right Lottie Snowman
When `christmasDecorationsEnabled` is true and Home renders with an active `christmasAppearance`, `GreetingSectionWidget` SHALL display `DashboardSnowman` at the top-right corner beside `HomeGreetingSection` using `assets/christmas_snowman.json`, without overlapping greeting text and without `DashboardHeaderWidget` rendering `DashboardSantaGreeting` above it.

#### Scenario: Snowman renders beside Home greeting with motion preference support
- **WHEN** `GreetingSectionWidget` receives a non-null `christmasAppearance`
- **THEN** `DashboardSnowman` renders in a non-interactive, semantics-excluded container at the trailing edge of the greeting row with `animate` and `repeat` matching motion permission

### Requirement: Sidebar Right-Edge Vertical Santa Slide
When `christmasDecorationsEnabled` is true, `DashboardDrawer` SHALL pass an `edgeOverlayBuilder` to `AppDrawer` that renders `DashboardDrawerSanta` along the sidebar's right vertical edge (`IgnorePointer` + `ExcludeSemantics`), sliding vertically from top to bottom and back from bottom to top whenever the drawer opens with motion enabled, and rendering statically without running tickers under reduced motion.

#### Scenario: Opening sidebar slides Santa vertically along the right edge
- **WHEN** `christmasDecorationsEnabled` is true and `DashboardDrawer` transitions to `isOpen: true` with motion enabled
- **THEN** `AppDrawer` mounts `DashboardDrawerSanta` along the right vertical border, sliding from top to bottom and back to top cleanly before settling at rest

### Requirement: Search Bar Right-Side Christmas Hanger
When `christmasDecorationsEnabled` is true, `ChristmasSplash` SHALL provide `AppSearchBarDecoration` so every `AppSearchBar` renders `SearchBarChristmasOverlay` on its right side (`IgnorePointer` + `ExcludeSemantics`, shifting clear of the `X` button when text is non-empty and keeping the `48px` bar height unchanged).

#### Scenario: Hanger displays on search bar right side when decorated
- **WHEN** `AppSearchBarDecoration` provides a `rightOverlayBuilder`
- **THEN** `AppSearchBar` renders the hanger overlay on its right side without altering its `48px` height or blocking input or clear button taps
