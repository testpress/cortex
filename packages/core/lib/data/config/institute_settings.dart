import 'package:flutter/foundation.dart';

/// Defines the allowed login methods for an institute.
enum LoginMethod { formLogin, socialLogin, otpLogin }

enum VideoWatermarkType { dynamic, static }

enum VideoWatermarkPosition {
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
  middle,
}

@immutable
class InstituteSettings {
  final String domainUrl;

  // APP Specific
  final String timezone;

  //UI
  final bool dashboardEnabled;
  final bool leaderboardEnabled;
  final String? leaderboardLabel;
  final bool disableStudentAnalytics;

  //Login settings
  final List<LoginMethod> allowedLoginMethods;
  final bool allowSignup;
  final bool signupRequiresSmsVerification;
  final String loginIdLabel;
  final String loginPasswordLabel;
  final bool disableForgotPassword;
  final bool enableParallelLoginRestriction;
  final int maxParallelLogins;
  final bool googleLoginEnabled;
  final bool isWhatsappOtpEnabled;
  final bool isInitialWhatsappOtpEnabled;
  final bool isStepUpAuthenticationEnabled;

  // User Settings
  final bool enableUserPhoto;
  final bool allowProfileEdit;
  final bool forceStudentData;

  //Learnings
  final bool coursesEnabled;
  final String coursesLabel;
  final String contentsLabel;
  final bool isVideoDownloadEnabled;
  final bool activityFeedEnabled;
  final bool enableCustomTest;

  //Community and Discussions
  final bool postsEnabled;
  final String? postsLabel;

  final bool bookmarksEnabled;
  final String? bookmarksLabel;

  final bool forumEnabled;
  final String? forumLabel;

  final bool helpdeskEnabled;

  final bool messagesEnabled;
  final String? messagesLabel;

  final bool studentNotesEnabled;
  final String? studentNotesLabel;

  //Security Settings
  final bool allowScreenshotInApp;
  final VideoWatermarkType? videoWatermarkType;
  final VideoWatermarkPosition? videoWatermarkPosition;

  //Store Settings
  final bool storeEnabled;
  final String storeLabel;
  final String currentPaymentApp;
  final bool appleIapEnabled;

  //LearnLens AI
  final bool learnlensEnabled;
  final String? learnlensOrgID;
  final bool enableAiChatbot;
  bool get enableAiTab => enableAiChatbot;

  final bool disableStudentReport;
  final bool qotdEnabled;

  const InstituteSettings({
    required this.domainUrl,
    required this.timezone,
    required this.dashboardEnabled,
    required this.leaderboardEnabled,
    required this.leaderboardLabel,
    required this.disableStudentAnalytics,
    required this.allowedLoginMethods,
    required this.allowSignup,
    required this.enableUserPhoto,
    required this.allowProfileEdit,
    required this.loginIdLabel,
    required this.loginPasswordLabel,
    required this.disableForgotPassword,
    required this.enableParallelLoginRestriction,
    required this.maxParallelLogins,
    required this.googleLoginEnabled,
    required this.coursesEnabled,
    required this.coursesLabel,
    required this.contentsLabel,
    required this.isVideoDownloadEnabled,
    required this.activityFeedEnabled,
    required this.enableCustomTest,
    required this.postsEnabled,
    required this.postsLabel,
    required this.bookmarksEnabled,
    required this.bookmarksLabel,
    required this.forumEnabled,
    required this.forumLabel,
    required this.helpdeskEnabled,
    required this.allowScreenshotInApp,
    required this.storeEnabled,
    required this.storeLabel,
    required this.currentPaymentApp,
    required this.learnlensEnabled,
    required this.disableStudentReport,
    required this.qotdEnabled,
    this.forceStudentData = false,
    this.signupRequiresSmsVerification = false,
    this.learnlensOrgID,
    this.enableAiChatbot = false,
    this.videoWatermarkType,
    this.videoWatermarkPosition,
    this.messagesEnabled = false,
    this.messagesLabel,
    this.studentNotesEnabled = false,
    this.studentNotesLabel,
    this.isWhatsappOtpEnabled = false,
    this.isInitialWhatsappOtpEnabled = false,
    this.appleIapEnabled = false,
    this.isStepUpAuthenticationEnabled = false,
  });

  factory InstituteSettings.fromJson(Map<String, dynamic> json) {
    final watermarkType = (json['video_watermark_type'] as String?)
        ?.trim()
        .toLowerCase();
    final watermarkPosition = (json['video_watermark_position'] as String?)
        ?.trim()
        .toLowerCase();

    return InstituteSettings(
      domainUrl: json['domain_url'] as String? ?? '',
      timezone: json['timezone'] as String? ?? '',

      dashboardEnabled: json['dashboard_enabled'] as bool? ?? false,
      leaderboardEnabled: json['leaderboard_enabled'] as bool? ?? false,
      leaderboardLabel: json['leaderboard_label'] as String?,
      disableStudentAnalytics:
          json['disable_student_analytics'] as bool? ?? false,

      allowedLoginMethods: () {
        final parsed = (json['allowed_login_methods'] as List<dynamic>?)
            ?.map((e) {
              if (e == 1) return LoginMethod.formLogin;
              if (e == 2) return LoginMethod.socialLogin;
              if (e == 3) return LoginMethod.otpLogin;
              return null;
            })
            .whereType<LoginMethod>()
            .toList();
        return (parsed == null || parsed.isEmpty)
            ? const [LoginMethod.formLogin]
            : parsed;
      }(),
      allowSignup: json['allow_signup'] as bool? ?? false,
      signupRequiresSmsVerification: json['verification_method'] == 'M',
      enableUserPhoto: json['enable_user_photo'] as bool? ?? false,
      allowProfileEdit: json['allow_profile_edit'] as bool? ?? false,
      forceStudentData: json['force_student_data'] as bool? ?? false,
      loginIdLabel: json['login_label'] as String? ?? 'Student Id',
      loginPasswordLabel: json['login_password_label'] as String? ?? 'Password',
      disableForgotPassword: json['disable_forgot_password'] as bool? ?? true,
      enableParallelLoginRestriction:
          json['enable_parallel_login_restriction'] as bool? ?? false,
      maxParallelLogins: json['max_parallel_logins'] as int? ?? 0,
      googleLoginEnabled: json['google_login_enabled'] as bool? ?? false,
      isWhatsappOtpEnabled: json['is_whatsapp_otp_enabled'] as bool? ?? false,
      isInitialWhatsappOtpEnabled:
          json['is_initial_whatsapp_otp_enabled'] as bool? ?? false,
      isStepUpAuthenticationEnabled:
          json['is_step_up_authentication_enabled'] as bool? ?? false,

      coursesEnabled: json['courses_enabled'] as bool? ?? false,
      coursesLabel: json['courses_label'] as String? ?? 'Courses',
      contentsLabel: json['contents_button_label'] as String? ?? 'Contents',
      isVideoDownloadEnabled:
          json['is_video_download_enabled'] as bool? ?? false,
      activityFeedEnabled: json['activity_feed_enabled'] as bool? ?? false,
      enableCustomTest: json['enable_custom_test'] as bool? ?? false,

      postsEnabled: json['posts_enabled'] as bool? ?? false,
      postsLabel: json['posts_label'] as String?,
      bookmarksEnabled: json['bookmarks_enabled'] as bool? ?? false,
      bookmarksLabel: json['bookmarks_label'] as String?,
      forumEnabled: json['forum_enabled'] as bool? ?? false,
      forumLabel: json['forum_label'] as String?,
      helpdeskEnabled: json['is_helpdesk_enabled'] as bool? ?? false,
      messagesEnabled: json['messages_enabled'] as bool? ?? false,
      messagesLabel: json['messages_label'] as String?,
      studentNotesEnabled: json['student_notes_enabled'] as bool? ?? false,
      studentNotesLabel: json['student_notes_label'] as String?,

      allowScreenshotInApp: json['allow_screenshot_in_app'] as bool? ?? false,

      storeEnabled: json['store_enabled'] as bool? ?? false,
      storeLabel: json['store_label'] as String? ?? 'Store',
      currentPaymentApp: json['current_payment_app'] as String? ?? '',
      appleIapEnabled: json['apple_iap_enabled'] as bool? ?? false,
      learnlensEnabled: json['learnlens_enabled'] as bool? ?? false,
      learnlensOrgID: json['learnlens_organization_id'] as String?,
      enableAiChatbot: json['enable_ai_chatbot'] as bool? ?? false,
      disableStudentReport: json['disable_student_report'] as bool? ?? false,
      qotdEnabled: json['qotd_enabled'] as bool? ?? false,

      videoWatermarkType: switch (watermarkType) {
        'dynamic' => VideoWatermarkType.dynamic,
        'static' => VideoWatermarkType.static,
        _ => null,
      },
      videoWatermarkPosition: switch (watermarkPosition) {
        'top left' => VideoWatermarkPosition.topLeft,
        'top right' => VideoWatermarkPosition.topRight,
        'bottom left' => VideoWatermarkPosition.bottomLeft,
        'bottom right' => VideoWatermarkPosition.bottomRight,
        'middle' => VideoWatermarkPosition.middle,
        _ => null,
      },
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'domain_url': domainUrl,
      'timezone': timezone,
      'dashboard_enabled': dashboardEnabled,
      'leaderboard_enabled': leaderboardEnabled,
      'leaderboard_label': leaderboardLabel,
      'disable_student_analytics': disableStudentAnalytics,
      'allowed_login_methods': allowedLoginMethods.map((e) {
        switch (e) {
          case LoginMethod.formLogin:
            return 1;
          case LoginMethod.socialLogin:
            return 2;
          case LoginMethod.otpLogin:
            return 3;
        }
      }).toList(),
      'allow_signup': allowSignup,
      if (signupRequiresSmsVerification) 'verification_method': 'M',
      'enable_user_photo': enableUserPhoto,
      'allow_profile_edit': allowProfileEdit,
      'login_label': loginIdLabel,
      'login_password_label': loginPasswordLabel,
      'disable_forgot_password': disableForgotPassword,
      'enable_parallel_login_restriction': enableParallelLoginRestriction,
      'max_parallel_logins': maxParallelLogins,
      'google_login_enabled': googleLoginEnabled,
      'is_whatsapp_otp_enabled': isWhatsappOtpEnabled,
      'is_initial_whatsapp_otp_enabled': isInitialWhatsappOtpEnabled,
      'is_step_up_authentication_enabled': isStepUpAuthenticationEnabled,
      'courses_enabled': coursesEnabled,
      'courses_label': coursesLabel,
      'contents_button_label': contentsLabel,
      'is_video_download_enabled': isVideoDownloadEnabled,
      'activity_feed_enabled': activityFeedEnabled,
      'enable_custom_test': enableCustomTest,
      'posts_enabled': postsEnabled,
      'posts_label': postsLabel,
      'bookmarks_enabled': bookmarksEnabled,
      'bookmarks_label': bookmarksLabel,
      'forum_enabled': forumEnabled,
      'forum_label': forumLabel,
      'is_helpdesk_enabled': helpdeskEnabled,
      'messages_enabled': messagesEnabled,
      'messages_label': messagesLabel,
      'student_notes_enabled': studentNotesEnabled,
      'student_notes_label': studentNotesLabel,
      'allow_screenshot_in_app': allowScreenshotInApp,
      'store_enabled': storeEnabled,
      'store_label': storeLabel,
      'current_payment_app': currentPaymentApp,
      'apple_iap_enabled': appleIapEnabled,
      'learnlens_enabled': learnlensEnabled,
      'learnlens_organization_id': learnlensOrgID,
      'enable_ai_chatbot': enableAiChatbot,
      'disable_student_report': disableStudentReport,
      'qotd_enabled': qotdEnabled,
      'video_watermark_type': switch (videoWatermarkType) {
        VideoWatermarkType.dynamic => 'dynamic',
        VideoWatermarkType.static => 'static',
        null => null,
      },
      'video_watermark_position': switch (videoWatermarkPosition) {
        VideoWatermarkPosition.topLeft => 'top left',
        VideoWatermarkPosition.topRight => 'top right',
        VideoWatermarkPosition.bottomLeft => 'bottom left',
        VideoWatermarkPosition.bottomRight => 'bottom right',
        VideoWatermarkPosition.middle => 'middle',
        null => null,
      },
    };
  }
}
