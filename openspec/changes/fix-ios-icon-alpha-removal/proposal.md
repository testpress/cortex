# Change: Always Strip Alpha Channel on iOS App Icon Generation

## Why

In `app/scripts/client_utils.dart`, `generateNativeIcons` configures `remove_alpha_ios: ${christmas && !isAndroid}`, which was mistakenly tied to `isChristmasSeason()` (Dec 20–27 only). Outside that window, `remove_alpha_ios` becomes `false`, causing `flutter_launcher_icons` to keep alpha channels from uploaded client PNGs and resulting in App Store Connect / TestFlight rejections of the 1024×1024 iOS App Icon.

## What Changes

- Extract `buildFlutterLauncherIconsConfig` in `app/scripts/client_utils.dart` and set `remove_alpha_ios` unconditionally to `true` when generating iOS icons (`!isAndroid`), regardless of seasonal decorations.
- Add unit tests in `app/test/scripts/client_utils_test.dart` verifying `buildFlutterLauncherIconsConfig` for both iOS and Android targets.

## Capabilities

### Modified Capabilities
- `client-automation`: Ensure `generateNativeIcons` always strips alpha channels (`remove_alpha_ios: true`) when generating iOS launcher icons.

## Impact

- `app/scripts/client_utils.dart`
- `app/test/scripts/client_utils_test.dart`
- No app runtime code, institute config JSON files, or Android build behavior is altered.
