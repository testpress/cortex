import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  /// Global flag to toggle between Mock and HTTP data sources.
  /// Controlled via --dart-define=USE_MOCK=false
  static const bool useMockData = bool.fromEnvironment(
    'USE_MOCK',
    defaultValue: false,
  );

  /// Base URL for HTTP API calls.
  /// Reads from a --dart-define=API_BASE_URL=... at build/run time.
  /// IMPORTANT: Always supply `--dart-define=API_BASE_URL=<url>` when building.
  /// Leaving this empty will cause a startup assertion failure in release mode.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// Validates critical compile-time configuration.
  /// Call this at app startup (before runApp) in release builds.
  /// In debug mode, an AssertionError is thrown; in release mode a
  /// StateError is thrown to crash fast with a clear message.
  static void validate() {
    assert(
      apiBaseUrl.isNotEmpty,
      'API_BASE_URL is not set. Build with --dart-define=API_BASE_URL=https://your-instance.testpress.in/',
    );
    assert(
      apiBaseUrl.startsWith('http://') || apiBaseUrl.startsWith('https://'),
      'API_BASE_URL must start with http:// or https://. '
      'Got: $apiBaseUrl',
    );
    if (const bool.fromEnvironment('dart.vm.product')) {
      if (apiBaseUrl.isEmpty) {
        throw StateError(
          'FATAL: API_BASE_URL must be set for production builds. '
          'Build with --dart-define=API_BASE_URL=https://your-instance.testpress.in/',
        );
      }
      if (!apiBaseUrl.startsWith('http://') &&
          !apiBaseUrl.startsWith('https://')) {
        throw StateError(
          'FATAL: API_BASE_URL must start with http:// or https://. '
          'Got: $apiBaseUrl',
        );
      }
    }
  }

  /// Deep link host for the active institute build, injected from client config.
  static const String deepLinkHost = String.fromEnvironment(
    'DEEP_LINK_HOST',
    defaultValue: '',
  );

  /// White-labeled web host for the active institute build, injected from client config.
  static const String whiteLabeledHost = String.fromEnvironment(
    'WHITE_LABELED_HOST',
    defaultValue: '',
  );

  /// Web Client ID used for Google Sign-In backend verification.
  /// Dynamically injected via --dart-define during build scripts.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  /// DSN for Sentry error tracking
  static const String sentryDsn = String.fromEnvironment(
    'SENTRY_DSN',
    defaultValue:
        'https://442b7cef9ddbb5e16a2aaa897cbbaf0e@sentry.testpress.in/32',
  );

  // --- UI Feature Flags & Branding ---
  // These are automatically populated at compile-time when using:
  // --dart-define-from-file=../config/<institute_name>.json

  static const bool showTodaySchedule = bool.fromEnvironment(
    'SHOW_TODAY_SCHEDULE',
    defaultValue: false,
  );

  static const bool showQuickAccess = bool.fromEnvironment(
    'SHOW_QUICK_ACCESS',
    defaultValue: false,
  );

  static const bool showQuickLinks = bool.fromEnvironment(
    'SHOW_QUICK_LINKS',
    defaultValue: false,
  );

  static const bool showStudyCategoryButtons = bool.fromEnvironment(
    'SHOW_STUDY_CATEGORY_BUTTONS',
    defaultValue: false,
  );

  /// Feature flag to enable AI Chat and AI Quiz tabs on PDF lessons.
  /// Controlled via --dart-define=ENABLE_PDF_AI=true
  static const bool enablePdfAi = bool.fromEnvironment(
    'ENABLE_PDF_AI',
    defaultValue: true,
  );

  static const bool showResumeSection = bool.fromEnvironment(
    'SHOW_RESUME_SECTION',
    defaultValue: true,
  );

  static const bool showWhatsNewSection = bool.fromEnvironment(
    'SHOW_WHATS_NEW_SECTION',
    defaultValue: true,
  );

  static const bool showRecentlyCompletedSection = bool.fromEnvironment(
    'SHOW_RECENTLY_COMPLETED_SECTION',
    defaultValue: true,
  );

  static const bool showPopularCoursesSection = bool.fromEnvironment(
    'SHOW_POPULAR_COURSES_SECTION',
    defaultValue: true,
  );

  static const bool showRecentlyAddedSection = bool.fromEnvironment(
    'SHOW_RECENTLY_ADDED_SECTION',
    defaultValue: true,
  );

  static const bool showExamTab = bool.fromEnvironment(
    'SHOW_EXAM_TAB',
    defaultValue: false,
  );

  static const bool showInfoTab = bool.fromEnvironment(
    'SHOW_INFO_TAB',
    defaultValue: false,
  );

  static const bool showProfileTab = bool.fromEnvironment(
    'SHOW_PROFILE_TAB',
    defaultValue: true,
  );

  static const bool showCertificate = bool.fromEnvironment(
    'SHOW_CERTIFICATE',
    defaultValue: false,
  );

  static const bool _enableAiDoubtFromEnv = bool.fromEnvironment(
    'ENABLE_AI_DOUBT',
    defaultValue: true,
  );

  @visibleForTesting
  static bool? enableAiDoubtOverride;

  static bool get enableAiDoubt =>
      enableAiDoubtOverride ?? _enableAiDoubtFromEnv;

  static const bool _allowGuestBrowsingFromEnv = bool.fromEnvironment(
    'ALLOW_GUEST_BROWSING',
    defaultValue: true,
  );

  @visibleForTesting
  static bool? allowGuestBrowsingOverride;

  /// Whether unauthenticated users may browse public routes
  /// (`/home`, `/home/posts`, `/store`, `/info`) before login.
  static bool get allowGuestBrowsing =>
      allowGuestBrowsingOverride ?? _allowGuestBrowsingFromEnv;

  static const bool _requireForumPasswordReentryFromEnv = bool.fromEnvironment(
    'REQUIRE_FORUM_PASSWORD_REENTRY',
    defaultValue: false,
  );

  @visibleForTesting
  static bool? requireForumPasswordReentryOverride;

  /// Whether opening the Discussion Forum requires password re-entry.
  static bool get requireForumPasswordReentry =>
      requireForumPasswordReentryOverride ??
      _requireForumPasswordReentryFromEnv;

  static const bool _enableLiveClassesFromEnv = bool.fromEnvironment(
    'ENABLE_LIVE_CLASSES',
    defaultValue: true,
  );

  @visibleForTesting
  static bool? enableLiveClassesOverride;

  /// Whether live classes UI and data syncing are enabled.
  static bool get enableLiveClasses =>
      enableLiveClassesOverride ?? _enableLiveClassesFromEnv;

  static const bool _enableOfflineExamsFromEnv = bool.fromEnvironment(
    'ENABLE_OFFLINE_EXAMS',
    defaultValue: true,
  );

  @visibleForTesting
  static bool? enableOfflineExamsOverride;

  /// Whether offline exams UI, downloads, and syncing are enabled.
  static bool get enableOfflineExams =>
      enableOfflineExamsOverride ?? _enableOfflineExamsFromEnv;

  @visibleForTesting
  static bool? isBrilliantPalaOverride;

  @visibleForTesting
  static String? brilliantPalaApiKeyOverride;

  static const String _brilliantPalaApiKey = String.fromEnvironment(
    'BRILLIANT_PALA_ERP_API_KEY',
  );

  /// Matches both the Testpress subdomain (`brilliantpalalms.testpress.in`)
  /// and the white-labeled domain (`elearn.brilliantpala.org`).
  @visibleForTesting
  static bool isBrilliantPalaUrl(String url) {
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    return host == 'brilliantpalalms.testpress.in' ||
        host == 'elearn.brilliantpala.org';
  }

  /// Whether the active build targets the Brilliant Pala tenant.
  static bool get isBrilliantPala =>
      isBrilliantPalaOverride ?? isBrilliantPalaUrl(apiBaseUrl);

  static String get brilliantPalaApiKey =>
      brilliantPalaApiKeyOverride ?? _brilliantPalaApiKey;

  static bool get showExamResults => isBrilliantPala;

  static bool get showBrilliantPalaAnnouncements =>
      isBrilliantPala && brilliantPalaApiKey.trim().isNotEmpty;

  static const String _instituteLogoPathFromEnv = String.fromEnvironment(
    'INSTITUTE_LOGO_PATH',
    defaultValue: '',
  );

  static String get instituteLogoPath {
    if (apiBaseUrl.contains('brilliantpalalms.testpress.in')) {
      return 'assets/images/brilliant_pala_logo.png';
    }
    return _instituteLogoPathFromEnv;
  }

  static const String instituteName = String.fromEnvironment(
    'INSTITUTE_NAME',
    defaultValue: 'LMS',
  );

  static const String loginScreenImageLocalPath =
      'assets/images/login_screen_image.png';

  static const String _loginBackgroundMobilePathFromEnv =
      String.fromEnvironment('LOGIN_BACKGROUND_MOBILE_PATH', defaultValue: '');

  static const String _loginBackgroundTabletPortraitPathFromEnv =
      String.fromEnvironment(
        'LOGIN_BACKGROUND_TABLET_PORTRAIT_PATH',
        defaultValue: '',
      );

  static const String _loginBackgroundTabletLandscapePathFromEnv =
      String.fromEnvironment(
        'LOGIN_BACKGROUND_TABLET_LANDSCAPE_PATH',
        defaultValue: '',
      );

  static const bool _hideLoginBrandingOnBackgroundFromEnv =
      bool.fromEnvironment(
        'HIDE_LOGIN_BRANDING_ON_BACKGROUND',
        defaultValue: false,
      );

  @visibleForTesting
  static String? loginBackgroundMobilePathOverride;

  @visibleForTesting
  static String? loginBackgroundTabletPortraitPathOverride;

  @visibleForTesting
  static String? loginBackgroundTabletLandscapePathOverride;

  @visibleForTesting
  static bool? hideLoginBrandingOnBackgroundOverride;

  /// Configured mobile login background asset path, if provided.
  static String get loginBackgroundMobilePath =>
      loginBackgroundMobilePathOverride ?? _loginBackgroundMobilePathFromEnv;

  /// Configured tablet portrait login background asset path, if provided.
  static String get loginBackgroundTabletPortraitPath =>
      loginBackgroundTabletPortraitPathOverride ??
      _loginBackgroundTabletPortraitPathFromEnv;

  /// Configured tablet landscape login background asset path, if provided.
  static String get loginBackgroundTabletLandscapePath =>
      loginBackgroundTabletLandscapePathOverride ??
      _loginBackgroundTabletLandscapePathFromEnv;

  /// Whether the login background already renders institute branding.
  static bool get hideLoginBrandingOnBackground =>
      hideLoginBrandingOnBackgroundOverride ??
      _hideLoginBrandingOnBackgroundFromEnv;

  /// Returns the login background asset path for the active configuration,
  /// selecting configured responsive variants by form factor and orientation,
  /// or `''` when no login background is configured.
  static String loginBackgroundImagePath({
    required bool isTablet,
    required bool isLandscape,
  }) {
    if (isTablet &&
        isLandscape &&
        loginBackgroundTabletLandscapePath.isNotEmpty) {
      return loginBackgroundTabletLandscapePath;
    }
    if (isTablet && loginBackgroundTabletPortraitPath.isNotEmpty) {
      return loginBackgroundTabletPortraitPath;
    }
    if (loginBackgroundMobilePath.isNotEmpty) {
      return loginBackgroundMobilePath;
    }
    return '';
  }

  static const String splashScreenImage =
      'assets/images/splash_screen_image.png';
}
