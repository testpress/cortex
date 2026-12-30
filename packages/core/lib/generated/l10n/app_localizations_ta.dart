// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'Cortex SDK';

  @override
  String get loginButton => 'உள்நுழைக';

  @override
  String get loginWelcomeBack => 'மீண்டும் வரவேற்கிறோம்';

  @override
  String get loginPasswordSubtitle =>
      'உங்கள் பயனர் பெயர் மற்றும் கடவுச்சொல்லைப் பயன்படுத்தி உள்நுழையவும்';

  @override
  String get loginOtpSubtitle => 'OTP சரிபார்ப்பைப் பயன்படுத்தி உள்நுழையவும்';

  @override
  String get loginModePassword => 'கடவுச்சொல்';

  @override
  String get loginModeOtp => 'OTP';

  @override
  String get loginUsernameLabel => 'பயனர் பெயர் அல்லது மின்னஞ்சல்';

  @override
  String get loginUsernameHint => 'பயனர் பெயர் அல்லது மின்னஞ்சலை உள்ளிடவும்';

  @override
  String get loginPasswordLabel => 'கடவுச்சொல்';

  @override
  String get loginPasswordHint => 'கடவுச்சொல்லை உள்ளிடவும்';

  @override
  String get loginSigningIn => 'உள்நுழைகிறது...';

  @override
  String get loginCountryCodeLabel => 'நாட்டின் குறியீடு';

  @override
  String get loginCountryCodeHint => '+91';

  @override
  String get loginPhoneNumberLabel => 'தொலைபேசி எண்';

  @override
  String get loginPhoneNumberHint => '9876543210';

  @override
  String get loginEmailOptionalLabel => 'மின்னஞ்சல் (விருப்பத்திற்குரியது)';

  @override
  String get loginEmailHint => 'student@example.com';

  @override
  String get loginGenerateOtp => 'OTP உருவாக்கு';

  @override
  String get loginSendingOtp => 'OTP அனுப்பப்படுகிறது...';

  @override
  String get loginOtpCodeLabel => 'OTP';

  @override
  String get loginOtpCodeHint => '1234';

  @override
  String get loginVerifyOtp => 'OTP ஐச் சரிபார்';

  @override
  String get loginVerifyingOtp => 'சரிபார்க்கப்படுகிறது...';

  @override
  String get loginOtpSentInfo =>
      'OTP அனுப்பப்பட்டது. தொடர குறியீட்டை உள்ளிடவும்.';

  @override
  String get loginErrorUsernamePasswordRequired =>
      'பயனர் பெயர் மற்றும் கடவுச்சொல் தேவை.';

  @override
  String get loginErrorOtpIdentityRequired =>
      'OTP க்கு நாட்டின் குறியீடு மற்றும் தொலைபேசி எண் தேவை.';

  @override
  String get loginErrorPhoneOtpRequired => 'தொலைபேசி எண் மற்றும் OTP தேவை.';

  @override
  String get loginErrorGenericRequest =>
      'கோரிக்கையை முடிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get loginErrorInvalidCredentials =>
      'தவறான பயனர் பெயர் அல்லது கடவுச்சொல்.';

  @override
  String get loginErrorValidation =>
      'உள்ளிடப்பட்ட புலங்களைச் சரிபார்த்து திருத்தவும்.';

  @override
  String get loginErrorThrottled =>
      'பல முயற்சிகள் செய்யப்பட்டன. மீண்டும் முயற்சிக்கும் முன் காத்திருக்கவும்.';

  @override
  String get loginErrorLockout =>
      'இந்த கணக்கு பூட்டப்பட்டுள்ளது. உங்கள் நிர்வாகியைத் தொடர்பு கொள்ளவும்.';

  @override
  String get loginErrorNetwork =>
      'நெட்வொர்க் பிழை. உங்கள் இணைய இணைப்பைச் சரிபார்க்கவும்.';

  @override
  String get loginErrorServer =>
      'சேவையக பிழை. சிறிது நேரத்திற்குப் பிறகு மீண்டும் முயற்சிக்கவும்.';

  @override
  String get loginErrorGoogleTokenFailed =>
      'கூகுளில் இருந்து அடையாள டோக்கனைப் பெறுவதில் தோல்வி.';

  @override
  String get loginSignIn => 'உள்நுழைக';

  @override
  String get loginSignUp => 'பதிவு செய்க';

  @override
  String get loginSignUpPrompt => 'கணக்கு இல்லையா? ';

  @override
  String get loginAlreadyHaveAccount => 'ஏற்கனவே கணக்கு உள்ளதா? ';

  @override
  String get loginForgotPassword => 'கடவுச்சொல் மறந்துவிட்டதா?';

  @override
  String get loginOr => 'அல்லது';

  @override
  String get loginContinueWithMobile => 'மொபைலுடன் தொடர்க';

  @override
  String get loginContinueWithGoogle => 'Google-உடன் தொடர்க';

  @override
  String get loginMobileLoginTitle => 'மொபைல் உள்நுழைவு';

  @override
  String get loginMobileLoginSubtitle =>
      'தொடர உங்கள் தொலைபேசி எண்ணை உள்ளிடவும்';

  @override
  String get loginCountryCodeShortLabel => 'குறியீடு';

  @override
  String get loginContinue => 'தொடர்க';

  @override
  String get loginSendViaSms => 'SMS மூலம் அனுப்பு';

  @override
  String get loginSendViaWhatsApp => 'WhatsApp மூலம் அனுப்பு';

  @override
  String get loginVerifyOtpTitle => 'OTP சரிபார்க்கவும்';

  @override
  String get loginVerify => 'சரிபார்க்க';

  @override
  String loginResendCodeIn(String time) {
    return '$time நேரத்தில் குறியீட்டை மீண்டும் அனுப்பு';
  }

  @override
  String get loginDidntReceiveCode => 'குறியீடு வரவில்லையா? ';

  @override
  String get loginResend => 'மீண்டும் அனுப்பு';

  @override
  String get loginResendViaSms => 'SMS மூலம் மீண்டும் அனுப்பு';

  @override
  String get loginResendViaWhatsApp => 'WhatsApp மூலம் மீண்டும் அனுப்பு';

  @override
  String get loginOtpError => 'சரியான 4 இலக்க OTP ஐ உள்ளிடவும்';

  @override
  String get loginResendSuccess =>
      'குறியீடு வெற்றிகரமாக மீண்டும் அனுப்பப்பட்டது!';

  @override
  String get loginResendSmsSuccess =>
      'குறியீடு SMS மூலம் மீண்டும் அனுப்பப்பட்டது.';

  @override
  String get loginResendWhatsAppSuccess =>
      'குறியீடு WhatsApp மூலம் மீண்டும் அனுப்பப்பட்டது.';

  @override
  String get loginResendFailed =>
      'குறியீட்டை மீண்டும் அனுப்ப முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get loginForgotPasswordTitle => 'கடவுச்சொல் மறந்துவிட்டது';

  @override
  String get loginForgotPasswordSubtitle =>
      'உங்கள் கணக்குடன் இணைக்கப்பட்ட மின்னஞ்சலை உள்ளிடவும். கடவுச்சொல்லை மீட்டமைக்க சரிபார்ப்பு குறியீடு அனுப்பப்படும்.';

  @override
  String get loginForgotPasswordSent =>
      'உங்கள் மின்னஞ்சலுக்கு கடவுச்சொல் மீட்டமைப்பு இணைப்பை அனுப்பியுள்ளோம்.';

  @override
  String get loginSendResetLink => 'மீட்டமைப்பு இணைப்பை அனுப்பு';

  @override
  String get loginBackToLogin => 'உள்நுழைவுக்கு திரும்பு';

  @override
  String get loginEmailLabel => 'மின்னஞ்சல்';

  @override
  String get loginEmailHintFull => 'உங்கள் மின்னஞ்சலை உள்ளிடவும்';

  @override
  String get loginEmailRequired => 'உங்கள் மின்னஞ்சல் முகவரியை உள்ளிடவும்.';

  @override
  String get signupSelectOption => 'ஒரு விருப்பத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get signupNoOptions => 'விருப்பங்கள் எதுவும் கிடைக்கவில்லை.';

  @override
  String get signupSearchOptions => 'விருப்பங்களைத் தேடவும்';

  @override
  String get signupChooseFile => 'கோப்பைத் தேர்ந்தெடுக்கவும்';

  @override
  String get signupFileSize =>
      '1 பைட் முதல் 10 MB வரையிலான கோப்பைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get signupAccountCreated =>
      'உங்கள் கணக்கு உருவாக்கப்பட்டது. உங்கள் நிறுவனம் கோரும் சரிபார்ப்பை முடித்து, பின்னர் உள்நுழையவும்.';

  @override
  String get signupSmsInstructions =>
      'உங்கள் தொலைபேசிக்கு அனுப்பப்பட்ட சரிபார்ப்புக் குறியீட்டை உள்ளிடவும்.';

  @override
  String get signupSmsCode => 'சரிபார்ப்புக் குறியீடு';

  @override
  String get signupPhoneVerified =>
      'உங்கள் தொலைபேசி எண் சரிபார்க்கப்பட்டது. உங்கள் நிறுவனத்தின் ஒப்புதல் தேவைப்பட்டால், உள்நுழைவதற்கு முன் காத்திருக்கவும்.';

  @override
  String get loginSignUpTitle => 'பதிவு செய்க';

  @override
  String get loginEmailHintId => 'உங்கள் மின்னஞ்சல் ஐடியை உள்ளிடவும்';

  @override
  String get loginSignupUsernameLabel => 'பயனர் பெயர்';

  @override
  String get loginSignupUsernameHint => 'உங்கள் பயனர் பெயரை உள்ளிடவும்';

  @override
  String get loginRequiredError => '*தேவையானது';

  @override
  String get loginPhoneNumberShortHint => '92726-05921';

  @override
  String get loginSetPasswordLabel => 'கடவுச்சொல் அமை';

  @override
  String get loginRegister => 'பதிவு செய்';

  @override
  String get loginGoBack => 'திரும்பு';

  @override
  String get loginShowPassword => 'கடவுச்சொல்லை காட்டு';

  @override
  String get loginHidePassword => 'கடவுச்சொல்லை மறை';

  @override
  String loginEnterFieldHint(String field) {
    return '$field உள்ளிடவும்';
  }

  @override
  String loginOtpVerifySubtitle(String phone) {
    return 'உங்கள் $phone க்கு அனுப்பப்பட்ட 4 இலக்க குறியீட்டை உள்ளிடவும்';
  }

  @override
  String loginOtpVerifyWhatsAppSubtitle(String phone) {
    return 'உங்கள் $phone க்கு WhatsApp மூலம் அனுப்பப்பட்ட 4 இலக்க குறியீட்டை உள்ளிடவும்';
  }

  @override
  String get welcomeMessage => 'Cortex-க்கு வரவேற்கிறோம்';

  @override
  String get courseLibraryTitle => 'Cortex';

  @override
  String get courseLibrarySubtitle => 'பாடநூல் நூலகம்';

  @override
  String get course_1_title => 'Flutter அடிப்படைகள்';

  @override
  String get course_1_description =>
      'செய்முறை திட்டங்கள் மற்றும் நிஜ உலக உதாரணங்களுடன் Flutter மேம்பாட்டின் அடிப்படைகளைக் கற்றுக்கொள்ளுங்கள்.';

  @override
  String get course_2_title => 'மேம்பட்ட நிலை மேலாண்மை';

  @override
  String get course_2_description =>
      'Provider, Riverpod, மற்றும் Bloc உள்ளிட்ட நிலை மேலாண்மை முறைகளை ஆழமாகப் படிக்கவும்.';

  @override
  String get course_3_title => 'தனிப்பயன் அனிமேஷன்கள்';

  @override
  String get course_3_description =>
      'Flutter அனிமேஷன் கட்டமைப்பைப் பயன்படுத்தி அற்புதமான அனிமேஷன்களை உருவாக்கவும்.';

  @override
  String get course_4_title => 'Firebase ஒருங்கிணைப்பு';

  @override
  String get course_4_description =>
      'Firebase அங்கீகாரம், Firestore மற்றும் கிளவுட் செயல்பாடுகளுடன் தயாரிப்புக்கான பயன்பாடுகளை உருவாக்கவும்.';

  @override
  String get course_5_title => 'சோதனை உத்திகள்';

  @override
  String get course_5_description =>
      'Flutter பயன்பாடுகளுக்கான விரிவான யூனிட் மற்றும் ஒருங்கிணைப்பு சோதனைகளை எழுதவும்.';

  @override
  String get course_6_title => 'செயல்திறன் மேம்படுத்தல்';

  @override
  String get course_6_description =>
      'அனைத்து சாதனங்களிலும் மென்மையான 60fps செயல்திறனுக்காக உங்கள் Flutter பயன்பாடுகளை மேம்படுத்தவும்.';

  @override
  String get labelStart => 'தொடங்கு';

  @override
  String get labelContinue => 'தொடரவும்';

  @override
  String get labelRetry => 'மீண்டும் முயற்சி செய்';

  @override
  String get labelLoading => 'ஏற்றுகிறது...';

  @override
  String get labelGeneral => 'பொதுவானவை';

  @override
  String filterBy(String name) {
    return '$name மூலம் வடிகட்டவும்';
  }

  @override
  String get labelProgress => 'முன்னேற்றம்';

  @override
  String get labelResume => 'மீண்டும் தொடங்கு';

  @override
  String get labelPause => 'இடைநிறுத்து';

  @override
  String get labelPaused => 'இடைநிறுத்தப்பட்டது';

  @override
  String get labelResumeDownload => 'பதிவிறக்கத்தை மீண்டும் தொடங்கு';

  @override
  String get labelDownloading => 'பதிவிறக்குகிறது';

  @override
  String get labelDownloadAttachment => 'இணைப்பைப் பதிவிறக்கு';

  @override
  String get labelViewDownloadedFile => 'பதிவிறக்கப்பட்ட கோப்பைக் காண்க';

  @override
  String get labelCourseProgress => 'பாட முன்னேற்றம்';

  @override
  String get labelPageLoadProgress => 'பக்க ஏற்றத்தின் முன்னேற்றம்';

  @override
  String get homeHeaderTitle => 'BrightMinds Academy';

  @override
  String get todayScheduleTitle => 'இன்றைய அட்டவணை';

  @override
  String get viewAllAction => 'அனைத்தையும் காண்க';

  @override
  String get nowAndNextSection => 'இப்போது & அடுத்து';

  @override
  String get deadlinesSection => 'கெடு தேதிகள்';

  @override
  String get upcomingTestsSection => 'வரவிருக்கும் தேர்வுகள்';

  @override
  String get laterTodaySection => 'இன்று பின்னர்';

  @override
  String get topLearnersTitle => 'சிறந்த கற்பவர்கள்';

  @override
  String get updatesAnnouncementsTitle => 'புதுப்பிப்புகள் & அறிவிப்புகள்';

  @override
  String get quickAccessTitle => 'விரைவு அணுகல்';

  @override
  String get greetingMorning => 'காலை வணக்கம்';

  @override
  String get greetingAfternoon => 'மதிய வணக்கம்';

  @override
  String get greetingEvening => 'மாலை வணக்கம்';

  @override
  String get shortcutRecordings => 'பதிவுகள்';

  @override
  String get shortcutPractice => 'பயிற்சி';

  @override
  String get shortcutTests => 'தேர்வுகள்';

  @override
  String get shortcutNotes => 'குறிப்புகள்';

  @override
  String get shortcutAskDoubt => 'சந்தேகம் கேள்';

  @override
  String get shortcutSchedule => 'அட்டவணை';

  @override
  String get learningPerformanceTitle => 'கற்றல் செயல்திறன்';

  @override
  String get profileLearningSnapshotTitle => 'உங்கள் கற்றல் ஒரு பார்வையில்';

  @override
  String get profileActiveCoursesTitle => 'உங்கள் தற்போதைய பாடங்கள்';

  @override
  String get profileRecentLearningTitle => 'உங்கள் சமீபத்திய கற்றல்';

  @override
  String get profileAccountSettingsTitle => 'கணக்கு மற்றும் விருப்பங்கள்';

  @override
  String get profileEditProfile => 'சுயவிவரத்தைத் திருத்து';

  @override
  String get profileNotifications => 'அறிவிப்புகள்';

  @override
  String get notificationsLiveClassReminders => 'நேரலை வகுப்பு நினைவூட்டல்கள்';

  @override
  String get notificationsLiveClassRemindersDesc =>
      'உங்கள் நேரலை வகுப்புகள் தொடங்கும் முன் அறிவிப்பைப் பெறவும்';

  @override
  String get notificationsTestAssessmentAlerts =>
      'தேர்வு மற்றும் மதிப்பீட்டு விழிப்பூட்டல்கள்';

  @override
  String get notificationsTestAssessmentAlertsDesc =>
      'வரவிருக்கும் தேர்வுகள் மற்றும் கெடு தேதிகளுக்கான நினைவூட்டல்கள்';

  @override
  String get notificationsAnnouncementsUpdates =>
      'அறிவிப்புகள் மற்றும் புதுப்பிப்புகள்';

  @override
  String get notificationsAnnouncementsUpdatesDesc =>
      'முக்கியமான செய்திகள் மற்றும் தள புதுப்பிப்புகள்';

  @override
  String get notificationsAchievementsBadges => 'சாதனைகள் மற்றும் பேட்ஜ்கள்';

  @override
  String get notificationsAchievementsBadgesDesc =>
      'நீங்கள் சாதனைகளைப் பெறும்போது கொண்டாடவும்';

  @override
  String get notificationsStateOn => 'ஆன்';

  @override
  String get notificationsStateOff => 'ஆஃப்';

  @override
  String get profileCertificates => 'உங்கள் சான்றிதழ்கள்';

  @override
  String get profileLogout => 'வெளியேறு';

  @override
  String get logoutConfirmationTitle => 'வெளியேறவா?';

  @override
  String get logoutConfirmationMessage =>
      'உங்கள் கணக்கை அணுக மீண்டும் உள்நுழைய வேண்டும்';

  @override
  String get logoutButtonLabel => 'வெளியேறு';

  @override
  String get certificatesEmptyPaidNewDesc =>
      'இன்னும் சான்றிதழ்கள் கிடைக்கவில்லை';

  @override
  String get certificatesLockedBadge => 'திறக்க பாடத்தை முடிக்கவும்';

  @override
  String get certificatesUnlockedBadge => 'முடித்ததற்கான சான்றிதழ்';

  @override
  String get certificatesCourseProgress => 'பாட முன்னேற்றம்';

  @override
  String get certificatesKeepGoing =>
      'உங்கள் சான்றிதழைத் திறக்க தொடர்ந்து செல்லுங்கள்';

  @override
  String get certificatesContinueCourse => 'பாடத்தைத் தொடரவும்';

  @override
  String certificatesCompletedOn(String date) {
    return '$date அன்று முடிக்கப்பட்டது';
  }

  @override
  String get certificatesCertificateId => 'சான்றிதழ் ஐடி';

  @override
  String get certificatesViewCertificate => 'சான்றிதழைக் காண்க';

  @override
  String get certificatesDownload => 'பதிவிறக்கு';

  @override
  String get certificatesPreviewTitle => 'சான்றிதழ் முன்னோட்டம்';

  @override
  String get certificatesShareAchievementTitle => 'உங்கள் சாதனையைப் பகிரவும்';

  @override
  String get certificatesShareAchievementDescription =>
      'உங்கள் சாதனையை வெளிப்படுத்த இந்த சான்றிதழைப் பதிவிறக்கவும் அல்லது பகிரவும்';

  @override
  String get certificatesShare => 'பகிர்';

  @override
  String get certificatesHelpText =>
      'இந்த சான்றிதழ் டிஜிட்டல் முறையில் கையொப்பமிடப்பட்டுள்ளது மற்றும் சான்றிதழ் ஐடியைப் பயன்படுத்தி சரிபார்க்கலாம்';

  @override
  String get certificatesCertificateOfCompletion => 'முடித்ததற்கான சான்றிதழ்';

  @override
  String get certificatesCertifyLine => 'இது சான்றளிப்பது என்னவென்றால்';

  @override
  String get certificatesCompletedCourseLine =>
      'பாடத்தை வெற்றிகரமாக முடித்துள்ளார்';

  @override
  String certificatesAwardedOn(String date) {
    return '$date அன்று வழங்கப்பட்டது';
  }

  @override
  String get certificatesVerified => 'சரிபார்க்கப்பட்டது';

  @override
  String get activityStatusStarted => 'தொடங்கப்பட்டது';

  @override
  String activityScoreLabel(int score) {
    return 'மதிப்பெண்: $score%';
  }

  @override
  String activityProgressLabel(int progress) {
    return 'இதுவரை $progress% பார்க்கப்பட்டது';
  }

  @override
  String get profileTabTitle => 'சுயவிவரம்';

  @override
  String profileMembershipLabel(String date) {
    return '$date முதல் எங்களுடன் கற்கிறீர்கள்';
  }

  @override
  String get latestActivityLabel => 'சமீபத்திய செயல்பாடு';

  @override
  String streakMomentumLabel(int days) {
    return '$days நாள் தொடர்ச்சி';
  }

  @override
  String weeklyHoursLabel(String hours) {
    return 'இந்த வாரம் $hours மணி';
  }

  @override
  String get lessonsFinishedLabel => 'பாடங்கள்';

  @override
  String get testsAttemptedLabel => 'தேர்வுகள்';

  @override
  String get assessmentsDoneLabel => 'மதிப்பீடுகள்';

  @override
  String get strongestSubjectLabel => 'நீங்கள் இதில் வலுவாக உள்ளீர்கள்';

  @override
  String get weakSubjectLabel => 'இங்கு கவனம் தேவை';

  @override
  String get noActivityTitle => 'இன்னும் ஆய்வு செயல்பாடு இல்லை';

  @override
  String get noActivitySubtitle =>
      'வேகத்தை உருவாக்க ஒரு அமர்வுடன் தொடங்குங்கள்';

  @override
  String get allCaughtUpTitle => 'அனைத்தும் முடிந்தது!';

  @override
  String get noScheduledActivitiesSubtitle =>
      'தற்போது திட்டமிடப்பட்ட செயல்பாடுகள் எதுவும் இல்லை';

  @override
  String get liveLabel => 'நேரலை';

  @override
  String get importantLabel => 'முக்கியம்';

  @override
  String testTypeLabel(String type) {
    return '$type தேர்வு';
  }

  @override
  String get achievementsLabel => 'சாதனைகள்';

  @override
  String moreBadgesLabel(int count) {
    return 'மேலும் $count';
  }

  @override
  String get drawerMenuTitle => 'பட்டியல்';

  @override
  String get drawerBookmark => 'புக்மார்க்';

  @override
  String get drawerPosts => 'அறிவிப்புகள்';

  @override
  String get drawerAnalytics => 'பகுப்பாய்வு';

  @override
  String get drawerForum => 'விவாத மன்றம்';

  @override
  String get drawerDoubts => 'சந்தேகங்கள்';

  @override
  String get drawerCustomExam => 'தனிப்பயன் தேர்வு';

  @override
  String get drawerOfflineExams => 'ஆஃப்லைன் தேர்வுகள்';

  @override
  String get drawerMyResults => 'எனது முடிவுகள்';

  @override
  String get drawerBrilliantPalaAnnouncements => 'அறிவிப்புகள்';

  @override
  String get announcementsEmpty => 'அறிவிப்பு இல்லை';

  @override
  String get announcementsColumnSerial => 'வ.எண்';

  @override
  String get announcementsColumnAction => 'செயல்';

  @override
  String announcementsPageSelectedSemantics(int page) {
    return 'பக்கம் $page, தேர்ந்தெடுக்கப்பட்டது';
  }

  @override
  String announcementsPageSemantics(int page) {
    return 'பக்கம் $page';
  }

  @override
  String get announcementsSkeletonSubject => 'அறிவிப்பு தலைப்பு ஏற்றப்படுகிறது';

  @override
  String get drawerLiveClasses => 'நேரடி வகுப்புகள்';

  @override
  String get liveClassesTitle => 'நேரடி வகுப்புகள்';

  @override
  String get liveClassesCalendarView => 'நாட்காட்டி காட்சி';

  @override
  String get liveClassesCalendarSubtitle =>
      'தேதி வாரியாக வகுப்புகளைப் பார்க்க நாட்காட்டிக்கு மாறவும்';

  @override
  String get liveClassesToggleCalendarSemantics => 'நாட்காட்டி காட்சியை மாற்று';

  @override
  String get liveClassesNoClassesFound => 'வகுப்புகள் எதுவும் காணப்படவில்லை';

  @override
  String get liveClassesFilterAll => 'அனைத்தும்';

  @override
  String get liveClassesFilterLive => 'நேரலை';

  @override
  String get liveClassesFilterUpcoming => 'வரவிருப்பவை';

  @override
  String get liveClassesFilterCompleted => 'முடிந்தவை';

  @override
  String get liveClassesFilterCancelled => 'ரத்து செய்யப்பட்டவை';

  @override
  String get liveClassesNoClassesScheduledForDay =>
      'இந்த நாளில் வகுப்புகள் எதுவும் திட்டமிடப்படவில்லை';

  @override
  String liveClassesDurationMins(Object minutes) {
    return '$minutes நிமிடங்கள்';
  }

  @override
  String get liveClassesListSemanticsLabel => 'நேரலை வகுப்புகள் பட்டியல்';

  @override
  String get liveClassesAgendaSemanticsLabel =>
      'நேரலை வகுப்புகள் நிகழ்ச்சி நிரல்';

  @override
  String get noDownloadedExamAvailable =>
      'பதிவிறக்கம் செய்யப்பட்ட தேர்வு எதுவும் இல்லை';

  @override
  String get drawerReports => 'அறிக்கைகள்';

  @override
  String get drawerMyReport => 'எனது அறிக்கை';

  @override
  String get drawerMessages => 'செய்திகள்';

  @override
  String get notes => 'குறிப்புகள்';

  @override
  String get messagesTitle => 'செய்திகள்';

  @override
  String get couldNotOpenLink => 'இணைப்பைத் திறக்க முடியவில்லை';

  @override
  String get drawerProfile => 'சுயவிவரம்';

  @override
  String get drawerSettings => 'பயன்பாட்டு அமைப்புகள்';

  @override
  String get drawerLoginActivity => 'உள்நுழைவு செயல்பாடு';

  @override
  String get drawerLogout => 'வெளியேறு';

  @override
  String get drawerPrivacy => 'தனியுரிமைக் கொள்கை';

  @override
  String get drawerThemeLight => 'ஒளி பயன்முறை';

  @override
  String get drawerThemeDark => 'இருண்ட பயன்முறை';

  @override
  String drawerVersion(String version) {
    return 'பதிப்பு - $version';
  }

  @override
  String get studyTabTitle => 'படிப்பு';

  @override
  String get studySearchHint => 'பாடங்களைத் தேடுங்கள்';

  @override
  String get studyYourCoursesTitle => 'உங்கள் பாடங்கள்';

  @override
  String get studyLessonsTitle => 'பாடங்கள்';

  @override
  String get noCoursesAvailable => 'பாடநெறிகள் கிடைக்கவில்லை';

  @override
  String get selectExamToViewQuestions =>
      'கேள்வித் தாள்களைக் காண ஒரு தேர்வைத் தேர்ந்தெடுக்கவும்';

  @override
  String get filterVideo => 'வீடியோக்கள்';

  @override
  String get filterAssessment => 'மதிப்பீடுகள்';

  @override
  String get filterTest => 'தேர்வுகள்';

  @override
  String get filterNotes => 'குறிப்புகள்';

  @override
  String get filterAttachment => 'இணைப்புகள்';

  @override
  String get resumeStudyHeader => 'படிப்பை தொடரவும்';

  @override
  String get labelCompleted => 'முடிக்கப்பட்டது';

  @override
  String get errorGenericTitle => 'ஏதோ தவறு நடந்துவிட்டது';

  @override
  String get errorGenericMessage =>
      'தரவை ஏற்ற முடியவில்லை. உங்கள் இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorLessonLoad =>
      'பாடத்தை ஏற்ற முடியவில்லை. உங்கள் இணைப்பைச் சரிபார்க்கவும்.';

  @override
  String errorLoadingLesson(String error) {
    return 'பாடத்தை ஏற்றுவதில் பிழை: $error';
  }

  @override
  String get noQuestionsFound => 'கேள்விகள் எதுவும் காணப்படவில்லை.';

  @override
  String get semanticExamStatistics => 'தேர்வு புள்ளிவிவரங்கள்';

  @override
  String get semanticMarksPerQuestion => 'ஒவ்வொரு கேள்விக்கும் மதிப்பெண்கள்';

  @override
  String get semanticExamTimeline => 'தேர்வு காலக்கோடு';

  @override
  String get lessonNotFound => 'பாடம் காணப்படவில்லை';

  @override
  String get labelLessonsPlural => 'பாடங்கள்';

  @override
  String get labelContentsPlural => 'உள்ளடக்கங்கள்';

  @override
  String get curriculumBackButton => 'பின்செல்';

  @override
  String get commonCloseButton => 'மூடு';

  @override
  String curriculumChaptersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count அத்தியாயங்கள்',
      one: '1 அத்தியாயம்',
    );
    return '$_temp0';
  }

  @override
  String courseContentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count உள்ளடக்கங்கள்',
      one: '1 உள்ளடக்கம்',
    );
    return '$_temp0';
  }

  @override
  String openCourse(String title) {
    return 'பாடத்தைத் திற: $title';
  }

  @override
  String get filterAll => 'அனைத்தும்';

  @override
  String get curriculumLessonsLabel => 'பாடங்கள்';

  @override
  String get curriculumAssessmentsLabel => 'மதிப்பீடுகள்';

  @override
  String curriculumTestsCompletedLabel(Object count) {
    return '$count தேர்வுகள் முடிக்கப்பட்டன';
  }

  @override
  String chapterIndexLabel(int index, String title) {
    return 'அத்தியாயம் $index: $title';
  }

  @override
  String chapterMetadata(
    int lessons,
    String lessonsLabel,
    int assessments,
    String assessmentsLabel,
  ) {
    return '$lessons $lessonsLabel · $assessments $assessmentsLabel';
  }

  @override
  String get statusLocked => 'பூட்டப்பட்டது';

  @override
  String get statusInProgress => 'செயல்பாட்டில் உள்ளது';

  @override
  String get statusCompleted => 'முடிக்கப்பட்டது';

  @override
  String get chapterStatusRunning => 'இயங்குகிறது';

  @override
  String get chapterStatusUpcoming => 'வரவிருக்கிறது';

  @override
  String get chapterStatusHistory => 'வரலாறு';

  @override
  String get chapterTypeVideo => 'வீடியோ பாடம்';

  @override
  String get chapterTypePdf => 'PDF குறிப்புகள்';

  @override
  String get chapterTypeAssessment => 'பயிற்சி மதிப்பீடு';

  @override
  String get chapterTypeTest => 'தேர்வு';

  @override
  String get chapterTypeLiveStream => 'நேரலை ஸ்ட்ரீம்';

  @override
  String get chapterTypeEmbed => 'உட்பொதி உள்ளடக்கம்';

  @override
  String get chapterTypeNotes => 'குறிப்புகள்';

  @override
  String get chapterTypeAttachment => 'இணைப்பு';

  @override
  String get chapterTypeAssignment => 'ஒப்படைப்பு';

  @override
  String get chapterTypeUnknown => 'தெரியவில்லை';

  @override
  String get chapterNoContent => 'உள்ளடக்கம் இல்லை';

  @override
  String get chapterNotFound => 'அத்தியாயம் காணவில்லை';

  @override
  String lessonXofY(int index, int total) {
    return 'பாடம் $index / $total';
  }

  @override
  String get lessonBookmarkAdd => 'புக்மார்க்கைச் சேர்';

  @override
  String get lessonBookmarkRemove => 'புக்மார்க்கை அகற்று';

  @override
  String get lessonDownload => 'பதிவிறக்கு';

  @override
  String get lessonMarkCompleted => 'முடிந்ததாகக் குறிக்கவும்';

  @override
  String get lessonMoreActions => 'கூடுதல் செயல்கள்';

  @override
  String get navigationPrevious => 'முந்தையது';

  @override
  String get navigationNext => 'அடுத்தது';

  @override
  String openDetailedLesson(String title) {
    return 'பாடத்தைத் திற: $title';
  }

  @override
  String openChatSession(String title) {
    return 'அரட்டையைத் திற: $title';
  }

  @override
  String get videoLessonTabNotes => 'குறிப்புகள்';

  @override
  String get videoLessonTabTranscript => 'டிரான்ஸ்கிரிப்ட்';

  @override
  String get videoLessonSyncToVideo => 'வீடியோவுடன் ஒத்திசை';

  @override
  String get videoLessonTabAskDoubt => 'சந்தேகம் கேள்';

  @override
  String get videoLessonTabAiSupport => 'AI-யிடம் கேட்க';

  @override
  String get videoLessonLectureNotes => 'விரிவுரை குறிப்புகள்';

  @override
  String get videoLessonDownloadPdf => 'PDF பதிவிறக்கு';

  @override
  String get videoLessonKeyFormula => 'முக்கிய சூத்திரம்';

  @override
  String get videoLessonTranscript => 'வீடியோ டிரான்ஸ்கிரிப்ட்';

  @override
  String get videoLessonContinueNext => 'அடுத்த பாடத்திற்குத் தொடரவும்';

  @override
  String get videoLessonAskYourDoubt => 'உங்கள் சந்தேகத்தைக் கேளுங்கள்';

  @override
  String get videoLessonDoubtDescription =>
      'இந்த விரிவுரையைப் பற்றி ஏதேனும் கேள்வி உள்ளதா? எங்கள் நிபுணர் 24 மணி நேரத்திற்குள் பதிலளிப்பார்.';

  @override
  String get videoLessonRecentDoubts => 'சமீபத்திய சந்தேகங்கள்';

  @override
  String get videoLessonPostYourDoubt => 'உங்கள் சந்தேகத்தை பதிவு செய்யவும்';

  @override
  String get videoLessonDoubtHint => 'உங்கள் கேள்வியை இங்கே தட்டச்சு செய்க...';

  @override
  String videoLessonCharacterCount(int current, int max) {
    return '$current/$max எழுத்துக்கள்';
  }

  @override
  String get videoLessonSubmitDoubt => 'சந்தேகத்தை சமர்ப்பி';

  @override
  String get videoLessonPending => 'நிலுவையில் உள்ளது';

  @override
  String get videoLessonAiHint =>
      'இந்த விரிவுரையைப் பற்றி AI-யிடம் எதையும் கேளுங்கள்...';

  @override
  String get videoLessonTabMcq => 'பயிற்சி வினாக்கள்';

  @override
  String get videoMcqGenerating =>
      'AI மூலம் பயிற்சி வினாக்கள் உருவாக்கப்படுகின்றன...';

  @override
  String get videoMcqRetry => 'மீண்டும் முயற்சி செய்';

  @override
  String get videoMcqNoQuestionsGenerated => 'வினாக்கள் உருவாக்கப்படவில்லை';

  @override
  String get videoMcqNoQuestionsDesc =>
      'இந்த வீடியோ பாடத்திற்கு பயிற்சி வினாக்கள் இன்னும் கிடைக்கவில்லை.';

  @override
  String get videoMcqFailedToLoad =>
      'பயிற்சி வினாக்களைப் பெற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get videoAiGreeting =>
      'வணக்கம்! நான் உங்கள் AI கற்றல் உதவியாளர். இந்த விரிவுரையைப் பற்றி எது வேண்டுமானாலும் கேட்கலாம்!';

  @override
  String get videoTranscodingProcessing =>
      'இந்த வீடியோ தற்போது செயலாக்கப்பட்டு வருகிறது. சிறிது நேரம் கழித்து மீண்டும் பார்க்கவும்.';

  @override
  String get videoProcessingTitle => 'வீடியோ செயலாக்கப்படுகிறது';

  @override
  String get videoAiThinking => 'சிந்திக்கிறது';

  @override
  String get videoAiError =>
      'மன்னிக்கவும், உங்கள் கோரிக்கையைச் செயலாக்கும்போது பிழை ஏற்பட்டது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get videoAiSessionError =>
      'AI அமர்வைத் தொடங்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get videoMcqSessionError =>
      'வினாடி வினாவைத் தொடங்க AI அமர்வைப் பெற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get videoMcqPracticeQuizTitle => 'AI பயிற்சி வினாடி வினா';

  @override
  String get videoMcqPracticeQuizSubtitle =>
      'இந்த வீடியோ பாடத்திற்கு ஏற்ப பல்தேர்வு வினாக்களை உருவாக்குங்கள்.';

  @override
  String get videoMcqGenerateButton => 'வினாக்களை உருவாக்கு';

  @override
  String get videoMcqSeeHint => 'குறிப்பைப் பார்';

  @override
  String get videoMcqHideHint => 'குறிப்பை மறை';

  @override
  String get videoMcqExplanation => 'விளக்கம்';

  @override
  String get videoMcqQuizCompleted => 'வினாடி வினா முடிந்தது!';

  @override
  String get videoMcqRetakeQuiz => 'மீண்டும் வினாடி வினா செய்';

  @override
  String get videoMcqBack => 'பின்செல்';

  @override
  String get videoMcqQuizOptions => 'வினாடி வினா விருப்பங்கள்';

  @override
  String get videoMcqDifficultyLevel => 'கடினத்தன்மை நிலை';

  @override
  String get videoMcqApplyOptions => 'விருப்பங்களைப் பயன்படுத்து';

  @override
  String videoMcqQuestionsCount(int count) {
    return '$count வினாக்கள்';
  }

  @override
  String get videoMcqDifficultyEasy => 'எளிது';

  @override
  String get videoMcqDifficultyMedium => 'நடுத்தரம்';

  @override
  String get videoMcqDifficultyHard => 'கடினம்';

  @override
  String get videoMcqPreviousQuestion => 'முந்தைய வினா';

  @override
  String get videoMcqNextQuestion => 'அடுத்த வினா';

  @override
  String get videoMcqPracticeTestHeading => 'பயிற்சித் தேர்வு';

  @override
  String videoMcqAnsweredCount(int count) {
    return '$count பதிலளிக்கப்பட்டது';
  }

  @override
  String get videoMcqCheckAnswer => 'பதிலை சரிபார்க்கவும்';

  @override
  String get videoMcqPrevious => 'முந்தையது';

  @override
  String get videoMcqNext => 'அடுத்தது';

  @override
  String get videoMcqCorrect => 'சரியானது!';

  @override
  String get videoMcqIncorrect => 'தவறானது';

  @override
  String get videoMcqQuestionsPaletteTitle => 'வினாக்கள்';

  @override
  String get videoAiSendMessage => 'செய்தி அனுப்பு';

  @override
  String get videoAiSenderAi => 'AI';

  @override
  String get videoAiSenderYou => 'நீங்கள்';

  @override
  String videoAiChatMessageSemantic(
    String sender,
    String message,
    String time,
  ) {
    return '$sender: $message, $time';
  }

  @override
  String videoAiLoadingSemantic(String sender, String status) {
    return '$sender, $status';
  }

  @override
  String videoMcqScoreSummary(int correct, int total, int percentage) {
    return '$total-இல் $correct சரியானவை ($percentage%)';
  }

  @override
  String get testExit => 'தேர்விலிருந்து வெளியேறு';

  @override
  String testTimeLeft(Object time) {
    return '$time மீதமுள்ளது';
  }

  @override
  String testQuestionXofY(int index, int total) {
    return 'கேள்வி $index / $total';
  }

  @override
  String get testSaved => 'சேமிக்கப்பட்டது';

  @override
  String get testMarked => 'குறிக்கப்பட்டது';

  @override
  String get testMarkForReview => 'மதிப்பாய்வுக்கு குறிக்கவும்';

  @override
  String get testSkipQuestion => 'இந்தக் கேள்வியைத் தவிர்க்கவும்';

  @override
  String get testExplicitlySkipped => 'தேர்வு செய்து தவிர்த்தது';

  @override
  String get testClearResponse => 'பதிலை அழி';

  @override
  String get testPrevious => 'முந்தையது';

  @override
  String get testNext => 'அடுத்தது';

  @override
  String get testFinish => 'முடித்துவிடு';

  @override
  String testViewAllQuestions(Object answered, Object total) {
    return 'அனைத்து கேள்விகளையும் காண்க ($answered/$total பதிலளிக்கப்பட்டது)';
  }

  @override
  String get testViewAllQuestionsShort => 'அனைத்து கேள்விகளையும் காண்க';

  @override
  String get testCompleteTitle => 'தேர்வு முடிந்தது!';

  @override
  String get testCompleteSubtitle =>
      'சிறந்த வேலை! நீங்கள் பயிற்சி தேர்வை முடித்துவிட்டீர்கள்.';

  @override
  String get testRetake => 'தேர்வை மீண்டும் எழுது';

  @override
  String get testBackToChapter => 'அத்தியாயத்திற்குத் திரும்பு';

  @override
  String testScorePercentage(Object percentage) {
    return '$percentage%';
  }

  @override
  String testScoreSummary(Object correct, Object total) {
    return '$total-ல் $correct சரியானவை';
  }

  @override
  String get testPaletteTitle => 'உங்கள் பதில்களை மதிப்பாய்வு செய்யவும்';

  @override
  String testPaletteAnsweredCount(Object answered, Object total) {
    return '$total-ல் $answered பதிலளிக்கப்பட்டது';
  }

  @override
  String get testStatusNotVisited => 'பதிலளிக்கப்படவில்லை';

  @override
  String get testStatusAnswered => 'பதிலளிக்கப்பட்டது';

  @override
  String get testStatusMarked => 'குறிக்கப்பட்டது';

  @override
  String get testStatusAnsweredMarked =>
      'பதிலளிக்கப்பட்டு மதிப்பாய்வு செய்யப்பட்டது';

  @override
  String testAttemptXofY(int index, int total) {
    return 'முயற்சி $index / $total';
  }

  @override
  String get testSelectAllApply =>
      'பொருந்தக்கூடிய அனைத்தையும் தேர்ந்தெடுக்கவும்';

  @override
  String get testSubmitConfirmationTitle => 'தேர்வை சமர்ப்பிக்கவா?';

  @override
  String testSubmitConfirmationBody(int answered, int total) {
    return 'நீங்கள் $total கேள்விகளில் $answered க்கு பதிலளித்துள்ளீர்கள்.';
  }

  @override
  String testSubmitConfirmationUnanswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கேள்விகள் பதிலளிக்கப்படவில்லை',
      one: '1 கேள்வி பதிலளிக்கப்படவில்லை',
      zero: 'அனைத்து கேள்விகளுக்கும் பதிலளிக்கப்பட்டது',
    );
    return '$_temp0';
  }

  @override
  String get labelCancel => 'ரத்துசெய்';

  @override
  String get labelSubmitNow => 'இப்போதே சமர்ப்பி';

  @override
  String get testSubmittedTitle => 'தேர்வு சமர்ப்பிக்கப்பட்டது!';

  @override
  String get testSubmittedBody =>
      'உங்கள் தேர்வு வெற்றிகரமாக சமர்ப்பிக்கப்பட்டது.';

  @override
  String get testReview => 'மதிப்பாய்வு';

  @override
  String get testReviewAnswers => 'பதில்களை மதிப்பாய்வு செய்யவும்';

  @override
  String get testViewAnalytics => 'பகுப்பாய்வுகளைக் காண்க';

  @override
  String get assessmentCheckAnswer => 'பதிலைச் சரிபார்க்கவும்';

  @override
  String get assessmentCorrect => 'சரியானது!';

  @override
  String get assessmentIncorrect => 'சரியல்ல';

  @override
  String get assessmentTryAgain => 'மீண்டும் முயற்சிக்கவும்';

  @override
  String get assessmentNext => 'அடுத்தது';

  @override
  String get assessmentExplanation => 'விளக்கம்';

  @override
  String get assessmentPracticeComplete => 'பயிற்சி மதிப்பீடு முடிந்தது!';

  @override
  String get assessmentExit => 'மதிப்பீட்டிலிருந்து வெளியேறு';

  @override
  String get assessmentPaletteTitle => 'கேள்வித் தட்டு';

  @override
  String get assessmentUnanswered => 'பதிலளிக்கப்படவில்லை';

  @override
  String get assessmentBackToChapter => 'அத்தியாயத்திற்குத் திரும்பு';

  @override
  String get examReviewTitle => 'தேர்வு மதிப்பாய்வு';

  @override
  String get examReviewFilterWrong => 'தவறு';

  @override
  String get examReviewFilterCorrect => 'சரி';

  @override
  String get examReviewFilterUnanswered => 'பதிலளிக்கப்படவில்லை';

  @override
  String get examReviewCorrectAnswerLabel => 'சரியான பதில்:';

  @override
  String get examReviewYourAnswerLabel => 'உங்கள் பதில்:';

  @override
  String get examReviewFilterAnswered => 'பதிலளிக்கப்பட்டது';

  @override
  String get labelAskDoubt => 'சந்தேகம் கேள்';

  @override
  String get labelComment => 'கருத்து';

  @override
  String get labelReport => 'புகாரளி';

  @override
  String get labelReported => 'புகாரளிக்கப்பட்டது';

  @override
  String get labelOverallSummary => 'ஒட்டுமொத்த சுருக்கம்';

  @override
  String get labelFilter => 'வடிகட்டி:';

  @override
  String get labelAccuracy => 'துல்லியம்';

  @override
  String get labelScore => 'மதிப்பெண்';

  @override
  String get labelTimeTaken => 'எடுத்துக்கொண்ட நேரம்';

  @override
  String get labelPercentile => 'சதவீதம்';

  @override
  String get labelRank => 'தரம்';

  @override
  String get labelPerformance => 'செயல்திறன்';

  @override
  String get labelSubject => 'பாடம்';

  @override
  String get labelAttempted => 'முயற்சிக்கப்பட்டது';

  @override
  String get labelTotalQuestions => 'மொத்த கேள்விகள்';

  @override
  String get performanceExcellent => 'மிகச் சிறப்பு';

  @override
  String get performanceGood => 'நன்று';

  @override
  String get performanceAverage => 'சராசரி';

  @override
  String get performancePoor => 'மோசம்';

  @override
  String get recommendationHigh => 'உயர்';

  @override
  String get recommendationMedium => 'நடுத்தரம்';

  @override
  String get recommendationLow => 'குறைந்த';

  @override
  String get reviewAskDoubtTitle => 'சந்தேகம் கேள்';

  @override
  String get reviewSubmitDoubt => 'சந்தேகத்தை சமர்ப்பி';

  @override
  String get reviewAddCommentTitle => 'கருத்தைச் சேர்';

  @override
  String get reviewPostComment => 'கருத்தைப் பதிவிடு';

  @override
  String get reviewReportIssueTitle => 'சிக்கலைப் புகாரளி';

  @override
  String get reviewSubmitReport => 'புகாரைச் சமர்ப்பி';

  @override
  String get reviewReportReasonRequired =>
      'தொடர ஒரு காரணத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get reviewReportSuccess => 'புகார் வெற்றிகரமாக சமர்ப்பிக்கப்பட்டது';

  @override
  String get reviewReportFailed => 'புகாரைச் சமர்ப்பிக்க முடியவில்லை';

  @override
  String reviewReportIssueWithQuestion(int number) {
    return 'கேள்வி $number இல் ஒரு சிக்கலைப் புகாரளி';
  }

  @override
  String get reviewDescribeDoubtHint =>
      'உங்கள் சந்தேகத்தை இங்கே விவரிக்கவும்...';

  @override
  String get reviewWriteCommentHint => 'உங்கள் கருத்தை எழுதுங்கள்...';

  @override
  String get reviewReportOptionErrorInQuestion => 'கேள்வியில் பிழை';

  @override
  String get reviewReportOptionIncorrectAnswer => 'தவறான பதில்';

  @override
  String get reviewReportOptionNoExplanation => 'விளக்கம் இல்லை';

  @override
  String get reviewReportOptionIncompleteExplanation => 'முழுமையற்ற விளக்கம்';

  @override
  String get reviewReportOptionOthers => 'மற்றவை';

  @override
  String get reviewReportDetailsHint =>
      'கூடுதல் விவரங்கள் (விருப்பத்திற்குரியது)...';

  @override
  String reviewShareThoughtsOnQuestion(int number) {
    return 'கேள்வி $number பற்றி உங்கள் கருத்துகளைப் பகிரவும்';
  }

  @override
  String reviewQuestionLabel(String number) {
    return 'கேள்வி $number';
  }

  @override
  String get examsEmptyStateDesc => 'தற்போது எந்த தேர்வுகளும் இல்லை.';

  @override
  String get customExamTitle => 'விருப்பத் தேர்வு';

  @override
  String get customExamCourseSelectionInfo =>
      'ஒரு பாடநெறியைத் தேர்ந்தெடுத்த பிறகு, பாடங்கள், கடினத்தன்மை நிலை, தேர்வு முறை மற்றும் கேள்விகளின் எண்ணிக்கையை நீங்கள் தேர்ந்தெடுக்கலாம்.';

  @override
  String get customExamLoadingCourse => 'பாடநெறியின் பெயர் ஏற்றப்படுகிறது...';

  @override
  String get customExamSelectedCourse => 'தேர்ந்தெடுக்கப்பட்ட பாடநெறி';

  @override
  String get customExamQuestionType => 'கேள்வி வகை';

  @override
  String get customExamSelectQuestionType =>
      'கேள்விகளின் வகையைத் தேர்ந்தெடுக்கவும்';

  @override
  String get customExamTestMode => 'தேர்வு முறை';

  @override
  String get customExamChooseTestExperience =>
      'தேர்வு அனுபவத்தைத் தேர்வுசெய்யவும்';

  @override
  String get customExamNumberOfQuestions => 'கேள்விகளின் எண்ணிக்கை';

  @override
  String get customExamChooseNumberOfQuestions =>
      'கேள்விகளின் எண்ணிக்கையைத் தேர்வுசெய்யவும்';

  @override
  String get customExamSelectOneOrMoreSubjects =>
      'ஒன்று அல்லது அதற்கு மேற்பட்ட பாடங்களைத் தேர்ந்தெடுக்கவும்';

  @override
  String get customExamSelectDifficultyLevel =>
      'கடினத்தன்மை நிலையைத் தேர்ந்தெடுக்கவும்';

  @override
  String customExamRemoveItem(String item) {
    return '$item ஐ அகற்று';
  }

  @override
  String get reviewEmptyStateMessage =>
      'இந்த வடிகட்டிக்கு கேள்விகள் எதுவும் கிடைக்கவில்லை.';

  @override
  String reviewAnswersTitle(String title) {
    return 'பதில்களை மதிப்பாய்வு செய் - $title';
  }

  @override
  String reviewQuestionCount(int current, int total) {
    return '$total இல் $current';
  }

  @override
  String get settingsAppearanceTitle => 'தோற்றம்';

  @override
  String get settingsPlaybackTitle => 'கற்றல் & இயக்கம்';

  @override
  String get settingsAccessibilityTitle => 'அணுகல்தன்மை';

  @override
  String get settingsLanguageTitle => 'மொழி';

  @override
  String get settingsVideoQuality => 'காணொளி தரம்';

  @override
  String get settingsVideoQualityCaption =>
      'உங்கள் விருப்பமான இயல்புநிலை தரத்தை அமைக்கவும்';

  @override
  String get settingsAutoPlay => 'அடுத்த பாடத்தை தானாக இயக்கு';

  @override
  String get settingsTextSize => 'உரை அளவு';

  @override
  String get settingsHighContrast => 'அதிக முரண்பாடு';

  @override
  String get settingsDescription =>
      'உங்கள் கற்றல் அனுபவத்தைத் தனிப்பயனாக்குங்கள்';

  @override
  String get settingsThemeLightMode => 'ஒளி பயன்முறை';

  @override
  String get settingsThemeDarkMode => 'இருண்ட பயன்முறை';

  @override
  String get settingsThemeSystemDefault => 'கணினி இயல்புநிலை';

  @override
  String get settingsPlaybackDescription => 'பின்னணி தரத்தைத் தேர்வுசெய்க';

  @override
  String get settingsTextSizeDescription => 'வாசிப்பு வசதியைச் சரிசெய்யவும்';

  @override
  String get settingsRecommended => 'பரிந்துரைக்கப்படுகிறது';

  @override
  String get settingsDefault => 'இயல்புநிலை';

  @override
  String get settingsAutoPlaySubtitle => 'அடுத்த பாடத்தை தானாகத் தொடங்கு';

  @override
  String get settingsRememberPlaybackSpeed =>
      'பிளேபேக் வேகத்தை நினைவில் கொள்ளவும்';

  @override
  String get settingsRememberPlaybackSpeedSubtitle =>
      'கடைசியாகப் பயன்படுத்திய வேகத்தில் ஒவ்வொரு வீடியோவையும் தொடங்கவும்';

  @override
  String playbackSpeedRestored(String speed) {
    return '${speed}X வேகத்தில் இயங்குகிறது';
  }

  @override
  String get playbackSpeedReset => 'மீட்டமை';

  @override
  String rememberPlaybackSpeedPrompt(String speed) {
    return 'எதிர்கால வீடியோக்களுக்கு ${speed}X வேகத்தை நினைவில் வைக்கவா?';
  }

  @override
  String get actionYes => 'ஆம்';

  @override
  String get actionNo => 'இல்லை';

  @override
  String get settingsHighContrastSubtitle => 'காட்சி முரண்பாட்டை அதிகரிக்கவும்';

  @override
  String get editProfileTitle => 'சுயவிவரத்தைத் திருத்து';

  @override
  String get editProfileNameLabel => 'முழு பெயர்';

  @override
  String get editProfileNameHint => 'உங்கள் முழு பெயரை உள்ளிடவும்';

  @override
  String get editProfileEmailLabel => 'மின்னஞ்சல்';

  @override
  String get editProfileEmailHint => 'உங்கள் மின்னஞ்சல் முகவரியை உள்ளிடவும்';

  @override
  String get editProfileEmailHelper => 'மின்னஞ்சலை மாற்ற முடியாது';

  @override
  String get editProfilePhoneLabel => 'தொலைபேசி எண்';

  @override
  String get editProfilePhoneHint => 'உங்கள் தொலைபேசி எண்ணை உள்ளிடவும்';

  @override
  String get editProfileSave => 'சேமி';

  @override
  String get editProfileSuccess => 'சுயவிவரம் வெற்றிகரமாக புதுப்பிக்கப்பட்டது';

  @override
  String get editProfileErrorNameEmpty => 'பெயர் காலியாக இருக்கக்கூடாது';

  @override
  String get editProfilePhotoLabel => 'சுயவிவரப் புகைப்படம்';

  @override
  String get editProfileChangePhoto => 'புகைப்படத்தை மாற்று';

  @override
  String get editProfileAvatarSheetTitle => 'சுயவிவரப் படத்தை மாற்றவும்';

  @override
  String get editProfileCamera => 'கேமரா';

  @override
  String get editProfileGallery => 'கேலரி';

  @override
  String get editProfileRemovePhoto => 'புகைப்படத்தை அகற்று';

  @override
  String get storeTabTitle => 'ஸ்டோர்';

  @override
  String get storeSearchHint => 'தயாரிப்புகளைத் தேடுங்கள்';

  @override
  String get storeSearchResultsTitle => 'தேடல் முடிவுகள்';

  @override
  String get storeTrendingTitle => 'தற்போது பிரபலமாக இருப்பவை';

  @override
  String get storeRecommendedTitle => 'உங்களுக்காக பரிந்துரைக்கப்படுகிறது';

  @override
  String get storeShortLessonsTitle => 'அதிகம் பார்க்கப்பட்ட வீடியோக்கள்';

  @override
  String get storePopularTestsTitle => 'பிரபலமான தேர்வுகள்';

  @override
  String get storeStudyTipsTitle => 'கற்றல் குறிப்புகள் & புதுப்பிப்புகள்';

  @override
  String get storeFilterTrending => 'பிரபலமானவை';

  @override
  String get storeFilterRecommended => 'பரிந்துரைக்கப்பட்டவை';

  @override
  String get storeFilterShortLessons => 'குறுகிய பாடங்கள்';

  @override
  String get storeFilterPopular => 'பிரபலமானவை';

  @override
  String get storeFilterStudyTips => 'கற்றல் குறிப்புகள்';

  @override
  String get editProfileFirstNameLabel => 'முதல் பெயர்';

  @override
  String get editProfileFirstNameHint => 'உங்கள் முதல் பெயரை உள்ளிடவும்';

  @override
  String get editProfileLastNameLabel => 'கடைசி பெயர்';

  @override
  String get editProfileLastNameHint => 'உங்கள் கடைசி பெயரை உள்ளிடவும்';

  @override
  String get labelMock => 'மாதிரி';

  @override
  String get labelPractice => 'பயிற்சி';

  @override
  String get forumTitle => 'விவாத மன்றம்';

  @override
  String get forumFilterTitle => 'வடிகட்டிகள்';

  @override
  String get forumFilterByActivity => 'செயல்பாட்டின்படி வடிகட்டுக';

  @override
  String get forumFilterClearAll => 'அனைத்தையும் அழி';

  @override
  String get commonBackSemantic => 'பின்செல்';

  @override
  String get commonClearSearchSemantic => 'தேடலை அழி';

  @override
  String get forumFilterSemantic => 'வடிகட்டி';

  @override
  String get forumFilterActivityPosted => 'நான் பதிவிட்டது';

  @override
  String get forumFilterActivityCommented => 'நான் கருத்துத் தெரிவித்தது';

  @override
  String get forumFilterActivityLiked => 'நான் விரும்பியது';

  @override
  String get forumFilterActivityBookmarked => 'நான் குறித்தது';

  @override
  String get forumSortRecent => 'சமீபத்தியவை';

  @override
  String get forumSortMostLiked => 'அதிகம் விரும்பப்பட்டவை';

  @override
  String get forumSortMostViewed => 'அதிகம் பார்க்கப்பட்டவை';

  @override
  String get forumSelectCourse =>
      'விவாதங்களைக் காண ஒரு பாடத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String forumThreadsCount(int count) {
    return '$count இழைகள்';
  }

  @override
  String forumUnansweredCount(int count) {
    return '$count பதிலளிக்கப்படாதவை';
  }

  @override
  String get forumLabelAnswered => 'பதிலளிக்கப்பட்டது';

  @override
  String get forumLabelUnanswered => 'பதிலளிக்கப்படவில்லை';

  @override
  String get forumSearchDiscussions => 'விவாதங்களைத் தேடுங்கள்';

  @override
  String get forumCreatePost => 'புதிய இடுகையை உருவாக்கு';

  @override
  String get forumNoDiscussions => 'விவாதங்கள் எதுவும் காணப்படவில்லை';

  @override
  String get forumDiscussion => 'விவாதம்';

  @override
  String get forumReplyPlaceholder => 'உங்கள் பதிலை இங்கே எழுதுங்கள்...';

  @override
  String get forumCreateNewPost => 'புதிய இடுகையை உருவாக்கு';

  @override
  String get forumPostTitleHint => 'ஒரு தலைப்பைச் சேர்க்கவும்...';

  @override
  String get forumPostDescriptionHint =>
      'உங்கள் கேள்வியை விரிவாக விவரிக்கவும்...';

  @override
  String get forumPostSubjectLabel => 'தலைப்பு';

  @override
  String get forumPostDescriptionLabel => 'விளக்கம்';

  @override
  String get forumPostCategoryLabel => 'வகை';

  @override
  String get forumPostSelectCategoryTitle => 'வகையைத் தேர்ந்தெடுக்கவும்';

  @override
  String get forumButtonSubmit => 'சமர்ப்பி';

  @override
  String get forumButtonCancel => 'ரத்துசெய்';

  @override
  String attachmentSize(String size) {
    return 'அளவு: $size';
  }

  @override
  String get attachmentDownload => 'பதிவிறக்கு';

  @override
  String get attachmentDownloading => 'பதிவிறக்கப்படுகிறது...';

  @override
  String get attachmentViewFile => 'பதிவிறக்கிய கோப்பைக் காண்க';

  @override
  String get dashboardWhatsNewTitle => 'புதியவை என்ன';

  @override
  String get dashboardRecentlyCompletedTitle => 'சமீபத்தில் முடிக்கப்பட்டவை';

  @override
  String get dashboardResumeTitle => 'கற்றலை மீண்டும் தொடங்கு';

  @override
  String get dashboardPopularCoursesTitle => 'பிரபலமான பாடநெறிகள்';

  @override
  String get dashboardRecentlyAddedTitle => 'சமீபத்தில் சேர்க்கப்பட்டவை';

  @override
  String get downloadsTitle => 'பதிவிறக்கங்கள்';

  @override
  String get downloadsVideosTab => 'வீடியோக்கள்';

  @override
  String get downloadsAttachmentsTab => 'இணைப்புகள்';

  @override
  String downloadsVideosTabCount(int count) {
    return 'வீடியோக்கள் ($count)';
  }

  @override
  String downloadsAttachmentsTabCount(int count) {
    return 'இணைப்புகள் ($count)';
  }

  @override
  String get downloadsEmpty => 'பதிவிறக்கங்கள் எதுவும் கிடைக்கவில்லை';

  @override
  String get downloadsEmptyVideosSubtitle =>
      'நீங்கள் பதிவிறக்கிய வீடியோக்கள் இங்கே தோன்றும்';

  @override
  String get downloadsEmptyAttachmentsSubtitle =>
      'நீங்கள் பதிவிறக்கிய கோப்புகள் இங்கே தோன்றும்';

  @override
  String downloadsTotalVideos(int count) {
    return 'மொத்த வீடியோக்கள்: $count';
  }

  @override
  String downloadsTotalFiles(int count) {
    return 'மொத்த கோப்புகள்: $count';
  }

  @override
  String downloadsStorageUsed(String size) {
    return '$size பயன்படுத்தப்பட்டுள்ளது';
  }

  @override
  String get doubtsEmptyTitle => 'சந்தேகங்கள் எதுவும் கிடைக்கவில்லை';

  @override
  String get doubtsHeaderAskDoubt => 'சந்தேகம் கேள்';

  @override
  String get doubtsSearchHint => 'சந்தேகங்களைத் தேடு';

  @override
  String get doubtsLabelUnanswered => 'பதிலளிக்கப்படவில்லை';

  @override
  String get doubtsLabelAnswered => 'பதிலளிக்கப்பட்டது';

  @override
  String doubtsReplyCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பதில்கள்',
      one: '1 பதில்',
    );
    return '$_temp0';
  }

  @override
  String get doubtsFormTitleLabel => 'உங்கள் சந்தேகம் எதைப்பற்றியது?';

  @override
  String get doubtsFormTitleHint =>
      'உதாரணமாக, இந்த கேள்வியை என்னால் புரிந்து கொள்ள முடியவில்லை';

  @override
  String get doubtsFormTitleError =>
      'இந்தப் புலம் தேவையானது. உங்கள் சந்தேகத்தை விவரிக்கும் தலைப்பை உள்ளிடவும்.';

  @override
  String get doubtsFormDescriptionLabel =>
      'உங்கள் சந்தேகம் பற்றி விரிவாக விளக்கவும்';

  @override
  String get doubtsFormDescriptionError =>
      'இந்தப் புலம் தேவையானது. உங்கள் சந்தேகம் பற்றிய விரிவான விளக்கத்தை உள்ளிடவும்.';

  @override
  String get doubtsFormCategoryLabel => 'தலைப்பைத் தேர்ந்தெடுக்கவும்';

  @override
  String get doubtsFormCategoryError =>
      'இந்தப் புலம் தேவையானது. தயவுசெய்து ஒரு தலைப்பைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get doubtsFormAttachmentsLabel => 'இணைப்புகள் (விருப்பத்திற்குரியது)';

  @override
  String get doubtsFormUploadAction => 'படம் அல்லது PDF ஐ பதிவேற்று';

  @override
  String get doubtsFormSubmitAction => 'சந்தேகத்தை சமர்ப்பி';

  @override
  String get doubtsFormNextAction => 'அடுத்தது';

  @override
  String get doubtsSubmitSheetTitle =>
      'நீங்கள் எப்படி கேட்க விரும்புகிறீர்கள்?';

  @override
  String get doubtsSubmitSheetAskAi => 'AI இடம் கேள்';

  @override
  String get doubtsSubmitSheetAskAiDesc =>
      'உங்கள் சந்தேகத்திற்கு உடனடி AI-உருவாக்கப்பட்ட பதிலைப் பெறுங்கள்';

  @override
  String get doubtsSubmitSheetAskMentor => 'வழிகாட்டியிடம் கேள்';

  @override
  String get doubtsSubmitSheetAskMentorDesc =>
      'உங்கள் சந்தேகத்திற்கு வழிகாட்டியின் உதவியைப் பெறுங்கள்';

  @override
  String get doubtsSubmitSuccessMessage =>
      'சந்தேகம் வெற்றிகரமாக சமர்ப்பிக்கப்பட்டது';

  @override
  String get doubtsSubmitErrorMessage =>
      'சந்தேகத்தை சமர்ப்பிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get doubtsFormCancelAction => 'ரத்துசெய்';

  @override
  String get doubtsFormTopicsLabel => 'தலைப்புகள்';

  @override
  String get doubtsFormIdkLabel => 'எனக்குத் தெரியாது';

  @override
  String get doubtsFormFailedToLoadTopics => 'தலைப்புகளை ஏற்ற முடியவில்லை';

  @override
  String get examInstructions => 'தேர்வு வழிமுறைகள்';

  @override
  String get startExam => 'தேர்வைத் தொடங்கு';

  @override
  String get examTotalQuestions => 'மொத்த கேள்விகள்';

  @override
  String get examDuration => 'கால அளவு';

  @override
  String get examTotalMarks => 'மொத்த மதிப்பெண்கள்';

  @override
  String get examCorrectAnswer => 'சரியான பதில்';

  @override
  String get examWrongAnswer => 'தவறான பதில்';

  @override
  String get examStartsOn => 'தொடங்கும் தேதி';

  @override
  String get examEndsOn => 'முடியும் தேதி';

  @override
  String get examForever => 'என்றென்றும்';

  @override
  String get examDetailsTitle => 'தேர்வு விவரங்கள்';

  @override
  String get errorCannotStartExam => 'மன்னிக்கவும்! தேர்வைத் தொடங்க முடியாது';

  @override
  String get errorUnknownOccurred => 'அறியப்படாத பிழை ஏற்பட்டது.';

  @override
  String get actionGoBack => 'திரும்பிச் செல்';

  @override
  String get nextSubject => 'அடுத்த பாடம்';

  @override
  String get nextSection => 'அடுத்த பகுதி';

  @override
  String get doubtDetailTitle => 'சந்தேகம்';

  @override
  String get errorFailedToLoadReplies => 'பதில்களை ஏற்ற முடியவில்லை';

  @override
  String get errorFailedToLoadDoubtDetails =>
      'சந்தேக விவரங்களை ஏற்ற முடியவில்லை';

  @override
  String get labelMentor => 'வழிகாட்டி';

  @override
  String get infoPageTitle => 'கற்றல் வளங்கள்';

  @override
  String get infoPageSubtitle =>
      'விவரங்களைக் காண ஒரு வளத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get infoPageEmptyState => 'கற்றல் வளங்கள் இன்னும் கிடைக்கவில்லை.';

  @override
  String get infoPageLoadError =>
      'வளங்களை ஏற்ற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String infoPageOpenCourse(String title) {
    return 'திற: $title';
  }

  @override
  String infoPageLessonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பாடங்கள்',
      one: '1 பாடம்',
    );
    return '$_temp0';
  }

  @override
  String get videoLessonNoTranscriptAvailable =>
      'இந்த பாடத்திற்கான டிரான்ஸ்கிரிப்ட் கிடைக்கவில்லை.';

  @override
  String get videoLessonTranscriptionInProgress =>
      'டிரான்ஸ்கிரிப்ஷன் செயல்பாட்டில் உள்ளது';

  @override
  String get videoLessonTranscriptionInProgressDesc =>
      'இந்த வீடியோவிற்கான டிரான்ஸ்கிரிப்டை தற்போது உருவாக்குகிறோம். சிறிது நேரம் கழித்து சரிபார்க்கவும்.';

  @override
  String get videoLessonFailedToLoadTranscript =>
      'டிரான்ஸ்கிரிப்டை ஏற்ற முடியவில்லை.';

  @override
  String get videoLessonNoNotesAvailable =>
      'இந்த பாடத்திற்கு குறிப்புகள் எதுவும் கிடைக்கவில்லை.';

  @override
  String get videoLessonNotesEmpty => 'குறிப்புகள் தற்போது காலியாக உள்ளன.';

  @override
  String get videoLessonFailedToLoadNotes =>
      'விரிவுரை குறிப்புகளை ஏற்ற முடியவில்லை.';

  @override
  String get labelSave => 'சேமி';

  @override
  String get labelUncategorized => 'வகைப்படுத்தப்படாதவை';

  @override
  String get labelNewFolder => 'புதிய கோப்புறை';

  @override
  String get actionCreateNewFolder => 'புதிய கோப்புறையை உருவாக்கு';

  @override
  String get hintEnterFolderName => 'கோப்புறையின் பெயரை உள்ளிடவும்';

  @override
  String get hintExampleFolderName => 'உதாரணமாக: இயற்பியல், திருப்புதல்';

  @override
  String get errorFailedToLoadFolders => 'கோப்புறைகளை ஏற்ற முடியவில்லை.';

  @override
  String get errorFailedToCreateFolder =>
      'கோப்புறையை உருவாக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorFailedToRenameFolder =>
      'கோப்புறையின் பெயரை மாற்ற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get bookmarkSaveToFolders =>
      'பிளேலிஸ்ட் அல்லது கோப்புறைகளில் சேமிக்கவும்';

  @override
  String get bookmarkSaveTo => 'சேமி...';

  @override
  String bookmarkAddedToFolder(String folderName) {
    return '$folderName கோப்புறையில் புக்மார்க் சேர்க்கப்பட்டது';
  }

  @override
  String bookmarkMovedToFolder(String folderName) {
    return 'புக்மார்க் $folderName கோப்புக்கு மாற்றப்பட்டது';
  }

  @override
  String bookmarkRemovedFromFolder(String folderName) {
    return '$folderName கோப்புறையிலிருந்து புக்மார்க் அகற்றப்பட்டது';
  }

  @override
  String get bookmarkRemoved => 'புக்மார்க் அகற்றப்பட்டது';

  @override
  String get errorFailedToUpdateBookmark =>
      'புக்மார்க்கைப் புதுப்பிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorFailedToRemoveBookmark =>
      'புக்மார்க்கை அகற்ற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String lessonSpecializedViewerRequired(String type) {
    return '$type க்கு சிறப்புப் பார்வையாளர் தேவை';
  }

  @override
  String get leaderboardTitle => 'தரவரிசைப் பலகை';

  @override
  String get leaderboardRankListTab => 'தரவரிசை பட்டியல்';

  @override
  String get leaderboardCompetitorsTab => 'போட்டியாளர்கள்';

  @override
  String get leaderboardTimelineThisWeek => 'இந்த வாரம்';

  @override
  String get leaderboardTimelineThisMonth => 'இந்த மாதம்';

  @override
  String get leaderboardTimelineAllTime => 'எல்லா நேரமும்';

  @override
  String get leaderboardNoLearnersFound => 'கற்பவர்கள் எவரும் காணப்படவில்லை';

  @override
  String get leaderboardErrorLoading => 'தரவரிசைப் பலகையை ஏற்றுவதில் பிழை';

  @override
  String get leaderboardNoCompetitorsFound => 'போட்டியாளர்கள் யாரும் இல்லை';

  @override
  String get leaderboardErrorLoadingCompetitors =>
      'போட்டியாளர்களை ஏற்றுவதில் பிழை';

  @override
  String get leaderboardYouSuffix => ' (நீங்கள்)';

  @override
  String get loginActivityCurrentDevice => 'தற்போதைய சாதனம்';

  @override
  String get loginActivityNoActivityFound =>
      'உள்நுழைவு செயல்பாடு எதுவும் காணப்படவில்லை';

  @override
  String get loginActivityLogoutOtherDevices =>
      'பிற சாதனங்களிலிருந்து வெளியேறு';

  @override
  String get loginActivityLogoutSuccess =>
      'பிற சாதனங்களிலிருந்து வெற்றிகரமாக வெளியேறினீர்கள்';

  @override
  String get actionCloseDoubt => 'சந்தேகத்தை மூடு';

  @override
  String get messageDoubtResolved =>
      'இந்த சந்தேகம் தீர்க்கப்பட்டதாக குறிக்கப்பட்டுள்ளது.';

  @override
  String get messageDiscussionClosed =>
      'இந்த விவாத இழை மூடப்பட்டுள்ளது மற்றும் படிக்க மட்டுமே முடியும்.';

  @override
  String get loginActivityLogoutFailed => 'வெளியேற முடியவில்லை';

  @override
  String get forumErrorFailedToCreatePost => 'இடுகையை உருவாக்க முடியவில்லை';

  @override
  String get forumErrorDiscussionNotFound => 'விவாதம் காணப்படவில்லை';

  @override
  String get forumErrorLoadingComments => 'கருத்துகளை ஏற்றுவதில் பிழை';

  @override
  String get forumCommentsEmptyTitle => 'இன்னும் கருத்துகள் இல்லை';

  @override
  String get forumCommentsEmptySubtitle =>
      'இந்த இழைக்கு முதலில் பதிலளிக்கவும்.';

  @override
  String forumRepliesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பதில்கள்',
      one: '1 பதில்',
    );
    return '$_temp0';
  }

  @override
  String get forumRoleInstructor => 'பயிற்றுவிப்பாளர்';

  @override
  String get forumPendingModeration => 'மதிப்பீட்டிற்காக காத்திருக்கிறது';

  @override
  String get forumErrorFailedToPostReply => 'பதிலை இடுகையிட முடியவில்லை';

  @override
  String get noAnnouncementsFound => 'அறிவிப்புகள் எதுவும் காணப்படவில்லை.';

  @override
  String get commentsDisabledByAdmin =>
      'இந்த இடுகைக்கு நிர்வாகியால் கருத்துகள் முடக்கப்பட்டுள்ளன';

  @override
  String bookmarkFolderItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count உருப்படிகள்',
      one: '1 உருப்படி',
    );
    return '$_temp0';
  }

  @override
  String get bookmarksTitle => 'புக்மார்க்குகள்';

  @override
  String get bookmarkFilterAllContents => 'அனைத்து உள்ளடக்கங்களும்';

  @override
  String get bookmarkFilterQuestions => 'கேள்விகள்';

  @override
  String get bookmarkFilterVideos => 'வீடியோக்கள்';

  @override
  String get bookmarkFilterPDFs => 'PDF-கள்';

  @override
  String get bookmarkFilterNotes => 'குறிப்புகள்';

  @override
  String get bookmarkFilterExamsAndQuiz => 'தேர்வுகள் மற்றும் வினாடி வினாக்கள்';

  @override
  String get bookmarkFilterLiveClasses => 'நேரலை வகுப்புகள்';

  @override
  String get bookmarkSortRecent => 'சமீபத்தியவை';

  @override
  String get bookmarkSortOldest => 'பழையவை';

  @override
  String get bookmarkSortLastlyOpened => 'கடைசியாக திறக்கப்பட்டவை';

  @override
  String get bookmarkTabAll => 'அனைத்தும்';

  @override
  String get bookmarkTabFolders => 'கோப்புறைகள்';

  @override
  String get bookmarkActionRenameFolder => 'கோப்புறையின் பெயரை மாற்று';

  @override
  String get bookmarkActionDeleteFolder => 'கோப்புறையை நீக்கு';

  @override
  String get bookmarkActionMoveBookmark => 'புக்மார்க்கை நகர்த்து';

  @override
  String get bookmarkActionRemoveBookmark => 'புக்மார்க்கை அகற்று';

  @override
  String get bookmarkDeleteFolderConfirmation =>
      'இந்த கோப்புறையை நிச்சயமாக நீக்க விரும்புகிறீர்களா?';

  @override
  String get bookmarkLabelContentType => 'உள்ளடக்க வகை';

  @override
  String get bookmarkLabelSortBy => 'வரிசைப்படுத்து';

  @override
  String get bookmarkActionCreateFolder => 'கோப்புறையை உருவாக்கு';

  @override
  String get bookmarkLabelName => 'பெயர்';

  @override
  String get bookmarkActionDelete => 'நீக்கு';

  @override
  String get actionCheck => 'சரிபார்க்கவும்';

  @override
  String get examModeSelectTitle => 'தேர்வு முறையைத் தேர்ந்தெடுக்கவும்';

  @override
  String get examModeRegularTitle => 'வழக்கமான முறை';

  @override
  String get examModeRegularDesc =>
      'நேரக் கட்டுப்பாடுடன் கூடிய சாதாரண தேர்வு முறையில் தேர்வை எழுதவும்.';

  @override
  String get examModeQuizTitle => 'வினாடி வினா முறை';

  @override
  String get examModeQuizDesc =>
      'ஒவ்வொரு கேள்விக்கும் உடனுக்குடன் பதில்களைச் சரிபார்க்கவும்.';

  @override
  String get resumeExamOnline => 'தேர்வை ஆன்லைனில் தொடரவும்';

  @override
  String get startExamOnline => 'தேர்வை ஆன்லைனில் தொடங்கவும்';

  @override
  String get retakeExamOnline => 'மீண்டும் எழுதுக';

  @override
  String get retakeIncorrectExamOnline => 'தவறானவற்றை மீண்டும் செய்';

  @override
  String get examMaxAttemptsReached =>
      'இந்தத் தேர்வுக்கான அதிகபட்ச முயற்சிகளை நீங்கள் அடைந்துவிட்டீர்கள்.';

  @override
  String get examPreviousAttempts => 'முந்தைய முயற்சிகள்';

  @override
  String get examAttachFile => 'கோப்பைச் சேர்க்கவும்';

  @override
  String get examFilesOnlineModeOnly =>
      'வழக்கமான ஆன்லைன் தேர்வுகளில் கோப்பு பதில்களைச் சமர்ப்பிக்கலாம்.';

  @override
  String get examFileSaveFailed =>
      'கோப்பு பதிலைச் சேமிக்க முடியவில்லை. மீண்டும் முயலவும்.';

  @override
  String get examFileTooLarge =>
      '50 MB அல்லது அதற்குக் குறைவான கோப்பைத் தேர்ந்தெடுக்கவும்.';

  @override
  String examFileAttachment(int number) {
    return 'கோப்பு $number';
  }

  @override
  String get examFilePreview => 'முன்னோட்டம்';

  @override
  String get labelDate => 'தேதி';

  @override
  String get analyticsInvalidTopicId => 'தவறான தலைப்பு ஐடி';

  @override
  String get analyticsTopicNotFound => 'தலைப்பு கிடைக்கவில்லை';

  @override
  String analyticsErrorLoadingTopic(String error) {
    return 'தலைப்பு பகுப்பாய்வை ஏற்றுவதில் பிழை: $error';
  }

  @override
  String get analyticsSubCategory => 'துணை வகை';

  @override
  String get analyticsStrength => 'பலம்';

  @override
  String get analyticsWeakness => 'பலவீனம்';

  @override
  String get analyticsUnanswered => 'பதிலளிக்கப்படாதவை';

  @override
  String get analyticsCorrect => 'சரியானது';

  @override
  String get analyticsIncorrect => 'தவறானது';

  @override
  String get analyticsAccuracy => 'துல்லியம்';

  @override
  String get analyticsNoSubjectsFound => 'பாடங்கள் எதுவும் கிடைக்கவில்லை.';

  @override
  String filterEmptyStateMessage(String name) {
    return '$name எதுவும் கிடைக்கவில்லை.';
  }

  @override
  String get labelExams => 'தேர்வுகள்';

  @override
  String get analyticsStrengthCorrect => 'பலம் / சரியானது';

  @override
  String get analyticsWeaknessIncorrect => 'பலவீனம் / தவறானது';

  @override
  String get analyticsSubjectUppercase => 'பாடம்';

  @override
  String get analyticsCorrectUppercase => 'சரியானது';

  @override
  String get analyticsIncorrectUppercase => 'தவறானது';

  @override
  String get analyticsUnansweredUppercase => 'பதிலளிக்கப்படாதவை';

  @override
  String get analyticsFilterSubjects => 'பாடங்களை வடிகட்டு';

  @override
  String get analyticsGraphReports => 'வரைபட அறிக்கைகள்';

  @override
  String get analyticsTableReports => 'அட்டவணை அறிக்கைகள்';

  @override
  String analyticsSelectTab(String label) {
    return '$label தாவலைத் தேர்ந்தெடு';
  }

  @override
  String get customExamCreateTitle => 'தனிப்பயன் தேர்வு';

  @override
  String get customExamSelectCourse => 'ஒரு பாடநெறியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get customExamSearchCourses => 'பாடநெறிகளைத் தேடுக';

  @override
  String get customExamNoCoursesFound => 'பாடநெறிகள் எதுவும் கிடைக்கவில்லை';

  @override
  String get customExamStepScope => 'படி 1: பயிற்சியின் வரம்பு';

  @override
  String get customExamFullCourse => 'முழு பாடநெறி பயிற்சி';

  @override
  String get customExamCoverAllTopics => 'அனைத்து தலைப்புகளையும் உள்ளடக்கும்';

  @override
  String get customExamSpecificCourse =>
      'ஒரு குறிப்பிட்ட பாடநெறியைப் பயிற்சி செய்யவும்';

  @override
  String customExamCoursePrefix(String name) {
    return 'பாடநெறி: $name';
  }

  @override
  String get customExamStepSource => 'படி 2: கேள்வி ஆதாரம்';

  @override
  String get customExamSourcePrevYear => 'முந்தைய ஆண்டுக் கேள்விகள்';

  @override
  String get customExamSourceBoard => 'வாரியத் தேர்வு வினாத்தாள்கள்';

  @override
  String get customExamSourceImportant => 'முக்கியமான கேள்விகள்';

  @override
  String get customExamStepCount => 'படி 3: கேள்விகளின் எண்ணிக்கை';

  @override
  String get customExamStepDifficulty => 'படி 4: சிரம நிலை';

  @override
  String get customExamDiffEasy => 'எளிது';

  @override
  String get customExamDiffMedium => 'நடுத்தரம்';

  @override
  String get customExamDiffHard => 'கடினம்';

  @override
  String get customExamDiffMixed => 'கலப்பு';

  @override
  String get customExamStepMode => 'படி 5: தேர்வு முறை';

  @override
  String get customExamModeQuiz => 'வினாடி வினா';

  @override
  String get customExamModeQuizDesc =>
      'ஒவ்வொரு கேள்விக்கும் பிறகு உடனடி பின்னூட்டமும் விளக்கமும் பெறுங்கள்';

  @override
  String get customExamModeTest => 'தேர்வு';

  @override
  String get customExamModeTestDesc =>
      'நேரக் கணிப்பானுடன் உண்மையான தேர்வு போல எழுதுங்கள்; இறுதியில் முடிவைப் பெறுங்கள்';

  @override
  String get customExamBtnCreate => 'தனிப்பயன் தேர்வு';

  @override
  String get customExamBtnGoBack => 'திரும்பிச் செல்';

  @override
  String customExamCountLabel(int count) {
    return '$count கேள்விகள்';
  }

  @override
  String get customExamSelectAtLeastOneSubject =>
      'குறைந்தபட்சம் ஒரு பாடத்தையாவது தேர்ந்தெடுக்கவும்';

  @override
  String get customExamDifficultyLevel => 'கடினத்தன்மை நிலை';

  @override
  String get customExamGenerateCustomExam => 'தனிப்பயன் தேர்வை உருவாக்கு';

  @override
  String get customExamPleaseSelectAtLeastOneQuestionType =>
      'குறைந்தபட்சம் ஒரு கேள்வி வகையையாவது தேர்ந்தெடுக்கவும்';

  @override
  String get customExamPleaseSelectTestMode =>
      'தேர்வு முறையைத் தேர்ந்தெடுக்கவும்';

  @override
  String get customExamErrorLoading => 'பாடநெறிகளை ஏற்றுவதில் பிழை';

  @override
  String get customExamSelectSubjects => 'பாடங்களைத் தேர்ந்தெடுக்கவும்';

  @override
  String get customExamDailyLimitExhausted =>
      'தனிப்பயன் தேர்வுகளுக்கான உங்கள் தினசரி வரம்புகள் முடிந்துவிட்டன.';

  @override
  String get customExamMonthlyLimitExhausted =>
      'தனிப்பயன் தேர்வுகளுக்கான உங்கள் மாதாந்திர வரம்புகள் முடிந்துவிட்டன.';

  @override
  String get examsTabTitle => 'தேர்வுகள்';

  @override
  String get availableExamCoursesTitle => 'கிடைக்கக்கூடிய தேர்வுப் படிப்புகள்';

  @override
  String get testSubmitting => 'தேர்வு சமர்ப்பிக்கப்படுகிறது...';

  @override
  String get reviewSubjectPerformanceTitle => 'பாட வாரியான செயல்திறன்';

  @override
  String get labelOverallPerformance => 'ஒட்டுமொத்த செயல்திறன்';

  @override
  String get labelSectionPerformance => 'பிரிவு செயல்திறன்';

  @override
  String get reviewSubjectPerformanceDesc =>
      'ஒவ்வொரு பாடத்திலும் உங்கள் செயல்திறனின் விவரம்';

  @override
  String reviewSubjectAnalyticsError(String error) {
    return 'பாடப் பகுப்பாய்வை ஏற்ற முடியவில்லை: $error';
  }

  @override
  String testScoreResult(String score) {
    return 'உங்கள் மதிப்பெண்: $score';
  }

  @override
  String get reviewPerformanceOverviewTitle => 'செயல்திறன் கண்ணோட்டம்';

  @override
  String get reviewSubjectPerformanceTileDesc =>
      'வெவ்வேறு பாடங்களில் உங்கள் செயல்திறனை பகுப்பாய்வு செய்யுங்கள்';

  @override
  String get reviewExamReviewTitle => 'தேர்வு மதிப்பாய்வு';

  @override
  String get reviewExamReviewDesc =>
      'பதில்கள் மற்றும் விளக்கங்களுடன் ஒவ்வொரு கேள்வியையும் மதிப்பாய்வு செய்யவும்';

  @override
  String reviewAnalyticsForTitle(String title) {
    return '$title க்கான மதிப்பாய்வு பகுப்பாய்வு';
  }

  @override
  String get defaultStudentName => 'மாணவர்';

  @override
  String get examCompletedLabel => 'தேர்வு முடிந்தது';

  @override
  String get downloadingExam => 'தேர்வு பதிவிறக்கப்படுகிறது...';

  @override
  String get resumeOfflineExam => 'ஆஃப்லைன் தேர்வை மீண்டும் தொடங்கு';

  @override
  String get startOfflineExam => 'ஆஃப்லைன் தேர்வைத் தொடங்கு';

  @override
  String get downloadExamOffline => 'தேர்வைப் பதிவிறக்கு (ஆஃப்லைன்)';

  @override
  String get testSavedLocallyOffline =>
      'தேர்வு லோக்கலாக சேமிக்கப்பட்டது. ஒத்திசைக்கப்பட்டதும் முடிவுகள் கிடைக்கும்.';

  @override
  String get offlineExamSavedToast =>
      'தேர்வு சேமிக்கப்பட்டது. இணையத்துடன் இணைத்து சமர்ப்பிக்க ஒத்திசை (Sync) என்பதைத் தட்டவும்.';

  @override
  String get inProgressStatus => 'நடைபெறுகிறது';

  @override
  String get syncingStatus => 'ஒத்திசைக்கிறது…';

  @override
  String get pendingSyncStatus => 'ஒத்திசைவு நிலுவையில் உள்ளது';

  @override
  String get submittedStatus => 'சமர்ப்பிக்கப்பட்டது';

  @override
  String get syncExamAction => 'ஒத்திசை';

  @override
  String get examSyncSuccessToast => 'தேர்வு வெற்றிகரமாக ஒத்திசைக்கப்பட்டது.';

  @override
  String get examSyncFailedToast =>
      'தேர்வை ஒத்திசைக்க முடியவில்லை. உங்கள் இணைய இணைப்பைச் சரிபார்க்கவும்.';

  @override
  String get noAnswerGiven => '(பதில் அளிக்கப்படவில்லை)';

  @override
  String get correctAnswerLabel => 'சரியான பதில்:';

  @override
  String get errorOfflineDataNotFound =>
      'தேர்வு தரவு கிடைக்கவில்லை. உங்கள் பதில்கள் சமர்ப்பிக்கப்படாமல் போகலாம்.';

  @override
  String get reviewScore => 'மதிப்பெண்';

  @override
  String get reviewPerformanceExcellent => 'சிறப்பான செயல்பாடு';

  @override
  String get reviewPerformanceAverage => 'சராசரி செயல்பாடு';

  @override
  String get reviewPerformanceLow => 'முன்னேற்றம் தேவை';

  @override
  String get reviewAttempted => 'முயற்சித்தவை';

  @override
  String get reviewCorrect => 'சரியானவை';

  @override
  String get reviewAccuracy => 'துல்லியம்';

  @override
  String get reviewTimeTaken => 'எடுத்துக்கொண்ட நேரம்';

  @override
  String get reviewRank => 'தரம்';

  @override
  String get reviewPercentile => 'சதவீதம்';

  @override
  String get reviewOfTotal => 'மொத்தத்தில்';

  @override
  String get lessonDetails => 'பாடம் விவரங்கள்';

  @override
  String questionIdArgs(String id) {
    return 'கேள்வி ஐடி: $id';
  }

  @override
  String get customExamPleaseSelectDifficultyLevel =>
      'தயவுசெய்து கடினத்தன்மை நிலையைத் தேர்ந்தெடுக்கவும்';

  @override
  String get storeProductBack => 'பின்செல்க';

  @override
  String get storeSelectPlan => 'திட்டத்தை தேர்ந்தெடுக்கவும்';

  @override
  String get storeBuyNow => 'இப்போது வாங்குங்கள்';

  @override
  String get storeProceedToBuy => 'வாங்க தொடரவும்';

  @override
  String get storeSubscribe => 'சந்தா செலுத்துங்கள்';

  @override
  String get storeSelectPlanToProceed =>
      'உங்கள் வாங்குதலைத் தொடர ஒரு திட்டத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get storeSpecialDiscountApplied =>
      'சிறப்பு தள்ளுபடி பயன்படுத்தப்பட்டது';

  @override
  String get storeSpecialDiscount => 'சிறப்பு தள்ளுபடி';

  @override
  String storeSelectedPlanTapToChange(String plan) {
    return 'தேர்ந்தெடுக்கப்பட்ட திட்டம்: $plan. மாற்ற தட்டவும்.';
  }

  @override
  String get storeCheckoutComingSoon => 'செக்அவுட் செயல்முறை விரைவில் வரும்';

  @override
  String storeValidityDays(String days) {
    return 'செல்லுபடியாகும் காலம்: $days நாட்கள்';
  }

  @override
  String storeFromTo(String start, String end) {
    return '$start முதல் $end வரை';
  }

  @override
  String get storeNoProductsFound => 'எந்த தயாரிப்புகளும் கிடைக்கவில்லை.';

  @override
  String get storeProductsLabel => 'தயாரிப்புகள்';

  @override
  String get storeCategoriesLabel => 'வகைகள்';

  @override
  String storePlanSelected(String planName, String price) {
    return '$planName, $price, தேர்ந்தெடுக்கப்பட்டது';
  }

  @override
  String storePlanUnselected(String planName, String price) {
    return '$planName, $price';
  }

  @override
  String get storeDescription => 'விளக்கம்';

  @override
  String get storeCurriculum => 'பாடத்திட்டம்';

  @override
  String get storeMeetYourFaculty => 'உங்கள் ஆசிரியர்களை சந்தியுங்கள்';

  @override
  String get storeMeetYourFacultyDescription =>
      'இந்த பாடத்திட்டத்தை கற்பிக்கும் பயிற்றுவிப்பாளர்களைப் பற்றி அறியுங்கள்';

  @override
  String get storeFacultyIntroduction => 'ஆசிரியர் அறிமுகம்';

  @override
  String storeTaughtBy(String name) {
    return '$name கற்பிக்கிறார்';
  }

  @override
  String storeTaughtByAndMore(String name, int count) {
    return '$name மற்றும் மேலும் $count பேர் கற்பிக்கின்றனர்';
  }

  @override
  String storeYearsTeaching(int years) {
    return '$years ஆண்டுகள் கற்பித்தல் அனுபவம்';
  }

  @override
  String get storeIntroVideo => 'அறிமுக வீடியோ';

  @override
  String get storeFacultyProfile => 'ஆசிரியர் சுயவிவரம்';

  @override
  String get storeHighlights => 'முக்கிய சிறப்பம்சங்கள்';

  @override
  String get storeQualifications => 'தகுதிகள்';

  @override
  String get storeAbout => 'பற்றி';

  @override
  String get storeTeachesInThisProduct =>
      'இந்த தொகுப்பில் கற்பிக்கும் பாடங்கள்';

  @override
  String get storeNowShowing => 'இப்போது ஒளிபரப்பாகிறது';

  @override
  String get storeWatchIntro => 'அறிமுகம் பார்க்கவும்';

  @override
  String storeIntroForCourse(String course) {
    return '$course-க்கான அறிமுகம்';
  }

  @override
  String get storeShowFewer => 'குறைவாகக் காட்டு';

  @override
  String storeShowAllFaculty(int count) {
    return 'அனைத்து $count ஆசிரியர்களையும் காட்டு';
  }

  @override
  String get storeHaveDiscountCode => 'தள்ளுபடி குறியீடு உள்ளதா?';

  @override
  String get storePayInstallments => 'தவணைகளில் செலுத்தவும்';

  @override
  String get storeDiscountCoupon => 'தள்ளுபடி கூப்பன்';

  @override
  String get storeChoosePlan => 'ஒரு திட்டத்தை தேர்வு செய்யவும்';

  @override
  String get storeChooseAPlan => 'ஒரு திட்டத்தை தேர்வு செய்யவும்';

  @override
  String get storePickPlanSubtitle =>
      'உங்களுக்கு தேவையான திட்டத்தையும் கால அளவையும் தேர்வு செய்யவும்.';

  @override
  String get storeComparePlans => 'திட்டங்களை ஒப்பிடவும்';

  @override
  String get storePlansLabel => 'திட்டங்கள்';

  @override
  String get storeCourses => 'பாடங்கள்';

  @override
  String storeCourseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பாடங்கள்',
      one: '1 பாடம்',
    );
    return '$_temp0';
  }

  @override
  String storeBenefitCount(int count, int total) {
    return '$total நன்மைகளில் $count';
  }

  @override
  String get storeWhatYouGet => 'இதில் அடங்குபவை';

  @override
  String get storePlanBenefits => 'திட்டத்தின் நன்மைகள்';

  @override
  String storePlanNotAvailableForDuration(String duration) {
    return '$duration கிடைக்கவில்லை.';
  }

  @override
  String storePlanAvailableForDuration(String duration) {
    return '$duration கிடைக்கும்.';
  }

  @override
  String get storeBenefitIncluded => 'உள்ளது';

  @override
  String get storeBenefitNotIncluded => 'இல்லை';

  @override
  String storePayAmountNow(String amount) {
    return '₹$amount இப்போது செலுத்தவும்';
  }

  @override
  String storeCouponAppliedSuccess(String total) {
    return 'Coupon applied successfully! New total: $total';
  }

  @override
  String get storeCoupon => 'கூப்பன்';

  @override
  String get storeCouponApplied => 'கூப்பன் பயன்படுத்தப்பட்டது';

  @override
  String get storeCouponAppliedSuccessfully =>
      'கூப்பன் வெற்றிகரமாக பயன்படுத்தப்பட்டது';

  @override
  String storeYouSaved(String amount) {
    return 'நீங்கள் ₹$amount சேமித்துள்ளீர்கள்';
  }

  @override
  String storeAmountSaved(String amount) {
    return '₹$amount சேமிக்கப்பட்டது!';
  }

  @override
  String storeStatisticsChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Chapters',
      one: '1 Chapter',
    );
    return '$_temp0';
  }

  @override
  String storeStatisticsVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Videos',
      one: '1 Video',
    );
    return '$_temp0';
  }

  @override
  String storeStatisticsExams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Exams',
      one: '1 Exam',
    );
    return '$_temp0';
  }

  @override
  String storeStatisticsAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Attachments',
      one: '1 Attachment',
    );
    return '$_temp0';
  }

  @override
  String storeStatisticsNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Notes',
      one: '1 Note',
    );
    return '$_temp0';
  }

  @override
  String storeInstallmentOrdinal(String installment) {
    return 'தவணை $installment';
  }

  @override
  String get storeCouponHint => 'கூப்பன் குறியீட்டை உள்ளிடவும்';

  @override
  String get storeApplyCoupon => 'பயன்படுத்து';

  @override
  String get storeNoInstallmentPlans =>
      'இந்த தயாரிப்புக்கு தவணைத் திட்டங்கள் எதுவும் இல்லை.';

  @override
  String get storeLoading => 'ஏற்றுகிறது...';

  @override
  String get storeFailedToLoadPlans => 'திட்டங்களை ஏற்றுவதில் தோல்வி';

  @override
  String storeInstallmentPlansCalculationBase(String price) {
    return '₹$price அசல் விலையின் அடிப்படையில் தவணைத் திட்டங்கள் கணக்கிடப்படுகின்றன.';
  }

  @override
  String storePaidOn(String date) {
    return '$date இல் செலுத்தப்பட்டது';
  }

  @override
  String get storeNoContentAvailable => 'உள்ளடக்கம் எதுவும் இல்லை';

  @override
  String get storeFailedToLoadContents => 'உள்ளடக்கங்களை ஏற்றுவதில் தோல்வி';

  @override
  String get storeBuyToUnlock => 'திறக்க வாங்கவும்';

  @override
  String get storeFreePreview => 'இலவச முன்னோட்டம்';

  @override
  String storeDurationYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ஆண்டுகள்',
      one: '1 ஆண்டு',
    );
    return '$_temp0';
  }

  @override
  String storeDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்கள்',
      one: '1 நாள்',
    );
    return '$_temp0';
  }

  @override
  String get paymentProcessing => 'உங்கள் கட்டணத்தை செயலாக்குகிறது...';

  @override
  String get paymentSuccessful => 'கட்டணம் வெற்றிகரமாக செலுத்தப்பட்டது!';

  @override
  String get paymentSuccessDescription =>
      'உங்கள் பதிவு வெற்றிகரமாக உறுதிசெய்யப்பட்டுள்ளது.';

  @override
  String get paymentFailed => 'கட்டணம் தோல்வியடைந்தது';

  @override
  String get paymentFailedDescription =>
      'ஏதோ தவறு நடந்துவிட்டது. தயவுசெய்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get paymentPending => 'கட்டணம் நிலுவையில் உள்ளது';

  @override
  String get paymentPendingDescription => 'உங்கள் கட்டணம் செயலாக்கப்படுகிறது.';

  @override
  String get paymentCancelled => 'கட்டணம் ரத்துசெய்யப்பட்டது';

  @override
  String get paymentCancelledDescription =>
      'நீங்கள் கட்டணத்தை ரத்து செய்துவிட்டீர்கள்.';

  @override
  String get paymentStartLearning => 'கற்கத் தொடங்கு';

  @override
  String get paymentBackToHome => 'முகப்புக்குத் திரும்பு';

  @override
  String get paymentTryAgain => 'மீண்டும் முயற்சி செய்';

  @override
  String get paymentCancel => 'ரத்துசெய்';

  @override
  String get reviewExploreDetailsTitle => 'கூடுதல் விவரங்களை ஆராயுங்கள்';

  @override
  String get downloadedStatus => 'பதிவிறக்கம் செய்யப்பட்டது';

  @override
  String get pdfWatermarkFallbackText => 'பதிவிறக்கம் செய்யப்பட்டது';

  @override
  String get totalQuestionsLabel => 'மொத்த கேள்விகள்';

  @override
  String get deleteAction => 'அழி';

  @override
  String get attendExamAction => 'தேர்வில் கலந்து கொள்';

  @override
  String get openExamAction => 'திறக்கவும்';

  @override
  String get examDeletedToast => 'தேர்வு அழிக்கப்பட்டது';

  @override
  String get deleteExamTitle => 'தேர்வை அழிக்க வேண்டுமா?';

  @override
  String get deleteExamConfirmationMessage =>
      'பதிவிறக்கம் செய்யப்பட்ட இந்த தேர்வை அழிக்க வேண்டுமா?';

  @override
  String get aiSupportTitle => 'AI அரட்டை';

  @override
  String get aiSupportAskingAi => 'AI-இடம் கேட்கிறது';

  @override
  String get contentAccessEnded =>
      'இந்த உள்ளடக்கத்திற்கான உங்கள் அணுகல் முடிந்துவிட்டது!';

  @override
  String get completePreviousContentToUnlock =>
      'திறக்க முந்தைய உள்ளடக்கத்தை முடிக்கவும்';

  @override
  String get accessExpired => 'அணுகல் காலாவதியானது';

  @override
  String contentAvailableOn(String date) {
    return '$date அன்று கிடைக்கும்';
  }

  @override
  String accessExpiredOn(String date) {
    return '$date அன்று அணுகல் காலாவதியானது';
  }

  @override
  String get alreadyDownloadedTitle => 'ஏற்கனவே பதிவிறக்கப்பட்டது';

  @override
  String get alreadyDownloadedMessage =>
      'இந்த கோப்பு உங்கள் சாதனத்தில் ஏற்கனவே உள்ளது.';

  @override
  String get openFileAction => 'கோப்பைத் திற';

  @override
  String get downloadAgainAction => 'மீண்டும் பதிவிறக்கு';

  @override
  String get downloadCompleted => 'பதிவிறக்கம் முடிந்தது';

  @override
  String get downloadStarted => 'பதிவிறக்கம் தொடங்கியது';

  @override
  String get downloadingFile => 'பதிவிறக்கப்படுகிறது...';

  @override
  String get viewAction => 'காண்க';

  @override
  String get sessionExpiredTitle => 'அமர்வு முடிந்தது';

  @override
  String get sessionExpiredIconSemantics => 'அமர்வு முடிந்ததற்கான ஐகான்';

  @override
  String get sessionExpiredLoginButton => 'மீண்டும் உள்நுழைக';

  @override
  String get sessionExpiredFallbackMessage =>
      'உங்கள் அமர்வு காலாவதியாகிவிட்டது. தயவுசெய்து மீண்டும் உள்நுழையவும்.';

  @override
  String get errorNoInternetTitle => 'இணைப்பு பிழை';

  @override
  String get errorSetupConnectionTitle => 'இணைய இணைப்பு இல்லை';

  @override
  String get errorSetupConnectionMessage =>
      'பயன்பாட்டை அமைக்க இணையத்துடன் இணைத்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorTimeoutTitle => 'கோரிக்கை நேரம் முடிந்தது';

  @override
  String get errorSessionExpiredTitle => 'அமர்வு முடிந்தது';

  @override
  String get errorAccessDeniedTitle => 'அணுகல் மறுக்கப்பட்டது';

  @override
  String get errorNotFoundTitle => 'கிடைக்கவில்லை';

  @override
  String get errorServerTitle => 'சேவையக பிழை';

  @override
  String get errorServerMessage =>
      'சேவையகத்தில் சிக்கல் உள்ளது. பின்னர் மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorRateLimitedTitle => 'மிக அதிக கோரிக்கைகள்';

  @override
  String get labelConfirm => 'உறுதி செய்';

  @override
  String get labelRemove => 'அகற்று';

  @override
  String get labelClose => 'மூடு';

  @override
  String get labelDone => 'முடிந்தது';

  @override
  String get dialogDeleteVideoTitle => 'வீடியோவை நீக்கு';

  @override
  String get dialogDeleteVideoContent =>
      'பதிவிறக்கப்பட்ட இந்த வீடியோவை நிச்சயமாக நீக்க விரும்புகிறீர்களா?';

  @override
  String get dialogDeleteDownloadTitle => 'பதிவிறக்கத்தை நீக்கு';

  @override
  String get dialogDeleteDownloadContent =>
      'பதிவிறக்கப்பட்ட இந்த உருப்படியை நிச்சயமாக நீக்க விரும்புகிறீர்களா?';

  @override
  String get dialogRemoveBookmarkTitle => 'புத்தகக்குறியை அகற்று';

  @override
  String get dialogRemoveBookmarkContent =>
      'இந்த புத்தகக்குறியை நிச்சயமாக அகற்ற விரும்புகிறீர்களா?';

  @override
  String get dialogCloseDoubtTitle => 'சந்தேகத்தை மூடு';

  @override
  String get dialogCloseDoubtContent =>
      'இந்த சந்தேகத்தை நிச்சயமாக மூட விரும்புகிறீர்களா?';

  @override
  String get dialogDeleteFolderTitle => 'கோப்புறையை நீக்கு';

  @override
  String get dialogDeleteFolderContent =>
      'இந்த கோப்புறையை நிச்சயமாக நீக்க விரும்புகிறீர்களா?';

  @override
  String get customExamSelectModeTitle => 'பயன்முறையைத் தேர்ந்தெடுக்கவும்';

  @override
  String get customExamSelectModeDesc =>
      'இந்தத் தேர்வை எவ்வாறு எழுத விரும்புகிறீர்கள் என்பதைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get customExamPracticeQuizTitle => 'பயிற்சி வினாடிவினா';

  @override
  String get customExamPracticeQuizDesc => 'பதில்கள் உடனடியாகக் காட்டப்படும்';

  @override
  String get customExamRegularTitle => 'வழக்கமான தேர்வு';

  @override
  String get customExamRegularDesc => 'நேரக் கட்டுப்பாடு · முடிவுகள் கடைசியில்';

  @override
  String get customExamGenerating => 'உருவாக்கப்படுகிறது...';

  @override
  String get customExamStart => 'தேர்வைத் தொடங்குக';

  @override
  String get customExamNext => 'அடுத்து';

  @override
  String get customExamAll => 'அனைத்தும்';

  @override
  String get customExamErrorLoadingConfig => 'உள்ளமைவை ஏற்றுவதில் பிழை';

  @override
  String get customExamQuestionsLabel => 'கேள்விகள்';

  @override
  String get customExamQuestionTypes => 'கேள்வி வகைகள்';

  @override
  String get customExamAllSubjects => 'அனைத்து பாடங்களும்';

  @override
  String customExamAllOfSubject(String subject) {
    return 'முழுமையான $subject';
  }

  @override
  String get customExamEmptyStateTitle =>
      'இதுவரை எந்த கேள்விகளும் சேர்க்கப்படவில்லை';

  @override
  String get customExamEmptyStateDesc =>
      'பாடங்கள், கடினத்தன்மை நிலைகள் மற்றும் கேள்வி வகைகளை ஒருங்கிணைத்து உங்கள் தேர்வை உருவாக்குங்கள்.';

  @override
  String get customExamAddQuestionnaire => 'கேள்விகளைச் சேர்';

  @override
  String get customExamAddMoreQuestionnaires => 'மேலும் கேள்விகளைச் சேர்';

  @override
  String customExamLimitReached(int used, int total) {
    return 'வரம்பை எட்டிவிட்டது ($used/$total)';
  }

  @override
  String get customExamTotalQuestions => 'மொத்த கேள்விகள்';

  @override
  String customExamRemainingQuestions(int remaining) {
    return 'இந்தத் தேர்வுக்கு உங்களிடம் $remaining கேள்விகள் உள்ளன.';
  }

  @override
  String get pullToRefresh => 'புதுப்பிக்க இழுக்குக';

  @override
  String get refreshFailed =>
      'புதுப்பிக்கல் தேர்சிபெறவில்லை. மீண்டும் முயலவும்.';

  @override
  String get liveStreamDuration => 'கால அளவு';

  @override
  String get liveStreamStartTime => 'தொடக்க நேரம்';

  @override
  String get liveStreamAttendClass => 'வகுப்பில் கலந்துகொள்ளவும்';

  @override
  String get liveStreamNoRecordingTitle => 'பதிவு கிடைக்கவில்லை';

  @override
  String get liveStreamNoRecordingMessage =>
      'இந்த வகுப்பிற்கு நேரலை பதிவு எதுவும் இல்லை.';

  @override
  String get liveStreamNotStartedTitle => 'தொடங்கவில்லை';

  @override
  String get liveStreamWaitingForHost =>
      'தொகுப்பாளர் வீடியோ மாநாட்டைத் தொடங்குவதற்காகக் காத்திருக்கிறது';

  @override
  String get liveStreamEndedTitle => 'முடிவடைந்தது';

  @override
  String get liveStreamEndedMessage => 'இந்தக் கூட்டம் முடிவடைந்தது.';

  @override
  String get liveStreamScheduledDefault =>
      'இந்த உள்ளடக்கம் திட்டமிடப்பட்டுள்ளது';

  @override
  String get liveStreamSessionDetails => 'அமர்வு விவரங்கள்';

  @override
  String get liveStreamStatus => 'நிலை';

  @override
  String get liveStreamStatusLive => 'நேரலை';

  @override
  String get liveStreamJoinFailed =>
      'கூட்டத்தில் சேர முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get teamsPermissionRequired =>
      'சேர, கேமரா மற்றும் மைக்ரோஃபோன் அணுகல் தேவை. அமைப்புகளில் அவற்றை இயக்கவும்.';

  @override
  String get teamsJoinMeetingLoading => 'கூட்டத்தில் சேர்கிறோம்...';

  @override
  String get teamsMissingJoinLink => 'சந்திப்பு இணைப்பு காணவில்லை';

  @override
  String get zoomPermissionRequired =>
      'சேர, கேமரா மற்றும் மைக்ரோஃபோன் அணுகல் தேவை. அமைப்புகளில் அவற்றை இயக்கவும்.';

  @override
  String get zoomJoinMeetingLoading => 'கூட்டத்தில் சேர்கிறோம்...';

  @override
  String get zoomPermissionDialogTitle => 'கேமரா மற்றும் மைக்ரோஃபோன் தேவை';

  @override
  String get zoomPermissionDialogContent =>
      'கேமரா மற்றும் மைக்ரோஃபோன் அணுகல் தடுக்கப்பட்டுள்ளது. இந்த கூட்டத்தில் ஆடியோ மற்றும் வீடியோவைப் பயன்படுத்த அமைப்புகளைத் திறந்து அவற்றை இயக்கவும்.';

  @override
  String get openSettings => 'அமைப்புகளைத் திறக்கவும்';

  @override
  String get notNow => 'இப்போது இல்லை';

  @override
  String get meetingParticipantDefaultName => 'பங்கேற்பாளர்';

  @override
  String get aiStudyCompanionTitle => 'உங்கள் AI கற்றல் துணை';

  @override
  String get aiWelcomeSubtitle =>
      'கேள்விகள் கேளுங்கள், கருத்துக்களைப் புரிந்து கொள்ளுங்கள்,\nமேலும் வேகமாக கற்றுக்கொள்ளுங்கள்.';

  @override
  String get aiStartNewChat => 'புதிய அரட்டையைத் தொடங்கு';

  @override
  String get aiRecentChatsHeader => 'சமீபத்திய அரட்டைகள்';

  @override
  String get aiViewAllRecentChats => 'அனைத்தையும் காட்டு';

  @override
  String get aiNewChatHeader => 'புதிய அரட்டை';

  @override
  String get aiComposerGreeting =>
      'இன்று நான் உங்களுக்கு எவ்வாறு உதவ முடியும்?';

  @override
  String get aiChatHistoryTitle => 'அரட்டை வரலாறு';

  @override
  String get aiHistoryToday => 'இன்று';

  @override
  String get aiHistoryYesterday => 'நேற்று';

  @override
  String get aiHistoryPrevious7Days => 'முந்தைய 7 நாட்கள்';

  @override
  String get aiNoChatHistory => 'இன்னும் உரையாடல்கள் இல்லை';

  @override
  String get aiInitErrorBanner =>
      'AI உதவியாளருடன் இணைக்க முடியவில்லை. உங்கள் இணைப்பைச் சரிபார்க்கவும்.';

  @override
  String get aiComposerPlaceholder => 'செய்தி';

  @override
  String get aiComposerAttachImage => 'படத்தை இணைக்கவும்';

  @override
  String get aiComposerTakePhoto => 'புகைப்படம் எடுக்கவும்';

  @override
  String get aiComposerSendMessage => 'செய்தி அனுப்பவும்';

  @override
  String get aiComposerDeleteAttachment => 'இணைப்பை நீக்கு';

  @override
  String get aiComposerAttachmentUploadFailed => 'படத்தை பதிவேற்ற முடியவில்லை';

  @override
  String get aiChatPermissionRequired =>
      'படங்களை இணைக்க அனுமதி தேவை. அமைப்புகளில் அதை இயக்கவும்.';

  @override
  String get aiChatAttachmentSizeExceeded =>
      'படத்தின் அளவு 5 MB வரம்பை விட அதிகமாக உள்ளது.';

  @override
  String get aiChatUnsupportedImageFormat =>
      'JPEG, PNG மற்றும் WebP வடிவ படங்கள் மட்டுமே ஆதரிக்கப்படுகின்றன.';

  @override
  String get aiAssistantLabel => 'AI உதவியாளர்';

  @override
  String get aiGenerationError =>
      'பதிலை உருவாக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get aiTryAgain => 'மீண்டும் முயற்சி செய்';

  @override
  String get aiCopyMessageSemantic => 'செய்தியை நகலெடு';

  @override
  String aiMoreActionsSemantic(String title) {
    return 'கூடுதல் செயல்கள்: $title';
  }

  @override
  String get aiMessageSendFailed => 'செய்தியை அனுப்ப முடியவில்லை. ';

  @override
  String get aiRetrySendMessageSemantic => 'செய்தியை மீண்டும் அனுப்ப தட்டவும்';

  @override
  String get aiTapToRetry => 'மீண்டும் முயற்சிக்க தட்டவும்';

  @override
  String get aiMessageSending => 'அனுப்பப்படுகிறது...';

  @override
  String get aiGeneratingResponse => 'பதில் உருவாக்கப்படுகிறது...';

  @override
  String get aiEmptyStateTitle => 'நான் எதில் உதவலாம்?';

  @override
  String get aiSuggestionExplainConcept => 'கருத்தை விளக்கு';

  @override
  String get aiSuggestionSolveProblem => 'கணக்கைத் தீர்';

  @override
  String get aiSuggestionPracticeQuestions => 'பயிற்சி வினாக்கள்';

  @override
  String get aiSuggestionStudyTips => 'படிப்பு குறிப்புகள்';

  @override
  String get aiSuggestionExplainConceptPrompt =>
      'இந்தக் கருத்தை விளக்குங்கள்: ';

  @override
  String get aiSuggestionSolveProblemPrompt =>
      'இந்தக் கணக்கைத் தீர்க்க உதவுங்கள்: ';

  @override
  String get aiSuggestionPracticeQuestionsPrompt =>
      'இந்தத் தலைப்பில் பயிற்சி வினாக்களைக் கொடுங்கள்: ';

  @override
  String get aiSuggestionStudyTipsPrompt =>
      'இந்தத் தலைப்புக்கான படிப்பு குறிப்புகளைக் கொடுங்கள்: ';

  @override
  String get announcementsQuickLinks => 'விரைவு இணைப்புகள்';

  @override
  String get announcementsFilterByCategory => 'வகை வாரியாக வடிகட்டு';

  @override
  String get announcementsAllPosts => 'அனைத்து பதிவுகள்';

  @override
  String get announcementsCloseFilter => 'வகை வடிப்பானை மூடு';

  @override
  String get announcementsFilterAction => 'வகைகளை வடிகட்டு';

  @override
  String announcementsClearCategoryFilter(String category) {
    return '$category வடிப்பானை நீக்கு';
  }

  @override
  String announcementsSelectedFilter(String category) {
    return 'தேர்ந்தெடுக்கப்பட்ட வடிப்பான்: $category. மாற்ற தட்டவும்';
  }

  @override
  String get qotdTitle => 'தினசரி கேள்விகள்';

  @override
  String get qotdEmptyState => 'இன்று கேள்விகள் எதுவும் கிடைக்கவில்லை.';

  @override
  String get qotdErrorFailedToLoad => 'தினசரி கேள்விகளை ஏற்றுவதில் தோல்வி';

  @override
  String get qotdRetry => 'மீண்டும் முயற்சி செய்';

  @override
  String qotdAttemptedCount(int attempted, int total) {
    return '$attempted / $total முயற்சிக்கப்பட்டது';
  }

  @override
  String get qotdSubtitleCompleted =>
      'அருமையான வேலை! இன்றைய சவாலை நீங்கள் வென்றுவிட்டீர்கள். தொடர்ந்து முன்னேறுங்கள்!';

  @override
  String qotdSubtitleInProgress(int remaining) {
    return 'உங்கள் தினசரி இலக்கை முடிக்க சரியான பாதையில் உள்ளீர்கள். இன்னும் $remaining கேள்விகள் மட்டுமே உள்ளன!';
  }

  @override
  String get qotdSubtitleNotStarted =>
      'இன்றே உங்கள் கற்றல் பயணத்தைத் தொடங்குங்கள்! முன்னிலையில் இருக்க உங்கள் தினசரி இலக்கை முடிக்கவும்.';

  @override
  String get qotdStatusCompleted => 'முடிந்தது';

  @override
  String get qotdStatusInProgress => 'செயல்பாட்டில் உள்ளது';

  @override
  String get qotdStatusNotStarted => 'தொடங்கப்படவில்லை';

  @override
  String get qotdDifficulty => 'கடினத்தன்மை';

  @override
  String get qotdTargetedSubjects => 'குறிப்பிடப்பட்ட பாடங்கள்';

  @override
  String get qotdCorrect => 'சரி';

  @override
  String get qotdIncorrect => 'தவறு';

  @override
  String get qotdUnanswered => 'பதிலளிக்கப்படவில்லை';

  @override
  String get qotdStartQuiz => 'வினாடி வினாவைத் தொடங்கு';

  @override
  String get qotdResumeQuiz => 'வினாடி வினாவைத் தொடரவும்';

  @override
  String get qotdViewSolutions => 'விடைகளைப் பார்க்கவும்';

  @override
  String get qotdMixed => 'கலவை';

  @override
  String get qotdGeneral => 'பொதுவானது';

  @override
  String qotdQuestionProgress(int current, int total) {
    return 'கேள்வி $current / $total';
  }

  @override
  String get qotdPrevious => 'முந்தையது';

  @override
  String get qotdNext => 'அடுத்தது';

  @override
  String get qotdCheck => 'சரிபார்க்கவும்';

  @override
  String get qotdFinish => 'முடிக்கவும்';

  @override
  String get qotdProgressLabel => 'முடிந்தது';

  @override
  String get qotdExplanationTitle => 'விளக்கம்';

  @override
  String get qotdNoExplanation => 'விளக்கம் எதுவும் கிடைக்கவில்லை';

  @override
  String get qotdEmptyStateTitle => 'இன்று தினசரி கேள்விகள் இல்லை';

  @override
  String get qotdEmptyStateBody =>
      'உங்கள் கணக்கிற்காக இன்று கேள்விகள் அமைக்கப்படவில்லை. தொடர்ந்து கற்க பின்னர் வாருங்கள்!';

  @override
  String get qotdBackToDashboard => 'டாஷ்போர்டுக்கு திரும்பு';

  @override
  String get qotdNextQuestion => 'அடுத்த கேள்வி';

  @override
  String get qotdCheckAnswer => 'பதிலை சரிபார்';

  @override
  String get qotdOptionLabel => 'விருப்பம்';

  @override
  String get qotdSingleCorrect => 'ஒரே சரியான விடை';

  @override
  String get qotdMultipleCorrect => 'பல சரியான விடைகள்';

  @override
  String get qotdErrorSubmitAnswer =>
      'பதிலைச் சமர்ப்பிப்பதில் தோல்வி. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get free => 'இலவசம்';

  @override
  String get pdfPasswordProtectedTitle => 'கடவுச்சொல் பாதுகாக்கப்பட்டது';

  @override
  String get pdfPasswordProtectedMessage =>
      'இந்த ஆவணம் கடவுச்சொல் மூலம் பாதுகாக்கப்பட்டுள்ளது. பார்க்க கடவுச்சொல்லை உள்ளிடவும்.';

  @override
  String get pdfPasswordRequiredMessage =>
      'இந்த ஆவணத்தைப் பார்க்க கடவுச்சொல் தேவை.';

  @override
  String get pdfPasswordIncorrect =>
      'தவறான கடவுச்சொல். மீண்டும் முயற்சிக்கவும்.';

  @override
  String get pdfPasswordActionOpen => 'திறக்கவும்';

  @override
  String dashboardLiveClassTodayTime(String timeRange) {
    return 'இன்று, $timeRange';
  }

  @override
  String dashboardLiveClassStartsAt(String time) {
    return '$time-ல் தொடங்குகிறது';
  }

  @override
  String get dashboardLiveClassStatusLiveNow => 'நேரலை';

  @override
  String get dashboardLiveClassStatusUpcoming => 'வரவிருக்கும்';

  @override
  String get dashboardLiveClassStatusCompleted => 'முடிந்தது';

  @override
  String get dashboardLiveClassStatusCancelled => 'ரத்து செய்யப்பட்டது';

  @override
  String get dashboardLiveClassJoinNow => 'இப்போது சேரவும்';

  @override
  String get dashboardLiveClassWatchRecording => 'பதிவைக் காண்க';

  @override
  String get dashboardLiveClassCancelled =>
      'இந்த வகுப்பு ரத்து செய்யப்பட்டுள்ளது';

  @override
  String get enforceStudentDataTitle => 'முழுமையான சுயவிவரம்';

  @override
  String get enforceStudentDataLogout => 'வெளியேறு';

  @override
  String get enforceStudentDataContinue => 'பயன்பாட்டிற்குத் தொடரவும்';

  @override
  String get enforceStudentDataIncomplete =>
      'உங்கள் விவரங்களை முதலில் பூர்த்தி செய்து சேமிக்கவும்.';

  @override
  String get enforceStudentDataVerifyError =>
      'சுயவிவர விவரங்களைச் சரிபார்க்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get aiStoppedResponse => 'நிறுத்தப்பட்டது';

  @override
  String get aiAccessRestrictedTitle => 'AI அரட்டை கிடைக்கவில்லை';

  @override
  String get aiAccessRestrictedMessage =>
      'உங்கள் கணக்கிற்கு AI அரட்டை இயக்கப்படவில்லை.\nஉங்கள் நிர்வாகியைத் தொடர்பு கொள்ளவும்.';

  @override
  String get aiDeleteConversationTitle => 'உரையாடலை நீக்கவா?';

  @override
  String get aiDeleteConversationMessage =>
      'இந்த உரையாடலை நிச்சயமாக நீக்க விரும்புகிறீர்களா? இந்த செயலை மாற்ற முடியாது.';

  @override
  String aiDeleteConversationNamedMessage(String title) {
    return '\"$title\"-ஐ நிச்சயமாக நீக்க விரும்புகிறீர்களா? இந்தச் செயலைத் திரும்பப் பெற முடியாது.';
  }

  @override
  String get aiDeleteConversationAction => 'நீக்கு';

  @override
  String get aiConversationDeleted => 'உரையாடல் நீக்கப்பட்டது';

  @override
  String get aiCannotDeleteWhileGenerating =>
      'பதில் உருவாகும் போது உரையாடலை நீக்க முடியாது.';

  @override
  String get aiDeleteConversationFailed =>
      'உரையாடலை நீக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String aiDeleteConversationNamed(String title) {
    return '$title உரையாடலை நீக்கு';
  }

  @override
  String get aiRenameConversationAction => 'மறுபெயரிடு';

  @override
  String get aiCannotRenameWhileGenerating =>
      'பதில் உருவாகும் போது உரையாடலின் பெயரை மாற்ற முடியாது.';

  @override
  String get aiRenameConversationFailed =>
      'AI Chat-ஐ தொடர்பு கொள்ள முடியவில்லை. உங்கள் இணைய இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get cropImage => 'படத்தை செதுக்குக';

  @override
  String heroBannerPageIndicator(int current, int total) {
    return 'பக்கம் $current / $total';
  }

  @override
  String heroBannerFallbackTitle(int index) {
    return 'பேனர் $index';
  }

  @override
  String get enterYourAnswerHint => 'தயவுசெய்து உங்கள் பதிலை உள்ளிடவும்';

  @override
  String get appleIapUnavailableOnDevice =>
      'இந்த சாதனத்தில் App Store கொள்முதல்கள் கிடைக்கவில்லை.';

  @override
  String get appleIapLoadProductsFailed =>
      'App Store தயாரிப்புகளை ஏற்ற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get appleIapNotConfigured =>
      'இந்த தயாரிப்பிற்கு Apple In-App Purchase கட்டமைக்கப்படவில்லை.';

  @override
  String get appleIapProductUnavailable =>
      'இந்த தயாரிப்பு தற்போது App Store-இல் கிடைக்கவில்லை.';

  @override
  String get appleIapStartFailed => 'Apple In-App Purchase தொடங்க முடியவில்லை.';

  @override
  String get appleIapPurchaseFailed => 'Apple In-App Purchase தோல்வியடைந்தது.';

  @override
  String get appleIapCompleteFailed =>
      'Apple In-App Purchase முடிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get appleIapPendingApproval =>
      'கொள்முதல் ஒப்புதலுக்காக நிலுவையில் உள்ளது.';

  @override
  String get appleIapCancelled => 'கொள்முதல் ரத்து செய்யப்பட்டது.';

  @override
  String get appleIapSuccess => 'கொள்முதல் வெற்றிகரமாக முடிந்தது.';

  @override
  String get appleIapVerifyFailed =>
      'உங்கள் கொள்முதலைச் சரிபார்க்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get settingsPurchasesSection => 'கொள்முதல்கள்';

  @override
  String get appleIapRestorePurchases => 'கொள்முதல்களை மீட்டெடு';

  @override
  String get appleIapRestoreChecking =>
      'App Store கொள்முதல்களைச் சரிபார்க்கிறது...';

  @override
  String get appleIapRestoreSubtitle =>
      'முந்தைய Apple In-App Purchase-களை மீட்டெடுக்கவும்';

  @override
  String get appleIapRestoreSuccess =>
      'கொள்முதல்கள் வெற்றிகரமாக மீட்டெடுக்கப்பட்டன.';

  @override
  String get appleIapRestoreAlreadyAvailable =>
      'உங்கள் கொள்முதல்கள் ஏற்கனவே கிடைக்கின்றன.';

  @override
  String get appleIapRestoreExpired =>
      'முந்தைய சந்தா காலாவதியானதால் மீட்டெடுக்க முடியாது.';

  @override
  String get appleIapRestoreWrongAccount =>
      'இந்த Apple கொள்முதல் வேறொரு Testpress கணக்கிற்குச் சொந்தமானது.';

  @override
  String get appleIapRestoreEmpty =>
      'மீட்டெடுக்கக்கூடிய கொள்முதல்கள் எதுவும் கிடைக்கவில்லை.';

  @override
  String get appleIapRestoreFailed =>
      'கொள்முதல்களை மீட்டெடுக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get appleIapRestoreVerifyFailed =>
      'மீட்டெடுக்கப்பட்ட கொள்முதல்களைச் சரிபார்க்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get appleIapAlreadyPurchasedAnotherAccount =>
      'வேறொரு கணக்கில் ஏற்கனவே வாங்கப்பட்டது.';

  @override
  String get courseFolderSearchHint => 'Search learning materials...';

  @override
  String courseFolderSearchEmpty(String query) {
    return 'No results found for \"$query\"';
  }

  @override
  String get examChooseLanguage => 'தேர்வு மொழியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get examLanguageLookupFailed =>
      'தேர்வு மொழிகளைச் சரிபார்க்க முடியவில்லை. மீண்டும் முயலவும்.';

  @override
  String examLanguageWithCode(String code) {
    return 'மொழி ($code)';
  }

  @override
  String get customExamHistoryTitle => 'Custom exam history';

  @override
  String get customExamHistoryAllExamsLoaded => 'That\'s all your custom exams';

  @override
  String get customExamHistoryNoExamsYet => 'No custom exams yet';

  @override
  String get customExamHistoryEmptyDesc =>
      'Custom exams you take in this course will show up here.';

  @override
  String get customExamHistoryCreateButton => 'Create custom exam';

  @override
  String get customExamHistoryErrorTitle => 'Couldn\'t load your attempts';

  @override
  String get customExamHistoryErrorDesc =>
      'Check your internet connection and try again.';

  @override
  String get customExamHistoryRetakeDialogTitle => 'Retake this exam?';

  @override
  String customExamHistoryRetakeDialogDesc(String title) {
    return 'This starts a new attempt of “$title”.';
  }

  @override
  String get customExamHistoryRetakeStarting => 'Starting retake';

  @override
  String get customExamHistoryRetakeFailed =>
      'Failed to start retake. Please try again.';

  @override
  String get customExamHistoryRenameDialogTitle => 'Rename exam';

  @override
  String get customExamHistoryRenameHint => 'e.g. Physics revision';

  @override
  String get customExamHistoryRenamedSuccess => 'Exam renamed';

  @override
  String get customExamHistoryRenameFailed =>
      'Failed to rename exam. Please try again.';

  @override
  String get customExamHistoryActionResume => 'Resume';

  @override
  String get customExamHistoryActionReview => 'Review';

  @override
  String get customExamHistoryActionRetake => 'Retake';

  @override
  String get customExamHistoryActionRename => 'Rename';

  @override
  String get customExamHistoryAccuracy => 'Accuracy';

  @override
  String get customExamHistoryCorrect => 'Correct';

  @override
  String customExamHistoryTimeLeft(String time) {
    return '$time left';
  }

  @override
  String customExamHistoryStarted(String date) {
    return 'Started $date';
  }

  @override
  String get customExamHistoryMoreOptions => 'More options';

  @override
  String get customExamHistoryButtonSemantic => 'Custom exam history';

  @override
  String get customExamHistoryGroupInProgress => 'In progress';

  @override
  String get customExamHistoryGroupThisWeek => 'This week';

  @override
  String customExamHistoryGroupEarlierInMonth(String month) {
    return 'Earlier in $month';
  }

  @override
  String customExamHistoryTodayTime(String time) {
    return 'today, $time';
  }

  @override
  String customExamHistoryYesterdayTime(String time) {
    return 'yesterday, $time';
  }

  @override
  String get pdfLessonTabDocument => 'PDF';

  @override
  String get pdfAiGreeting =>
      'வணக்கம்! நான் உங்கள் AI கற்றல் உதவியாளர். இந்த ஆவணத்தைப் பற்றி எதுவும் கேளுங்கள்!';

  @override
  String get pdfMcqPracticeQuizSubtitle =>
      'இந்த ஆவணத்திற்கேற்ற பல்தேர்வு வினாக்களை உருவாக்கவும்.';

  @override
  String get pdfMcqNoQuestionsDesc =>
      'இந்த ஆவணத்திற்கான பயிற்சி வினாக்கள் இன்னும் இல்லை.';

  @override
  String get lessonTabAiSupport => 'AI-யிடம் கேட்க';

  @override
  String get lessonTabMcq => 'பயிற்சி வினாக்கள்';

  @override
  String get reviewTimeAnalyticsTitle => 'நேரப் பகுப்பாய்வு';

  @override
  String get reviewTimeAnalyticsDescription =>
      'ஒவ்வொரு கேள்விக்கும் எடுத்த நேரத்தை ஒப்பிடுங்கள்';

  @override
  String get reviewTimeAnalyticsUnavailable =>
      'இந்த முயற்சிக்கு நேரப் பகுப்பாய்வு கிடைக்கவில்லை.';

  @override
  String get reviewYourTime => 'உங்கள் நேரம்';

  @override
  String get reviewAverageTime => 'சராசரி';

  @override
  String get reviewBestTime => 'சிறந்த நேரம்';

  @override
  String reviewSeconds(String seconds) {
    return '$seconds வி';
  }

  @override
  String get reviewPartiallyCorrect => 'ஓரளவு சரி';

  @override
  String get reviewPendingEvaluation => 'மதிப்பீடு நிலுவையில் உள்ளது';

  @override
  String get reviewPercentageGotCorrect => 'சரியாகப் பதிலளித்தோர் சதவீதம்';

  @override
  String reviewMinutesSeconds(String minutes, String seconds) {
    return '$minutes நி $seconds வி';
  }

  @override
  String get stepUpAuthTitle => 'நீங்கள்தான் என்பதை உறுதிப்படுத்தவும்';

  @override
  String get stepUpAuthSubtitle =>
      'இந்தச் செயலைத் தொடர உங்கள் கடவுச்சொல்லை மீண்டும் உள்ளிடவும்.';

  @override
  String get stepUpAuthPasswordHint => 'உங்கள் கடவுச்சொல்லை உள்ளிடவும்';

  @override
  String get stepUpAuthConfirm => 'உறுதி செய்';

  @override
  String get stepUpAuthConfirming => 'உறுதி செய்கிறது...';

  @override
  String get stepUpAuthIncorrectPassword => 'தவறான கடவுச்சொல்';

  @override
  String stepUpAuthTryAgainIn(int seconds) {
    return '$seconds வி-இல் மீண்டும் முயலவும்';
  }

  @override
  String stepUpAuthRateLimited(int seconds) {
    return 'அதிக முயற்சிகள். $seconds வினாடிகளில் மீண்டும் முயலவும்.';
  }

  @override
  String get aiChatConversationLimitMessage =>
      'உரையாடல் செய்தி வரம்பை அடைந்துவிட்டது. தயவுசெய்து புதிய உரையாடலைத் தொடங்கவும்.';

  @override
  String get storeCustomFormTitle => 'பணம் செலுத்துவதற்கு முன்';

  @override
  String get storeCustomFormSubtitle =>
      'தொடர தேவையான விவரங்களைப் பூர்த்தி செய்யவும்.';

  @override
  String get storeCustomFormContinue => 'பணம் செலுத்துவதற்குத் தொடரவும்';

  @override
  String get storeCustomFormRequiredError => 'இந்தப் புலம் கட்டாயமானது.';

  @override
  String get storeCustomFormInvalidEmail =>
      'செல்லுபடியாகும் மின்னஞ்சல் முகவரியை உள்ளிடவும்.';

  @override
  String get storeCustomFormInvalidWebsite =>
      'http:// அல்லது https:// எனத் தொடங்கும் செல்லுபடியாகும் URL ஐ உள்ளிடவும்.';

  @override
  String get storeCustomFormInvalidNumber =>
      'செல்லுபடியாகும் முழு எண்ணை உள்ளிடவும்.';

  @override
  String get storeCustomFormInvalidDecimal =>
      'செல்லுபடியாகும் தசம எண்ணை உள்ளிடவும்.';

  @override
  String get storeCustomFormInvalidPattern =>
      'செல்லுபடியாகும் மதிப்பை உள்ளிடவும்.';

  @override
  String storeCustomFormFileTypeError(String extensions) {
    return 'ஆதரிக்கப்படாத கோப்பு வகை. அனுமதிக்கப்படுபவை: $extensions.';
  }

  @override
  String get storeCustomFormGenericError =>
      'உங்கள் பதில்களைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get storeCustomFormConsentRequired =>
      'தொடர தேவையான விதிமுறைகளை ஏற்கவும்.';
}
