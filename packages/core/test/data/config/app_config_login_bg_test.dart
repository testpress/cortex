import 'package:core/data/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    AppConfig.isBrilliantPalaOverride = null;
  });

  group('AppConfig.loginBackgroundImagePath', () {
    test('returns Brilliant Pala variants by form factor and orientation', () {
      AppConfig.isBrilliantPalaOverride = true;

      expect(
        AppConfig.loginBackgroundImagePath(isTablet: false, isLandscape: false),
        AppConfig.brilliantPalaLoginBgMobilePath,
      );
      expect(
        AppConfig.loginBackgroundImagePath(isTablet: false, isLandscape: true),
        AppConfig.brilliantPalaLoginBgMobilePath,
      );
      expect(
        AppConfig.loginBackgroundImagePath(isTablet: true, isLandscape: false),
        AppConfig.brilliantPalaLoginBgTabletPortraitPath,
      );
      expect(
        AppConfig.loginBackgroundImagePath(isTablet: true, isLandscape: true),
        AppConfig.brilliantPalaLoginBgTabletLandscapePath,
      );
    });

    test('returns default loginScreenImageLocalPath for other institutes', () {
      AppConfig.isBrilliantPalaOverride = false;

      expect(
        AppConfig.loginBackgroundImagePath(isTablet: false, isLandscape: false),
        AppConfig.loginScreenImageLocalPath,
      );
      expect(
        AppConfig.loginBackgroundImagePath(isTablet: true, isLandscape: true),
        AppConfig.loginScreenImageLocalPath,
      );
    });
  });
}
