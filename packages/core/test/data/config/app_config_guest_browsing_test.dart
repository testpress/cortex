import 'package:core/data/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    AppConfig.allowGuestBrowsingOverride = null;
  });

  group('AppConfig.allowGuestBrowsing', () {
    test('defaults to true when unset', () {
      expect(AppConfig.allowGuestBrowsing, isTrue);
    });

    test('respects test overrides', () {
      AppConfig.allowGuestBrowsingOverride = false;
      expect(AppConfig.allowGuestBrowsing, isFalse);

      AppConfig.allowGuestBrowsingOverride = true;
      expect(AppConfig.allowGuestBrowsing, isTrue);
    });
  });
}
