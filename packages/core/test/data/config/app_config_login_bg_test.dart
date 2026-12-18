import 'package:core/data/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    AppConfig.loginBackgroundMobilePathOverride = null;
    AppConfig.loginBackgroundTabletPortraitPathOverride = null;
    AppConfig.loginBackgroundTabletLandscapePathOverride = null;
    AppConfig.hideLoginBrandingOnBackgroundOverride = null;
  });

  group('AppConfig.loginBackgroundImagePath', () {
    const mobilePath = 'assets/images/brilliant_pala_login_bg_mobile.jpg';
    const tabletPortraitPath =
        'assets/images/brilliant_pala_login_bg_tablet_portrait.jpg';
    const tabletLandscapePath =
        'assets/images/brilliant_pala_login_bg_tablet_landscape.jpg';

    test('returns configured variants by form factor and orientation', () {
      AppConfig.loginBackgroundMobilePathOverride = mobilePath;
      AppConfig.loginBackgroundTabletPortraitPathOverride = tabletPortraitPath;
      AppConfig.loginBackgroundTabletLandscapePathOverride =
          tabletLandscapePath;

      expect(
        AppConfig.loginBackgroundImagePath(isTablet: false, isLandscape: false),
        mobilePath,
      );
      expect(
        AppConfig.loginBackgroundImagePath(isTablet: false, isLandscape: true),
        mobilePath,
      );
      expect(
        AppConfig.loginBackgroundImagePath(isTablet: true, isLandscape: false),
        tabletPortraitPath,
      );
      expect(
        AppConfig.loginBackgroundImagePath(isTablet: true, isLandscape: true),
        tabletLandscapePath,
      );
    });

    test('returns empty string when variant paths are unset (opt-in)', () {
      AppConfig.loginBackgroundMobilePathOverride = '';
      AppConfig.loginBackgroundTabletPortraitPathOverride = '';
      AppConfig.loginBackgroundTabletLandscapePathOverride = '';

      expect(
        AppConfig.loginBackgroundImagePath(isTablet: false, isLandscape: false),
        isEmpty,
      );
      expect(
        AppConfig.loginBackgroundImagePath(isTablet: true, isLandscape: true),
        isEmpty,
      );
    });
  });
}
