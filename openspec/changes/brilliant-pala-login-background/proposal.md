## Why

Brilliant Pala (`brilliantpalalms.testpress.in`) requested updating the Login page with their custom campus background image and responsive variants for phone portrait, tablet portrait, and tablet landscape. Currently, `LoginScreen` and `MobileLoginScreen` render only on a plain solid `design.colors.surface` background and do not display `AppConfig.loginScreenImageLocalPath` or client-specific responsive login backgrounds.

## What Changes

- Bundle the three Brilliant Pala login background images under `app/assets/images/` (`brilliant_pala_login_bg_mobile.jpg`, `brilliant_pala_login_bg_tablet_portrait.jpg`, and `brilliant_pala_login_bg_tablet_landscape.jpg`).
- Add `AppConfig.isBrilliantPala` (with `@visibleForTesting` override) and `AppConfig.loginBackgroundImagePath({required bool isTablet, required bool isLandscape})` in `packages/core/lib/data/config/app_config.dart`.
- Add a shared responsive `LoginBackgroundShell` widget in `packages/profile/lib/widgets/login_background_shell.dart` that renders the appropriate background image (`BoxFit.cover`), applies contrast scrim/card styling for light and dark themes, positions the login card cleanly below the baked-in Brilliant Pala top branding (avoiding duplicate `LoginBranding` when the Brilliant Pala background is active), and falls back to the existing solid surface + `LoginBranding` when no background asset is present.
- Update `LoginScreen` (`packages/profile/lib/screens/login_screen.dart`) and `MobileLoginScreen` (`packages/profile/lib/screens/mobile_login_screen.dart`) to use `LoginBackgroundShell`.
- Add unit tests for `AppConfig.loginBackgroundImagePath` and widget tests for `LoginScreen` and `MobileLoginScreen` covering phone portrait, tablet portrait, tablet landscape, and non-Brilliant-Pala fallback.

## Capabilities

### Modified Capabilities
- `login-ui`: Support responsive custom login background images (`AppConfig.loginBackgroundImagePath`) with readable foreground card contrast/scrim and graceful fallback to the solid background.

## Impact

- `app/assets/images/`: Add Brilliant Pala mobile, tablet portrait, and tablet landscape login background JPEGs.
- `packages/core/lib/data/config/app_config.dart`: Add `isBrilliantPala`, `isBrilliantPalaOverride`, and `loginBackgroundImagePath(...)`.
- `packages/profile/lib/widgets/login_background_shell.dart`: New shared responsive login background and card shell widget.
- `packages/profile/lib/screens/login_screen.dart` & `packages/profile/lib/screens/mobile_login_screen.dart`: Use `LoginBackgroundShell`.
- `packages/core/test/data/config/` & `packages/profile/test/screens/`: Unit and widget tests for responsive selection and fallback.
