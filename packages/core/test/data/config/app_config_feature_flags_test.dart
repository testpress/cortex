import 'package:core/data/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    AppConfig.enableLiveClassesOverride = null;
    AppConfig.enableOfflineExamsOverride = null;
  });

  group('AppConfig.enableLiveClasses', () {
    test('defaults to true when unset', () {
      expect(AppConfig.enableLiveClasses, isTrue);
    });

    test('respects test overrides', () {
      AppConfig.enableLiveClassesOverride = false;
      expect(AppConfig.enableLiveClasses, isFalse);

      AppConfig.enableLiveClassesOverride = true;
      expect(AppConfig.enableLiveClasses, isTrue);
    });
  });

  group('AppConfig.enableOfflineExams', () {
    test('defaults to true when unset', () {
      expect(AppConfig.enableOfflineExams, isTrue);
    });

    test('respects test overrides', () {
      AppConfig.enableOfflineExamsOverride = false;
      expect(AppConfig.enableOfflineExams, isFalse);

      AppConfig.enableOfflineExamsOverride = true;
      expect(AppConfig.enableOfflineExams, isTrue);
    });
  });
}
