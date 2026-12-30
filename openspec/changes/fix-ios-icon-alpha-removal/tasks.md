## 1. Release Icon Config Fix (`app/scripts`)

- [x] 1.1 Extract `buildFlutterLauncherIconsConfig` in `app/scripts/client_utils.dart` with `remove_alpha_ios: ${!isAndroid}` and use it in `generateNativeIcons`.

## 2. Tests & Verification

- [x] 2.1 Add unit tests for `buildFlutterLauncherIconsConfig` in `app/test/scripts/client_utils_test.dart`.
- [x] 2.2 Run `dart format`, `flutter analyze`, and `flutter test` in `app/`.
