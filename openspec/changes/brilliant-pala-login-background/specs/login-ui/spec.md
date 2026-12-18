## ADDED Requirements

### Requirement: Responsive login background image resolution
`AppConfig` SHALL provide `loginBackgroundImagePath({required bool isTablet, required bool isLandscape})` to select the Brilliant Pala mobile portrait, tablet portrait, or tablet landscape background image when `AppConfig.isBrilliantPala` is `true`, and otherwise return `AppConfig.loginScreenImageLocalPath`.

#### Scenario: Selecting Brilliant Pala background by form factor and orientation
- **WHEN** `AppConfig.isBrilliantPala` is `true`
- **THEN** `loginBackgroundImagePath(isTablet: false, isLandscape: false)` MUST return `assets/images/brilliant_pala_login_bg_mobile.jpg`
- **AND** `loginBackgroundImagePath(isTablet: true, isLandscape: false)` MUST return `assets/images/brilliant_pala_login_bg_tablet_portrait.jpg`
- **AND** `loginBackgroundImagePath(isTablet: true, isLandscape: true)` MUST return `assets/images/brilliant_pala_login_bg_tablet_landscape.jpg`

#### Scenario: Selecting default client login image for other institutes
- **WHEN** `AppConfig.isBrilliantPala` is `false`
- **THEN** `loginBackgroundImagePath(...)` MUST return `AppConfig.loginScreenImageLocalPath`

### Requirement: Custom background and readable foreground on login screens
`LoginScreen` and `MobileLoginScreen` SHALL render the resolved login background image when present in the asset bundle, apply readable foreground card contrast and scrim styling, omit duplicate `LoginBranding` when Brilliant Pala's branded background is active, and fall back to the solid `design.colors.surface` background with `LoginBranding` when no background asset is available.

#### Scenario: Rendering Brilliant Pala login screen with background asset
- **WHEN** `AppConfig.isBrilliantPala` is `true` and the responsive background asset loads from the asset bundle
- **THEN** `LoginScreen` and `MobileLoginScreen` MUST display that `Image.asset` behind the scrollable login card
- **AND** MUST omit the duplicate `LoginBranding` widget above the card

#### Scenario: Falling back when no login background asset exists
- **WHEN** the resolved login background asset is not present in the asset bundle
- **THEN** `LoginScreen` and `MobileLoginScreen` MUST render on `design.colors.surface` with `LoginBranding` visible
