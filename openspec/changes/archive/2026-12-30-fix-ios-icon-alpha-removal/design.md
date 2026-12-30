# Design: Always Strip Alpha Channel on iOS App Icon Generation

## Approach
1. Extract a pure helper `buildFlutterLauncherIconsConfig({required String platform, required String imagePath})` inside `app/scripts/client_utils.dart` so `generateNativeIcons` builds `flutter_launcher_icons.yaml` deterministically.
2. Set `remove_alpha_ios: ${!isAndroid}` so all iOS icon builds strip transparency regardless of whether Christmas decorations are active, while keeping Android (`android: true`, `ios: false`, `remove_alpha_ios: false`) unchanged.
3. Add focused unit tests in `app/test/scripts/client_utils_test.dart` covering iOS and Android YAML output.
