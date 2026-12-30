import 'package:flutter_test/flutter_test.dart';

import '../../scripts/client_utils.dart';

void main() {
  group('buildFlutterLauncherIconsConfig', () {
    test('always enables remove_alpha_ios for iOS builds', () {
      final config = buildFlutterLauncherIconsConfig(
        platform: 'ios',
        imagePath: 'assets/images/temp_launcher.png',
      );

      expect(config, contains('android: false'));
      expect(config, contains('ios: true'));
      expect(config, contains('remove_alpha_ios: true'));
      expect(config, contains('image_path: "assets/images/temp_launcher.png"'));
    });

    test('keeps remove_alpha_ios disabled for Android builds', () {
      final config = buildFlutterLauncherIconsConfig(
        platform: 'android',
        imagePath: 'assets/images/temp_launcher.png',
      );

      expect(config, contains('android: true'));
      expect(config, contains('ios: false'));
      expect(config, contains('remove_alpha_ios: false'));
      expect(config, contains('image_path: "assets/images/temp_launcher.png"'));
    });
  });
}
