## ADDED Requirements

### Requirement: Responsive login background image resolution
`AppConfig` SHALL provide generic config-driven properties (`loginBackgroundMobilePath`, `loginBackgroundTabletPortraitPath`, `loginBackgroundTabletLandscapePath`, and `hideLoginBrandingOnBackground`) backed by compile-time environment defines and `loginBackgroundImagePath({required bool isTablet, required bool isLandscape})` to select the matching variant by form factor and orientation, falling back to `AppConfig.loginScreenImageLocalPath` when unset.

#### Scenario: Selecting configured responsive backgrounds by form factor and orientation
- **WHEN** `LOGIN_BACKGROUND_MOBILE_PATH`, `LOGIN_BACKGROUND_TABLET_PORTRAIT_PATH`, and `LOGIN_BACKGROUND_TABLET_LANDSCAPE_PATH` are configured (such as in `config/elearn_brilliantpala.json`)
- **THEN** `loginBackgroundImagePath(isTablet: false, isLandscape: false)` MUST return the configured mobile path
- **AND** `loginBackgroundImagePath(isTablet: true, isLandscape: false)` MUST return the configured tablet portrait path
- **AND** `loginBackgroundImagePath(isTablet: true, isLandscape: true)` MUST return the configured tablet landscape path

#### Scenario: Selecting default client login image when responsive paths are unset
- **WHEN** `loginBackgroundMobilePath`, `loginBackgroundTabletPortraitPath`, and `loginBackgroundTabletLandscapePath` are empty
- **THEN** `loginBackgroundImagePath(...)` MUST return `AppConfig.loginScreenImageLocalPath`

### Requirement: Custom background and readable foreground on login screens
`LoginScreen` and `MobileLoginScreen` SHALL render the resolved login background image when present in the asset bundle, apply readable foreground card contrast and scrim styling, omit duplicate `LoginBranding` when `AppConfig.hideLoginBrandingOnBackground` is `true` and background branding applies, and fall back to the solid `design.colors.surface` background with `LoginBranding` when no background asset is available.

#### Scenario: Rendering branded login screen with background asset
- **WHEN** `AppConfig.hideLoginBrandingOnBackground` is `true` and the responsive background asset loads from the asset bundle
- **THEN** `LoginScreen` and `MobileLoginScreen` MUST display that `Image.asset` behind the scrollable login card
- **AND** MUST omit the duplicate `LoginBranding` widget above the card

#### Scenario: Falling back when no login background asset exists
- **WHEN** the resolved login background asset is not present in the asset bundle
- **THEN** `LoginScreen` and `MobileLoginScreen` MUST render on `design.colors.surface` with `LoginBranding` visible
