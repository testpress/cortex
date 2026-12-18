## 1. Assets & Configuration (`app` and `packages/core`)

- [x] 1.1 Copy the three Brilliant Pala background images into `app/assets/images/` (`brilliant_pala_login_bg_mobile.jpg`, `brilliant_pala_login_bg_tablet_portrait.jpg`, `brilliant_pala_login_bg_tablet_landscape.jpg`, covered by `app/pubspec.yaml` `assets/images/`).
- [x] 1.2 Configure `LOGIN_BACKGROUND_*_PATH` and `HIDE_LOGIN_BRANDING_ON_BACKGROUND` in `config/elearn_brilliantpala.json`, and add generic config-driven getters/overrides + `loginBackgroundImagePath({required bool isTablet, required bool isLandscape})` to `AppConfig` in `packages/core/lib/data/config/app_config.dart`.
- [x] 1.3 Add unit tests for `AppConfig.loginBackgroundImagePath` in `packages/core/test/data/config/app_config_login_bg_test.dart`.

## 2. Responsive Login Background UI (`packages/profile`)

- [x] 2.1 Create shared `LoginBackgroundShell` in `packages/profile/lib/widgets/login_background_shell.dart` using `LayoutBuilder` and `DeviceOrientationHelper.isTablet` to resolve the background asset, verify bundle presence, render the background + scrim + elevated/bordered card container, and preserve fallback to `design.colors.surface` + `LoginBranding`.
- [x] 2.2 Update `LoginScreen` (`packages/profile/lib/screens/login_screen.dart`) and `MobileLoginScreen` (`packages/profile/lib/screens/mobile_login_screen.dart`) to use `LoginBackgroundShell`.

## 3. Tests & Verification

- [x] 3.1 Add widget tests covering phone portrait, tablet portrait, tablet landscape asset selection, duplicate-branding suppression, and non-Brilliant-Pala fallback in `packages/profile/test/screens/login_screen_test.dart` and `packages/profile/test/screens/mobile_login_screen_test.dart`.
- [x] 3.2 Run `dart format --output=none --set-exit-if-changed`, `flutter analyze`, and `flutter test` for `packages/core` and `packages/profile`.
