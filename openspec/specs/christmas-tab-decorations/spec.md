# christmas-tab-decorations Specification

## Purpose
Seasonal Christmas UI decorations across Cortex primary navigation tabs (`AppTabBar` and `AppNavigationRail`), Home greeting Lottie snowman, sidebar one-way Santa slide, and festive `AppSearchBar` overlays gated by `christmasDecorationsEnabled` / `isChristmasSeason`.
## Requirements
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
When `christmasDecorationsEnabled` is true and Home renders with an active `christmasAppearance`, `GreetingSectionWidget` SHALL display compact `DashboardSnowman` (`104×92`) at the top-right corner beside `HomeGreetingSection` using `assets/christmas_snowman.json` without increasing the vertical gap of the greeting area, without overlapping greeting text, and without `DashboardHeaderWidget` rendering a Santa greeting image above it.

#### Scenario: Snowman renders beside Home greeting with motion preference support
- **WHEN** `GreetingSectionWidget` receives a non-null `christmasAppearance`
- **THEN** `DashboardSnowman` renders in a non-interactive, semantics-excluded container at the trailing edge of the greeting row with `animate` and `repeat` matching motion permission

### Requirement: Sidebar Right-Edge One-Way Santa Slide
When `christmasDecorationsEnabled` is true, `DashboardDrawer` SHALL pass an `edgeOverlayBuilder` to `AppDrawer` that renders `DashboardDrawerSanta` visibly along the sidebar's right vertical edge (`IgnorePointer` + `ExcludeSemantics`), gliding once from top to bottom whenever the drawer opens with motion enabled and resting at the bottom without returning to top until closed and re-opened, while rendering statically without running tickers under reduced motion.

#### Scenario: Opening sidebar glides Santa once from top to bottom and rests
- **WHEN** `christmasDecorationsEnabled` is true and `DashboardDrawer` transitions to `isOpen: true` with motion enabled
- **THEN** `AppDrawer` mounts `DashboardDrawerSanta` visibly along the right vertical border, glides smoothly once from top to bottom over 2.2 seconds, and rests cleanly at the bottom until the drawer is closed and re-opened

### Requirement: Festive Christmas Search Bar Decoration
When `christmasDecorationsEnabled` is true, `ChristmasSplash` SHALL provide `AppSearchBarDecoration` so every `AppSearchBar` renders `SearchBarChristmasOverlay` (`IgnorePointer` + `ExcludeSemantics`) featuring bold scalloped holly leaves, berries, snow caps, ribbon, snowflakes, bottom-right snow drift, top-right red bow, and large hanging gold and red baubles shifted clear of the `X` button when text is non-empty, with concise `studySearchHint` ("Search courses") and `storeSearchHint` ("Search products") labels and `48px` bar height unchanged.

#### Scenario: Festive search decoration frames AppSearchBar without blocking input
- **WHEN** `AppSearchBarDecoration` provides an `overlayBuilder`
- **THEN** `AppSearchBar` renders the seasonal vector overlay over the bar without altering its `48px` height or blocking text input or clear button taps
