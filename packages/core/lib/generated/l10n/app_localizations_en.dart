// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Cortex SDK';

  @override
  String get loginButton => 'Login';

  @override
  String get loginWelcomeBack => 'Welcome back';

  @override
  String get loginPasswordSubtitle =>
      'Sign in using your username and password';

  @override
  String get loginOtpSubtitle => 'Sign in using OTP verification';

  @override
  String get loginModePassword => 'Password';

  @override
  String get loginModeOtp => 'OTP';

  @override
  String get loginUsernameLabel => 'Username or email';

  @override
  String get loginUsernameHint => 'Enter username or email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordHint => 'Enter password';

  @override
  String get loginSigningIn => 'Signing in...';

  @override
  String get loginCountryCodeLabel => 'Country code';

  @override
  String get loginCountryCodeHint => '+91';

  @override
  String get loginPhoneNumberLabel => 'Phone number';

  @override
  String get loginPhoneNumberHint => '9876543210';

  @override
  String get loginEmailOptionalLabel => 'Email (optional)';

  @override
  String get loginEmailHint => 'student@example.com';

  @override
  String get loginGenerateOtp => 'Generate OTP';

  @override
  String get loginSendingOtp => 'Sending OTP...';

  @override
  String get loginOtpCodeLabel => 'OTP';

  @override
  String get loginOtpCodeHint => '1234';

  @override
  String get loginVerifyOtp => 'Verify OTP';

  @override
  String get loginVerifyingOtp => 'Verifying...';

  @override
  String get loginOtpSentInfo => 'OTP sent. Enter the code to continue.';

  @override
  String get loginErrorUsernamePasswordRequired =>
      'Username and password are required.';

  @override
  String get loginErrorOtpIdentityRequired =>
      'Country code and phone number are required for OTP.';

  @override
  String get loginErrorPhoneOtpRequired => 'Phone number and OTP are required.';

  @override
  String get loginErrorGenericRequest =>
      'Unable to complete request. Please try again.';

  @override
  String get loginErrorInvalidCredentials => 'Incorrect username or password.';

  @override
  String get loginErrorValidation =>
      'Please check and correct the entered fields.';

  @override
  String get loginErrorThrottled =>
      'Too many attempts. Please wait before retrying.';

  @override
  String get loginErrorLockout =>
      'This account is locked. Contact your administrator.';

  @override
  String get loginErrorNetwork =>
      'Network error. Check your internet connection.';

  @override
  String get loginErrorServer => 'Server error. Please try again shortly.';

  @override
  String get loginErrorGoogleTokenFailed =>
      'Failed to retrieve ID Token from Google.';

  @override
  String get loginSignIn => 'Log In';

  @override
  String get loginSignUp => 'Sign Up';

  @override
  String get loginSignUpPrompt => 'Don\'t have an account? ';

  @override
  String get loginAlreadyHaveAccount => 'Already have an account? ';

  @override
  String get loginForgotPassword => 'Forgot Password?';

  @override
  String get loginOr => 'Or';

  @override
  String get loginContinueWithMobile => 'Continue with Mobile';

  @override
  String get loginContinueWithGoogle => 'Continue with Google';

  @override
  String get loginMobileLoginTitle => 'Mobile Login';

  @override
  String get loginMobileLoginSubtitle => 'Enter your phone number to proceed';

  @override
  String get loginCountryCodeShortLabel => 'Code';

  @override
  String get loginContinue => 'Continue';

  @override
  String get loginSendViaSms => 'Send via SMS';

  @override
  String get loginSendViaWhatsApp => 'Send via WhatsApp';

  @override
  String get loginVerifyOtpTitle => 'Verify OTP';

  @override
  String get loginVerify => 'Verify';

  @override
  String loginResendCodeIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get loginDidntReceiveCode => 'Didn\'t receive the code? ';

  @override
  String get loginResend => 'Resend';

  @override
  String get loginResendViaSms => 'Resend via SMS';

  @override
  String get loginResendViaWhatsApp => 'Resend via WhatsApp';

  @override
  String get loginOtpError => 'Please enter a valid 4-digit OTP';

  @override
  String get loginResendSuccess => 'Code Resent Successfully!';

  @override
  String get loginResendSmsSuccess => 'Code sent again by SMS.';

  @override
  String get loginResendWhatsAppSuccess => 'Code sent again by WhatsApp.';

  @override
  String get loginResendFailed => 'Failed to resend code. Please try again.';

  @override
  String get loginForgotPasswordTitle => 'Forgot password';

  @override
  String get loginForgotPasswordSubtitle =>
      'Enter the email linked to your account. We\'ll send a verification code to reset your password.';

  @override
  String get loginForgotPasswordSent =>
      'We have sent a password reset link to your email.';

  @override
  String get loginSendResetLink => 'Send reset link';

  @override
  String get loginBackToLogin => 'Back to Login';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginEmailHintFull => 'Enter your email';

  @override
  String get loginEmailRequired => 'Please enter your email address.';

  @override
  String get signupSelectOption => 'Select an option';

  @override
  String get signupNoOptions => 'No options found.';

  @override
  String get signupSearchOptions => 'Search options';

  @override
  String get signupChooseFile => 'Choose file';

  @override
  String get signupFileSize => 'Choose a file between 1 byte and 10 MB.';

  @override
  String get signupAccountCreated =>
      'Your account was created. Complete any verification required by your institute, then sign in.';

  @override
  String get signupSmsInstructions =>
      'Enter the verification code sent to your phone.';

  @override
  String get signupSmsCode => 'Verification code';

  @override
  String get signupPhoneVerified =>
      'Your phone number is verified. If your institute requires approval, wait for it before signing in.';

  @override
  String get loginSignUpTitle => 'Sign up';

  @override
  String get loginEmailHintId => 'Enter your mail id';

  @override
  String get loginSignupUsernameLabel => 'Username';

  @override
  String get loginSignupUsernameHint => 'Enter your username';

  @override
  String get loginRequiredError => '*Required';

  @override
  String get loginPhoneNumberShortHint => '92726-05921';

  @override
  String get loginSetPasswordLabel => 'Set Password';

  @override
  String get loginRegister => 'Register';

  @override
  String get loginGoBack => 'Go back';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String loginEnterFieldHint(String field) {
    return 'Enter $field';
  }

  @override
  String loginOtpVerifySubtitle(String phone) {
    return 'Enter the 4 digit code sent to your $phone';
  }

  @override
  String loginOtpVerifyWhatsAppSubtitle(String phone) {
    return 'Enter the 4 digit code sent to your $phone on WhatsApp';
  }

  @override
  String get welcomeMessage => 'Welcome to Cortex';

  @override
  String get courseLibraryTitle => 'Cortex';

  @override
  String get courseLibrarySubtitle => 'Course Library';

  @override
  String get course_1_title => 'Flutter Fundamentals';

  @override
  String get course_1_description =>
      'Master the basics of Flutter development with hands-on projects and real-world examples.';

  @override
  String get course_2_title => 'Advanced State Management';

  @override
  String get course_2_description =>
      'Deep dive into state management patterns including Provider, Riverpod, and Bloc.';

  @override
  String get course_3_title => 'Custom Animations';

  @override
  String get course_3_description =>
      'Create stunning animations and transitions using Flutter\'s animation framework.';

  @override
  String get course_4_title => 'Firebase Integration';

  @override
  String get course_4_description =>
      'Build production-ready apps with Firebase authentication, Firestore, and cloud functions.';

  @override
  String get course_5_title => 'Testing Strategies';

  @override
  String get course_5_description =>
      'Write comprehensive unit, widget, and integration tests for bulletproof Flutter apps.';

  @override
  String get course_6_title => 'Performance Optimization';

  @override
  String get course_6_description =>
      'Optimize your Flutter apps for smooth 60fps performance on all devices.';

  @override
  String get labelStart => 'Start';

  @override
  String get labelContinue => 'Continue';

  @override
  String get labelRetry => 'Retry';

  @override
  String get labelLoading => 'Loading...';

  @override
  String get labelGeneral => 'General';

  @override
  String filterBy(String name) {
    return 'Filter by $name';
  }

  @override
  String get labelProgress => 'Progress';

  @override
  String get labelResume => 'Resume';

  @override
  String get labelPause => 'Pause';

  @override
  String get labelPaused => 'Paused';

  @override
  String get labelResumeDownload => 'Resume Download';

  @override
  String get labelDownloading => 'Downloading';

  @override
  String get labelDownloadAttachment => 'Download Attachment';

  @override
  String get labelViewDownloadedFile => 'View Downloaded File';

  @override
  String get labelCourseProgress => 'Course progress';

  @override
  String get labelPageLoadProgress => 'Page load progress';

  @override
  String get homeHeaderTitle => 'BrightMinds Academy';

  @override
  String get todayScheduleTitle => 'Today\'s Schedule';

  @override
  String get viewAllAction => 'View all';

  @override
  String get nowAndNextSection => 'NOW & NEXT';

  @override
  String get deadlinesSection => 'DEADLINES';

  @override
  String get upcomingTestsSection => 'UPCOMING TESTS';

  @override
  String get laterTodaySection => 'LATER TODAY';

  @override
  String get topLearnersTitle => 'Top Learners';

  @override
  String get updatesAnnouncementsTitle => 'Updates & Announcements';

  @override
  String get quickAccessTitle => 'Quick Access';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get shortcutRecordings => 'Recordings';

  @override
  String get shortcutPractice => 'Practice';

  @override
  String get shortcutTests => 'Tests';

  @override
  String get shortcutNotes => 'Notes';

  @override
  String get shortcutAskDoubt => 'Ask Doubt';

  @override
  String get shortcutSchedule => 'Schedule';

  @override
  String get learningPerformanceTitle => 'Learning Performance';

  @override
  String get profileLearningSnapshotTitle => 'Your learning at a glance';

  @override
  String get profileActiveCoursesTitle => 'Your active courses';

  @override
  String get profileRecentLearningTitle => 'Your recent learning';

  @override
  String get profileAccountSettingsTitle => 'Account & preferences';

  @override
  String get profileEditProfile => 'Edit Profile';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get notificationsLiveClassReminders => 'Live class reminders';

  @override
  String get notificationsLiveClassRemindersDesc =>
      'Get notified before your live classes start';

  @override
  String get notificationsTestAssessmentAlerts => 'Test and assessment alerts';

  @override
  String get notificationsTestAssessmentAlertsDesc =>
      'Reminders for upcoming tests and deadlines';

  @override
  String get notificationsAnnouncementsUpdates => 'Announcements and updates';

  @override
  String get notificationsAnnouncementsUpdatesDesc =>
      'Important news and platform updates';

  @override
  String get notificationsAchievementsBadges => 'Achievements and badges';

  @override
  String get notificationsAchievementsBadgesDesc =>
      'Celebrate when you earn achievements';

  @override
  String get notificationsStateOn => 'On';

  @override
  String get notificationsStateOff => 'Off';

  @override
  String get profileCertificates => 'Your certificates';

  @override
  String get profileLogout => 'Logout';

  @override
  String get logoutConfirmationTitle => 'Log out?';

  @override
  String get logoutConfirmationMessage =>
      'You\'ll need to log in again to access your account';

  @override
  String get logoutButtonLabel => 'Log out';

  @override
  String get certificatesEmptyPaidNewDesc => 'No certificates available yet';

  @override
  String get certificatesLockedBadge => 'COMPLETE COURSE TO UNLOCK';

  @override
  String get certificatesUnlockedBadge => 'CERTIFICATE OF COMPLETION';

  @override
  String get certificatesCourseProgress => 'Course progress';

  @override
  String get certificatesKeepGoing => 'Keep going to unlock your certificate';

  @override
  String get certificatesContinueCourse => 'Continue Course';

  @override
  String certificatesCompletedOn(String date) {
    return 'Completed on $date';
  }

  @override
  String get certificatesCertificateId => 'Certificate ID';

  @override
  String get certificatesViewCertificate => 'View Certificate';

  @override
  String get certificatesDownload => 'Download';

  @override
  String get certificatesPreviewTitle => 'Certificate Preview';

  @override
  String get certificatesShareAchievementTitle => 'Share your achievement';

  @override
  String get certificatesShareAchievementDescription =>
      'Download or share this certificate to showcase your accomplishment';

  @override
  String get certificatesShare => 'Share';

  @override
  String get certificatesHelpText =>
      'This certificate is digitally signed and can be verified using the certificate ID';

  @override
  String get certificatesCertificateOfCompletion => 'Certificate of Completion';

  @override
  String get certificatesCertifyLine => 'This is to certify that';

  @override
  String get certificatesCompletedCourseLine =>
      'has successfully completed the course';

  @override
  String certificatesAwardedOn(String date) {
    return 'Awarded on $date';
  }

  @override
  String get certificatesVerified => 'Verified';

  @override
  String get activityStatusStarted => 'Started';

  @override
  String activityScoreLabel(int score) {
    return 'Score: $score%';
  }

  @override
  String activityProgressLabel(int progress) {
    return '$progress% watched so far';
  }

  @override
  String get profileTabTitle => 'Profile';

  @override
  String profileMembershipLabel(String date) {
    return 'Learning with us since $date';
  }

  @override
  String get latestActivityLabel => 'Latest Activity';

  @override
  String streakMomentumLabel(int days) {
    return '$days-day momentum';
  }

  @override
  String weeklyHoursLabel(String hours) {
    return '${hours}h this week';
  }

  @override
  String get lessonsFinishedLabel => 'Lessons';

  @override
  String get testsAttemptedLabel => 'Tests';

  @override
  String get assessmentsDoneLabel => 'Assessments';

  @override
  String get strongestSubjectLabel => 'YOU\'RE STRONGEST IN';

  @override
  String get weakSubjectLabel => 'NEED FOCUS HERE';

  @override
  String get noActivityTitle => 'No study activity yet';

  @override
  String get noActivitySubtitle => 'Start with a session to build momentum';

  @override
  String get allCaughtUpTitle => 'All Caught Up!';

  @override
  String get noScheduledActivitiesSubtitle =>
      'No scheduled activities right now';

  @override
  String get liveLabel => 'LIVE';

  @override
  String get importantLabel => 'IMPORTANT';

  @override
  String testTypeLabel(String type) {
    return '$type Test';
  }

  @override
  String get achievementsLabel => 'Achievements';

  @override
  String moreBadgesLabel(int count) {
    return '+$count more';
  }

  @override
  String get drawerMenuTitle => 'Menu';

  @override
  String get drawerBookmark => 'Bookmark';

  @override
  String get drawerPosts => 'Announcements';

  @override
  String get drawerAnalytics => 'Analytics';

  @override
  String get drawerForum => 'Discussions Forum';

  @override
  String get drawerDoubts => 'Doubts';

  @override
  String get drawerCustomExam => 'Custom Exam';

  @override
  String get drawerOfflineExams => 'Offline Exams';

  @override
  String get drawerMyResults => 'My Results';

  @override
  String get drawerBrilliantPalaAnnouncements => 'Announcements';

  @override
  String get announcementsEmpty => 'No Announcement';

  @override
  String get announcementsColumnSerial => 'S.No.';

  @override
  String get announcementsColumnAction => 'Action';

  @override
  String announcementsPageSelectedSemantics(int page) {
    return 'Page $page, selected';
  }

  @override
  String announcementsPageSemantics(int page) {
    return 'Page $page';
  }

  @override
  String get announcementsSkeletonSubject => 'Loading announcement subject';

  @override
  String get drawerLiveClasses => 'Live Classes';

  @override
  String get liveClassesTitle => 'Live Classes';

  @override
  String get liveClassesCalendarView => 'Calendar view';

  @override
  String get liveClassesCalendarSubtitle =>
      'Switch to calendar to see classes by date';

  @override
  String get liveClassesToggleCalendarSemantics => 'Toggle Calendar View';

  @override
  String get liveClassesNoClassesFound => 'No classes found';

  @override
  String get liveClassesFilterAll => 'All';

  @override
  String get liveClassesFilterLive => 'Live';

  @override
  String get liveClassesFilterUpcoming => 'Upcoming';

  @override
  String get liveClassesFilterCompleted => 'Completed';

  @override
  String get liveClassesFilterCancelled => 'Cancelled';

  @override
  String get liveClassesNoClassesScheduledForDay =>
      'No classes scheduled for this day';

  @override
  String liveClassesDurationMins(Object minutes) {
    return '$minutes mins';
  }

  @override
  String get liveClassesListSemanticsLabel => 'Live classes list';

  @override
  String get liveClassesAgendaSemanticsLabel => 'Live classes agenda';

  @override
  String get noDownloadedExamAvailable => 'No downloaded exam available';

  @override
  String get drawerReports => 'Reports';

  @override
  String get drawerMyReport => 'My report';

  @override
  String get drawerMessages => 'Chat with Us';

  @override
  String get notes => 'Notes';

  @override
  String get messagesTitle => 'Chat with Us';

  @override
  String get couldNotOpenLink => 'Could not open the link';

  @override
  String get drawerProfile => 'Profile';

  @override
  String get drawerSettings => 'App Settings';

  @override
  String get drawerLoginActivity => 'Login Activity';

  @override
  String get drawerLogout => 'Logout';

  @override
  String get drawerPrivacy => 'Privacy Policy';

  @override
  String get drawerThemeLight => 'Light Mode';

  @override
  String get drawerThemeDark => 'Dark Mode';

  @override
  String drawerVersion(String version) {
    return 'Version - $version';
  }

  @override
  String get studyTabTitle => 'Study';

  @override
  String get studySearchHint => 'Search courses';

  @override
  String get studyYourCoursesTitle => 'Your Courses';

  @override
  String get studyLessonsTitle => 'Lessons';

  @override
  String get noCoursesAvailable => 'No courses available';

  @override
  String get selectExamToViewQuestions =>
      'Select an exam to view question papers';

  @override
  String get filterVideo => 'Videos';

  @override
  String get filterAssessment => 'Assessments';

  @override
  String get filterTest => 'Tests';

  @override
  String get filterNotes => 'Notes';

  @override
  String get filterAttachment => 'Attachments';

  @override
  String get resumeStudyHeader => 'Resume Study';

  @override
  String get labelCompleted => 'completed';

  @override
  String get errorGenericTitle => 'Something went wrong';

  @override
  String get errorGenericMessage =>
      'Failed to load data. Please check your connection and try again.';

  @override
  String get errorLessonLoad =>
      'Failed to load lesson. Please check your connection.';

  @override
  String errorLoadingLesson(String error) {
    return 'Error loading lesson: $error';
  }

  @override
  String get noQuestionsFound => 'No questions found.';

  @override
  String get semanticExamStatistics => 'Exam statistics';

  @override
  String get semanticMarksPerQuestion => 'Marks per question';

  @override
  String get semanticExamTimeline => 'Exam timeline';

  @override
  String get lessonNotFound => 'Lesson not found';

  @override
  String get labelLessonsPlural => 'lessons';

  @override
  String get labelContentsPlural => 'contents';

  @override
  String get curriculumBackButton => 'Back';

  @override
  String get commonCloseButton => 'Close';

  @override
  String curriculumChaptersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Chapters',
      one: '1 Chapter',
    );
    return '$_temp0';
  }

  @override
  String courseContentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contents',
      one: '1 content',
    );
    return '$_temp0';
  }

  @override
  String openCourse(String title) {
    return 'Open course: $title';
  }

  @override
  String get filterAll => 'All';

  @override
  String get curriculumLessonsLabel => 'Lessons';

  @override
  String get curriculumAssessmentsLabel => 'Assessments';

  @override
  String curriculumTestsCompletedLabel(Object count) {
    return '$count tests completed';
  }

  @override
  String chapterIndexLabel(int index, String title) {
    return 'Chapter $index: $title';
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
  String get statusLocked => 'Locked';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get chapterStatusRunning => 'Running';

  @override
  String get chapterStatusUpcoming => 'Upcoming';

  @override
  String get chapterStatusHistory => 'History';

  @override
  String get chapterTypeVideo => 'Video Lesson';

  @override
  String get chapterTypePdf => 'PDF Notes';

  @override
  String get chapterTypeAssessment => 'Practice Assessment';

  @override
  String get chapterTypeTest => 'Test';

  @override
  String get chapterTypeLiveStream => 'Live Stream';

  @override
  String get chapterTypeEmbed => 'Embed Content';

  @override
  String get chapterTypeNotes => 'Notes';

  @override
  String get chapterTypeAttachment => 'Attachment';

  @override
  String get chapterTypeAssignment => 'Assignment';

  @override
  String get chapterTypeUnknown => 'Unknown';

  @override
  String get chapterNoContent => 'No content available';

  @override
  String get chapterNotFound => 'Chapter not found';

  @override
  String lessonXofY(int index, int total) {
    return 'Lesson $index of $total';
  }

  @override
  String get lessonBookmarkAdd => 'Add bookmark';

  @override
  String get lessonBookmarkRemove => 'Remove bookmark';

  @override
  String get lessonDownload => 'Download';

  @override
  String get lessonMarkCompleted => 'Mark as completed';

  @override
  String get lessonMoreActions => 'More actions';

  @override
  String get navigationPrevious => 'Previous';

  @override
  String get navigationNext => 'Next';

  @override
  String openDetailedLesson(String title) {
    return 'Open lesson: $title';
  }

  @override
  String openChatSession(String title) {
    return 'Open chat: $title';
  }

  @override
  String get videoLessonTabNotes => 'Notes';

  @override
  String get videoLessonTabTranscript => 'Transcript';

  @override
  String get videoLessonSyncToVideo => 'Sync to Video';

  @override
  String get videoLessonTabAskDoubt => 'Ask Doubt';

  @override
  String get videoLessonTabAiSupport => 'Ask AI';

  @override
  String get videoLessonLectureNotes => 'Lecture Notes';

  @override
  String get videoLessonDownloadPdf => 'Download PDF';

  @override
  String get videoLessonKeyFormula => 'Key Formula';

  @override
  String get videoLessonTranscript => 'Video Transcript';

  @override
  String get videoLessonContinueNext => 'Continue to Next Lesson';

  @override
  String get videoLessonAskYourDoubt => 'Ask Your Doubt';

  @override
  String get videoLessonDoubtDescription =>
      'Have a question about this lecture? Our expert instructors will answer within 24 hours.';

  @override
  String get videoLessonRecentDoubts => 'Recent Doubts';

  @override
  String get videoLessonPostYourDoubt => 'Post Your Doubt';

  @override
  String get videoLessonDoubtHint =>
      'Type your question here... Be specific about what you\'re confused about.';

  @override
  String videoLessonCharacterCount(int current, int max) {
    return '$current/$max characters';
  }

  @override
  String get videoLessonSubmitDoubt => 'Submit Doubt';

  @override
  String get videoLessonPending => 'Pending';

  @override
  String get videoLessonAiHint => 'Ask a question about this lesson...';

  @override
  String get videoLessonTabMcq => 'MCQ';

  @override
  String get videoMcqGenerating => 'Generating practice questions with AI...';

  @override
  String get videoMcqRetry => 'Retry';

  @override
  String get videoMcqNoQuestionsGenerated => 'No questions generated';

  @override
  String get videoMcqNoQuestionsDesc =>
      'There are no practice MCQs available for this video lesson yet.';

  @override
  String get videoMcqFailedToLoad =>
      'Failed to load MCQ questions. Please try again.';

  @override
  String get videoAiGreeting =>
      'Hello! I\'m your AI study assistant. Ask me anything about this lecture!';

  @override
  String get videoTranscodingProcessing =>
      'This video is currently being processed. Please check back shortly.';

  @override
  String get videoProcessingTitle => 'Video is Being Processed';

  @override
  String get videoAiThinking => 'Thinking';

  @override
  String get videoAiError =>
      'Sorry, I encountered an error while processing your request. Please try again.';

  @override
  String get videoAiSessionError =>
      'Unable to start AI session. Please try again.';

  @override
  String get videoMcqSessionError =>
      'Unable to start AI session for quiz generation. Please try again.';

  @override
  String get videoMcqPracticeQuizTitle => 'AI Practice Quiz';

  @override
  String get videoMcqPracticeQuizSubtitle =>
      'Generate multiple-choice questions tailored to this video lesson.';

  @override
  String get videoMcqGenerateButton => 'Generate MCQs';

  @override
  String get videoMcqSeeHint => 'See Hint';

  @override
  String get videoMcqHideHint => 'Hide Hint';

  @override
  String get videoMcqExplanation => 'Explanation';

  @override
  String get videoMcqQuizCompleted => 'Quiz Completed!';

  @override
  String get videoMcqRetakeQuiz => 'Retake Quiz';

  @override
  String get videoMcqBack => 'Back';

  @override
  String get videoMcqQuizOptions => 'Quiz Options';

  @override
  String get videoMcqDifficultyLevel => 'Difficulty Level';

  @override
  String get videoMcqApplyOptions => 'Apply Options';

  @override
  String videoMcqQuestionsCount(int count) {
    return '$count Questions';
  }

  @override
  String get videoMcqDifficultyEasy => 'Easy';

  @override
  String get videoMcqDifficultyMedium => 'Medium';

  @override
  String get videoMcqDifficultyHard => 'Hard';

  @override
  String get videoMcqPreviousQuestion => 'Previous Question';

  @override
  String get videoMcqNextQuestion => 'Next Question';

  @override
  String get videoMcqPracticeTestHeading => 'Practice Test';

  @override
  String videoMcqAnsweredCount(int count) {
    return '$count answered';
  }

  @override
  String get videoMcqCheckAnswer => 'Check Answer';

  @override
  String get videoMcqPrevious => 'Previous';

  @override
  String get videoMcqNext => 'Next';

  @override
  String get videoMcqCorrect => 'Correct!';

  @override
  String get videoMcqIncorrect => 'Incorrect';

  @override
  String get videoMcqQuestionsPaletteTitle => 'Questions';

  @override
  String get videoAiSendMessage => 'Send Message';

  @override
  String get videoAiSenderAi => 'AI';

  @override
  String get videoAiSenderYou => 'You';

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
    return '$correct out of $total Correct ($percentage%)';
  }

  @override
  String get testExit => 'Exit Test';

  @override
  String testTimeLeft(Object time) {
    return '$time left';
  }

  @override
  String testQuestionXofY(int index, int total) {
    return 'Question $index of $total';
  }

  @override
  String get testSaved => 'Saved';

  @override
  String get testMarked => 'Marked';

  @override
  String get testMarkForReview => 'Mark for Review';

  @override
  String get testSkipQuestion => 'Skip This Question';

  @override
  String get testExplicitlySkipped => 'Explicitly skipped';

  @override
  String get testClearResponse => 'Clear Response';

  @override
  String get testPrevious => 'Previous';

  @override
  String get testNext => 'Next';

  @override
  String get testFinish => 'Finish';

  @override
  String testViewAllQuestions(Object answered, Object total) {
    return 'View All Questions ($answered/$total answered)';
  }

  @override
  String get testViewAllQuestionsShort => 'View All Questions';

  @override
  String get testCompleteTitle => 'Test Complete!';

  @override
  String get testCompleteSubtitle =>
      'Great job! You\'ve completed the practice test.';

  @override
  String get testRetake => 'Retake Test';

  @override
  String get testBackToChapter => 'Back to Chapter';

  @override
  String testScorePercentage(Object percentage) {
    return '$percentage%';
  }

  @override
  String testScoreSummary(Object correct, Object total) {
    return '$correct out of $total correct';
  }

  @override
  String get testPaletteTitle => 'Hey! Review Your Answers';

  @override
  String testPaletteAnsweredCount(Object answered, Object total) {
    return '$answered of $total answered';
  }

  @override
  String get testStatusNotVisited => 'Unanswered';

  @override
  String get testStatusAnswered => 'Answered';

  @override
  String get testStatusMarked => 'Marked';

  @override
  String get testStatusAnsweredMarked => 'Answered & Reviewed';

  @override
  String testAttemptXofY(int index, int total) {
    return 'Attempt $index of $total';
  }

  @override
  String get testSelectAllApply => 'Select all that apply';

  @override
  String get testSubmitConfirmationTitle => 'Submit Test?';

  @override
  String testSubmitConfirmationBody(int answered, int total) {
    return 'You have answered $answered out of $total questions.';
  }

  @override
  String testSubmitConfirmationUnanswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions remain unanswered',
      one: '1 question remains unanswered',
      zero: 'All questions answered',
    );
    return '$_temp0';
  }

  @override
  String get labelCancel => 'Cancel';

  @override
  String get labelSubmitNow => 'Submit Now';

  @override
  String get testSubmittedTitle => 'Test Submitted!';

  @override
  String get testSubmittedBody =>
      'Your test has been successfully submitted. Review your answers or view detailed analytics.';

  @override
  String get testReview => 'Review';

  @override
  String get testReviewAnswers => 'Review Answers';

  @override
  String get testViewAnalytics => 'View Analytics';

  @override
  String get assessmentCheckAnswer => 'Check Answer';

  @override
  String get assessmentCorrect => 'Correct!';

  @override
  String get assessmentIncorrect => 'Not quite right';

  @override
  String get assessmentTryAgain => 'Try Again';

  @override
  String get assessmentNext => 'Next';

  @override
  String get assessmentExplanation => 'Explanation';

  @override
  String get assessmentPracticeComplete => 'Practice Assessment Complete!';

  @override
  String get assessmentExit => 'Exit Assessment';

  @override
  String get assessmentPaletteTitle => 'Question Palette';

  @override
  String get assessmentUnanswered => 'Unanswered';

  @override
  String get assessmentBackToChapter => 'Back to Chapter';

  @override
  String get examReviewTitle => 'Exam Review';

  @override
  String get examReviewFilterWrong => 'Wrong';

  @override
  String get examReviewFilterCorrect => 'Correct';

  @override
  String get examReviewFilterUnanswered => 'Unanswered';

  @override
  String get examReviewCorrectAnswerLabel => 'Correct Answer:';

  @override
  String get examReviewYourAnswerLabel => 'Your Answer:';

  @override
  String get examReviewFilterAnswered => 'Answered';

  @override
  String get labelAskDoubt => 'Ask Doubt';

  @override
  String get labelComment => 'Comment';

  @override
  String get labelReport => 'Report';

  @override
  String get labelReported => 'Reported';

  @override
  String get labelOverallSummary => 'Overall Summary';

  @override
  String get labelFilter => 'Filter:';

  @override
  String get labelAccuracy => 'Accuracy';

  @override
  String get labelScore => 'Score';

  @override
  String get labelTimeTaken => 'Time Taken';

  @override
  String get labelPercentile => 'Percentile';

  @override
  String get labelRank => 'Rank';

  @override
  String get labelPerformance => 'Performance';

  @override
  String get labelSubject => 'Subject';

  @override
  String get labelAttempted => 'Attempted';

  @override
  String get labelTotalQuestions => 'Total Questions';

  @override
  String get performanceExcellent => 'Excellent';

  @override
  String get performanceGood => 'Good';

  @override
  String get performanceAverage => 'Average';

  @override
  String get performancePoor => 'Poor';

  @override
  String get recommendationHigh => 'High';

  @override
  String get recommendationMedium => 'Medium';

  @override
  String get recommendationLow => 'Low';

  @override
  String get reviewAskDoubtTitle => 'Ask a Doubt';

  @override
  String get reviewSubmitDoubt => 'Submit Doubt';

  @override
  String get reviewAddCommentTitle => 'Add Comment';

  @override
  String get reviewPostComment => 'Post Comment';

  @override
  String get reviewReportIssueTitle => 'Report Issue';

  @override
  String get reviewSubmitReport => 'Submit Report';

  @override
  String get reviewReportReasonRequired => 'Please Select Reason to continue';

  @override
  String get reviewReportSuccess => 'Report submitted successfully';

  @override
  String get reviewReportFailed => 'Failed to submit report';

  @override
  String reviewReportIssueWithQuestion(int number) {
    return 'Report an issue with Question $number';
  }

  @override
  String get reviewDescribeDoubtHint => 'Describe your doubt here...';

  @override
  String get reviewWriteCommentHint => 'Write your comment...';

  @override
  String get reviewReportOptionErrorInQuestion => 'Error in Question';

  @override
  String get reviewReportOptionIncorrectAnswer => 'Incorrect Answer';

  @override
  String get reviewReportOptionNoExplanation => 'No Explanation';

  @override
  String get reviewReportOptionIncompleteExplanation =>
      'Incomplete Explanation';

  @override
  String get reviewReportOptionOthers => 'Others';

  @override
  String get reviewReportDetailsHint => 'Additional details (optional)...';

  @override
  String reviewShareThoughtsOnQuestion(int number) {
    return 'Share your thoughts on Question $number';
  }

  @override
  String reviewQuestionLabel(String number) {
    return 'Question $number';
  }

  @override
  String get examsEmptyStateDesc =>
      'No exams available right now. Please check back later.';

  @override
  String get customExamTitle => 'Custom Exam';

  @override
  String get customExamCourseSelectionInfo =>
      'After selecting a course, you can choose subjects, difficulty level, test mode and number of questions.';

  @override
  String get customExamLoadingCourse => 'Loading course name...';

  @override
  String get customExamSelectedCourse => 'Selected Course';

  @override
  String get customExamQuestionType => 'Question Type';

  @override
  String get customExamSelectQuestionType => 'Select the type of questions';

  @override
  String get customExamTestMode => 'Test Mode';

  @override
  String get customExamChooseTestExperience => 'Choose the test experience';

  @override
  String get customExamNumberOfQuestions => 'Number of Questions';

  @override
  String get customExamChooseNumberOfQuestions =>
      'Choose the number of questions';

  @override
  String get customExamSelectOneOrMoreSubjects => 'Select one or more subjects';

  @override
  String get customExamSelectDifficultyLevel => 'Select difficulty level';

  @override
  String customExamRemoveItem(String item) {
    return 'Remove $item';
  }

  @override
  String get reviewEmptyStateMessage => 'No questions found for this filter.';

  @override
  String reviewAnswersTitle(String title) {
    return 'Review Answers - $title';
  }

  @override
  String reviewQuestionCount(int current, int total) {
    return '$current of $total';
  }

  @override
  String get settingsAppearanceTitle => 'Appearance';

  @override
  String get settingsPlaybackTitle => 'Learning & Playback';

  @override
  String get settingsAccessibilityTitle => 'Accessibility';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsVideoQuality => 'Video quality';

  @override
  String get settingsVideoQualityCaption =>
      'Set your preferred default quality';

  @override
  String get settingsAutoPlay => 'Auto-play next lesson';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get settingsHighContrast => 'High Contrast';

  @override
  String get settingsDescription => 'Customize your learning experience';

  @override
  String get settingsThemeLightMode => 'Light mode';

  @override
  String get settingsThemeDarkMode => 'Dark mode';

  @override
  String get settingsThemeSystemDefault => 'System default';

  @override
  String get settingsPlaybackDescription => 'Choose playback quality';

  @override
  String get settingsTextSizeDescription => 'Adjust reading comfort';

  @override
  String get settingsRecommended => 'Recommended';

  @override
  String get settingsDefault => 'Default';

  @override
  String get settingsAutoPlaySubtitle => 'Automatically start the next lesson';

  @override
  String get settingsRememberPlaybackSpeed => 'Remember playback speed';

  @override
  String get settingsRememberPlaybackSpeedSubtitle =>
      'Start each video at the speed you last used';

  @override
  String playbackSpeedRestored(String speed) {
    return 'Playing at ${speed}X';
  }

  @override
  String get playbackSpeedReset => 'Reset';

  @override
  String rememberPlaybackSpeedPrompt(String speed) {
    return 'Remember ${speed}X for future videos?';
  }

  @override
  String get actionYes => 'Yes';

  @override
  String get actionNo => 'No';

  @override
  String get settingsHighContrastSubtitle => 'Increase visual contrast';

  @override
  String get editProfileTitle => 'Edit Profile';

  @override
  String get editProfileNameLabel => 'Full Name';

  @override
  String get editProfileNameHint => 'Enter your full name';

  @override
  String get editProfileEmailLabel => 'Email';

  @override
  String get editProfileEmailHint => 'Enter your email address';

  @override
  String get editProfileEmailHelper => 'Email cannot be changed';

  @override
  String get editProfilePhoneLabel => 'Phone Number';

  @override
  String get editProfilePhoneHint => 'Enter your phone number';

  @override
  String get editProfileSave => 'Save';

  @override
  String get editProfileSuccess => 'Profile updated successfully';

  @override
  String get editProfileErrorNameEmpty => 'Name cannot be empty';

  @override
  String get editProfilePhotoLabel => 'Profile Photo';

  @override
  String get editProfileChangePhoto => 'Change photo';

  @override
  String get editProfileAvatarSheetTitle => 'Change Profile Picture';

  @override
  String get editProfileCamera => 'Camera';

  @override
  String get editProfileGallery => 'Gallery';

  @override
  String get editProfileRemovePhoto => 'Remove photo';

  @override
  String get storeTabTitle => 'Store';

  @override
  String get storeSearchHint => 'Search products';

  @override
  String get storeSearchResultsTitle => 'Search Results';

  @override
  String get storeTrendingTitle => 'Trending Now';

  @override
  String get storeRecommendedTitle => 'Recommended For You';

  @override
  String get storeShortLessonsTitle => 'Most Viewed Videos';

  @override
  String get storePopularTestsTitle => 'Popular Tests';

  @override
  String get storeStudyTipsTitle => 'Study Tips & Updates';

  @override
  String get storeFilterTrending => 'Trending';

  @override
  String get storeFilterRecommended => 'Recommended';

  @override
  String get storeFilterShortLessons => 'Short Lessons';

  @override
  String get storeFilterPopular => 'Popular';

  @override
  String get storeFilterStudyTips => 'Study Tips';

  @override
  String get editProfileFirstNameLabel => 'First Name';

  @override
  String get editProfileFirstNameHint => 'Enter your first name';

  @override
  String get editProfileLastNameLabel => 'Last Name';

  @override
  String get editProfileLastNameHint => 'Enter your last name';

  @override
  String get labelMock => 'Mock';

  @override
  String get labelPractice => 'Practice';

  @override
  String get forumTitle => 'Discussion Forum';

  @override
  String get forumFilterTitle => 'Filters';

  @override
  String get forumFilterByActivity => 'Filter by Activity';

  @override
  String get forumFilterClearAll => 'Clear All';

  @override
  String get commonBackSemantic => 'Back';

  @override
  String get commonClearSearchSemantic => 'Clear search';

  @override
  String get forumFilterSemantic => 'Filter';

  @override
  String get forumFilterActivityPosted => 'Posted by me';

  @override
  String get forumFilterActivityCommented => 'Commented by me';

  @override
  String get forumFilterActivityLiked => 'Liked by me';

  @override
  String get forumFilterActivityBookmarked => 'Bookmarked by me';

  @override
  String get forumSortRecent => 'Recent';

  @override
  String get forumSortMostLiked => 'Most Liked';

  @override
  String get forumSortMostViewed => 'Most Viewed';

  @override
  String get forumSelectCourse => 'Select a course to view discussions';

  @override
  String forumThreadsCount(int count) {
    return '$count Threads';
  }

  @override
  String forumUnansweredCount(int count) {
    return '$count Unanswered';
  }

  @override
  String get forumLabelAnswered => 'Answered';

  @override
  String get forumLabelUnanswered => 'Unanswered';

  @override
  String get forumSearchDiscussions => 'Search discussions';

  @override
  String get forumCreatePost => 'Create New Post';

  @override
  String get forumNoDiscussions => 'No discussions found yet';

  @override
  String get forumDiscussion => 'Discussion';

  @override
  String get forumReplyPlaceholder => 'Write your reply here...';

  @override
  String get forumCreateNewPost => 'Create New Post';

  @override
  String get forumPostTitleHint => 'Add a title...';

  @override
  String get forumPostDescriptionHint => 'Describe your question in detail...';

  @override
  String get forumPostSubjectLabel => 'Title';

  @override
  String get forumPostDescriptionLabel => 'Description';

  @override
  String get forumPostCategoryLabel => 'Category';

  @override
  String get forumPostSelectCategoryTitle => 'Select Category';

  @override
  String get forumButtonSubmit => 'Submit';

  @override
  String get forumButtonCancel => 'Cancel';

  @override
  String attachmentSize(String size) {
    return 'Size: $size';
  }

  @override
  String get attachmentDownload => 'Download';

  @override
  String get attachmentDownloading => 'Downloading...';

  @override
  String get attachmentViewFile => 'View Downloaded File';

  @override
  String get dashboardWhatsNewTitle => 'What\'s New';

  @override
  String get dashboardRecentlyCompletedTitle => 'Recently Completed';

  @override
  String get dashboardResumeTitle => 'Resume Learning';

  @override
  String get dashboardPopularCoursesTitle => 'Popular Courses';

  @override
  String get dashboardRecentlyAddedTitle => 'Recently Added';

  @override
  String get downloadsTitle => 'Downloads';

  @override
  String get downloadsVideosTab => 'Videos';

  @override
  String get downloadsAttachmentsTab => 'Attachments';

  @override
  String downloadsVideosTabCount(int count) {
    return 'Videos ($count)';
  }

  @override
  String downloadsAttachmentsTabCount(int count) {
    return 'Attachments ($count)';
  }

  @override
  String get downloadsEmpty => 'No downloads found';

  @override
  String get downloadsEmptyVideosSubtitle =>
      'Your downloaded videos will appear here';

  @override
  String get downloadsEmptyAttachmentsSubtitle =>
      'Your downloaded files will appear here';

  @override
  String downloadsTotalVideos(int count) {
    return 'Total videos: $count';
  }

  @override
  String downloadsTotalFiles(int count) {
    return 'Total files: $count';
  }

  @override
  String downloadsStorageUsed(String size) {
    return '$size used';
  }

  @override
  String get doubtsEmptyTitle => 'No doubts found';

  @override
  String get doubtsHeaderAskDoubt => 'Ask a Doubt';

  @override
  String get doubtsSearchHint => 'Search doubts';

  @override
  String get doubtsLabelUnanswered => 'Unanswered';

  @override
  String get doubtsLabelAnswered => 'Answered';

  @override
  String doubtsReplyCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replies',
      one: '1 reply',
    );
    return '$_temp0';
  }

  @override
  String get doubtsFormTitleLabel => 'What is your doubt about?';

  @override
  String get doubtsFormTitleHint =>
      'e.g I\'m unable to understand this question';

  @override
  String get doubtsFormTitleError =>
      'This field is required. Please enter a title describing your doubt.';

  @override
  String get doubtsFormDescriptionLabel => 'Explain in detail about your doubt';

  @override
  String get doubtsFormDescriptionError =>
      'This field is required. Please enter a detailed description of your doubt.';

  @override
  String get doubtsFormCategoryLabel => 'Select Topic';

  @override
  String get doubtsFormCategoryError =>
      'This field is required. Please select a topic.';

  @override
  String get doubtsFormAttachmentsLabel => 'Attachments (Optional)';

  @override
  String get doubtsFormUploadAction => 'Upload Image or PDF';

  @override
  String get doubtsFormSubmitAction => 'Submit Doubt';

  @override
  String get doubtsFormNextAction => 'Next';

  @override
  String get doubtsSubmitSheetTitle => 'How would you like to ask?';

  @override
  String get doubtsSubmitSheetAskAi => 'Ask AI';

  @override
  String get doubtsSubmitSheetAskAiDesc =>
      'Get an instant AI-generated answer for your doubt';

  @override
  String get doubtsSubmitSheetAskMentor => 'Ask Mentor';

  @override
  String get doubtsSubmitSheetAskMentorDesc =>
      'Get assistance from a mentor for your doubt';

  @override
  String get doubtsSubmitSuccessMessage => 'Doubt submitted successfully';

  @override
  String get doubtsSubmitErrorMessage =>
      'Failed to submit doubt. Please try again.';

  @override
  String get doubtsFormCancelAction => 'Cancel';

  @override
  String get doubtsFormTopicsLabel => 'Topics';

  @override
  String get doubtsFormIdkLabel => 'I don\'t know';

  @override
  String get doubtsFormFailedToLoadTopics => 'Failed to load topics';

  @override
  String get examInstructions => 'Exam Instructions';

  @override
  String get startExam => 'Start Exam';

  @override
  String get examTotalQuestions => 'Total Questions';

  @override
  String get examDuration => 'Duration';

  @override
  String get examTotalMarks => 'Total Marks';

  @override
  String get examCorrectAnswer => 'Correct Answer';

  @override
  String get examWrongAnswer => 'Wrong Answer';

  @override
  String get examStartsOn => 'Starts On';

  @override
  String get examEndsOn => 'Ends On';

  @override
  String get examForever => 'Forever';

  @override
  String get examDetailsTitle => 'Exam Details';

  @override
  String get errorCannotStartExam => 'Oops! Cannot start exam';

  @override
  String get errorUnknownOccurred => 'An unknown error occurred.';

  @override
  String get actionGoBack => 'Go Back';

  @override
  String get nextSubject => 'Next Subject';

  @override
  String get nextSection => 'Next Section';

  @override
  String get doubtDetailTitle => 'Doubt';

  @override
  String get errorFailedToLoadReplies => 'Failed to load replies';

  @override
  String get errorFailedToLoadDoubtDetails => 'Failed to load doubt details';

  @override
  String get labelMentor => 'Mentor';

  @override
  String get infoPageTitle => 'Learning Resources';

  @override
  String get infoPageSubtitle => 'Select a resource to view details';

  @override
  String get infoPageEmptyState => 'No learning resources available yet.';

  @override
  String get infoPageLoadError => 'Failed to load resources. Please try again.';

  @override
  String infoPageOpenCourse(String title) {
    return 'Open $title';
  }

  @override
  String infoPageLessonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lessons',
      one: '1 Lesson',
    );
    return '$_temp0';
  }

  @override
  String get videoLessonNoTranscriptAvailable =>
      'No transcript available for this lesson.';

  @override
  String get videoLessonTranscriptionInProgress => 'Transcription in progress';

  @override
  String get videoLessonTranscriptionInProgressDesc =>
      'We are currently generating the transcript for this video. Please check back shortly.';

  @override
  String get videoLessonFailedToLoadTranscript => 'Failed to load transcript.';

  @override
  String get videoLessonNoNotesAvailable =>
      'No notes available for this lesson.';

  @override
  String get videoLessonNotesEmpty => 'Notes are currently empty.';

  @override
  String get videoLessonFailedToLoadNotes => 'Failed to load lecture notes.';

  @override
  String get labelSave => 'Save';

  @override
  String get labelUncategorized => 'Uncategorized';

  @override
  String get labelNewFolder => 'New Folder';

  @override
  String get actionCreateNewFolder => 'Create new folder';

  @override
  String get hintEnterFolderName => 'Enter Folder name';

  @override
  String get hintExampleFolderName => 'e.g. Physics, Revision';

  @override
  String get errorFailedToLoadFolders => 'Failed to load folders.';

  @override
  String get errorFailedToCreateFolder =>
      'Failed to create folder. Please try again.';

  @override
  String get errorFailedToRenameFolder =>
      'Failed to rename folder. Please try again.';

  @override
  String get bookmarkSaveToFolders => 'Save to playlist or folders';

  @override
  String get bookmarkSaveTo => 'Save to...';

  @override
  String bookmarkAddedToFolder(String folderName) {
    return 'Added bookmark to $folderName';
  }

  @override
  String bookmarkMovedToFolder(String folderName) {
    return 'Moved bookmark to $folderName';
  }

  @override
  String bookmarkRemovedFromFolder(String folderName) {
    return 'Removed bookmark from $folderName';
  }

  @override
  String get bookmarkRemoved => 'Bookmark removed';

  @override
  String get errorFailedToUpdateBookmark =>
      'Failed to update bookmark. Please try again.';

  @override
  String get errorFailedToRemoveBookmark =>
      'Failed to remove bookmark. Please try again.';

  @override
  String lessonSpecializedViewerRequired(String type) {
    return 'Specialized viewer required for $type';
  }

  @override
  String get leaderboardTitle => 'Leaderboard';

  @override
  String get leaderboardRankListTab => 'Rank List';

  @override
  String get leaderboardCompetitorsTab => 'Competitors';

  @override
  String get leaderboardTimelineThisWeek => 'This Week';

  @override
  String get leaderboardTimelineThisMonth => 'This Month';

  @override
  String get leaderboardTimelineAllTime => 'All Time';

  @override
  String get leaderboardNoLearnersFound => 'No learners found';

  @override
  String get leaderboardErrorLoading => 'Error loading leaderboard';

  @override
  String get leaderboardNoCompetitorsFound => 'No competitors found';

  @override
  String get leaderboardErrorLoadingCompetitors => 'Error loading competitors';

  @override
  String get leaderboardYouSuffix => ' (You)';

  @override
  String get loginActivityCurrentDevice => 'Current Device';

  @override
  String get loginActivityNoActivityFound => 'No login activity found';

  @override
  String get loginActivityLogoutOtherDevices => 'Logout other devices';

  @override
  String get loginActivityLogoutSuccess =>
      'Successfully logged out of other devices';

  @override
  String get actionCloseDoubt => 'Close Doubt';

  @override
  String get messageDoubtResolved => 'This doubt has been marked as resolved.';

  @override
  String get messageDiscussionClosed =>
      'This discussion thread is closed and read-only.';

  @override
  String get loginActivityLogoutFailed => 'Failed to logout';

  @override
  String get forumErrorFailedToCreatePost => 'Failed to create post';

  @override
  String get forumErrorDiscussionNotFound => 'Discussion not found';

  @override
  String get forumErrorLoadingComments => 'Error loading comments';

  @override
  String get forumCommentsEmptyTitle => 'No Comments Yet';

  @override
  String get forumCommentsEmptySubtitle =>
      'Be the first to reply to this thread.';

  @override
  String forumRepliesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Replies',
      one: '1 Reply',
    );
    return '$_temp0';
  }

  @override
  String get forumRoleInstructor => 'Instructor';

  @override
  String get forumPendingModeration => 'Pending Moderation';

  @override
  String get forumErrorFailedToPostReply => 'Failed to post reply';

  @override
  String get noAnnouncementsFound => 'No announcements found.';

  @override
  String get commentsDisabledByAdmin =>
      'Comments are disabled for this post by Administrator';

  @override
  String bookmarkFolderItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get bookmarksTitle => 'Bookmarks';

  @override
  String get bookmarkFilterAllContents => 'All contents';

  @override
  String get bookmarkFilterQuestions => 'Questions';

  @override
  String get bookmarkFilterVideos => 'Videos';

  @override
  String get bookmarkFilterPDFs => 'PDFs';

  @override
  String get bookmarkFilterNotes => 'Notes';

  @override
  String get bookmarkFilterExamsAndQuiz => 'Exams and Quiz';

  @override
  String get bookmarkFilterLiveClasses => 'Live Classes';

  @override
  String get bookmarkSortRecent => 'Recent';

  @override
  String get bookmarkSortOldest => 'Oldest';

  @override
  String get bookmarkSortLastlyOpened => 'Lastly opened';

  @override
  String get bookmarkTabAll => 'All';

  @override
  String get bookmarkTabFolders => 'Folders';

  @override
  String get bookmarkActionRenameFolder => 'Rename Folder';

  @override
  String get bookmarkActionDeleteFolder => 'Delete Folder';

  @override
  String get bookmarkActionMoveBookmark => 'Move Bookmark';

  @override
  String get bookmarkActionRemoveBookmark => 'Remove Bookmark';

  @override
  String get bookmarkDeleteFolderConfirmation =>
      'Are you sure you want to delete this folder?';

  @override
  String get bookmarkLabelContentType => 'Content Type';

  @override
  String get bookmarkLabelSortBy => 'Sort by';

  @override
  String get bookmarkActionCreateFolder => 'Create folder';

  @override
  String get bookmarkLabelName => 'Name';

  @override
  String get bookmarkActionDelete => 'Delete';

  @override
  String get actionCheck => 'Check';

  @override
  String get examModeSelectTitle => 'Select Exam Mode';

  @override
  String get examModeRegularTitle => 'Regular Mode';

  @override
  String get examModeRegularDesc => 'Take standard exam with a timer.';

  @override
  String get examModeQuizTitle => 'Quiz Mode';

  @override
  String get examModeQuizDesc => 'Check answers as you go.';

  @override
  String get resumeExamOnline => 'Resume Exam Online';

  @override
  String get startExamOnline => 'Start Exam Online';

  @override
  String get retakeExamOnline => 'Retake';

  @override
  String get retakeIncorrectExamOnline => 'Retake Incorrect';

  @override
  String get examMaxAttemptsReached =>
      'You have reached the maximum attempts for this exam.';

  @override
  String get examPreviousAttempts => 'Previous Attempts';

  @override
  String get examAttachFile => 'Add file';

  @override
  String get examFilesOnlineModeOnly =>
      'File answers are available in regular online exams.';

  @override
  String get examFileSaveFailed =>
      'Could not save the file answer. Please try again.';

  @override
  String get examFileTooLarge => 'Choose a file that is 50 MB or smaller.';

  @override
  String examFileAttachment(int number) {
    return 'File $number';
  }

  @override
  String get examFilePreview => 'Preview';

  @override
  String get labelDate => 'Date';

  @override
  String get analyticsInvalidTopicId => 'Invalid Topic ID';

  @override
  String get analyticsTopicNotFound => 'Topic not found';

  @override
  String analyticsErrorLoadingTopic(String error) {
    return 'Error loading topic analytics: $error';
  }

  @override
  String get analyticsSubCategory => 'Sub Category';

  @override
  String get analyticsStrength => 'Strength';

  @override
  String get analyticsWeakness => 'Weakness';

  @override
  String get analyticsUnanswered => 'Unanswered';

  @override
  String get analyticsCorrect => 'Correct';

  @override
  String get analyticsIncorrect => 'Incorrect';

  @override
  String get analyticsAccuracy => 'Accuracy';

  @override
  String get analyticsNoSubjectsFound => 'No subjects found.';

  @override
  String filterEmptyStateMessage(String name) {
    return 'No $name found.';
  }

  @override
  String get labelExams => 'exams';

  @override
  String get analyticsStrengthCorrect => 'Strength / Correct';

  @override
  String get analyticsWeaknessIncorrect => 'Weakness / Incorrect';

  @override
  String get analyticsSubjectUppercase => 'SUBJECT';

  @override
  String get analyticsCorrectUppercase => 'CORRECT';

  @override
  String get analyticsIncorrectUppercase => 'INCORRECT';

  @override
  String get analyticsUnansweredUppercase => 'UNANSWERED';

  @override
  String get analyticsFilterSubjects => 'Filter subjects';

  @override
  String get analyticsGraphReports => 'Graph Reports';

  @override
  String get analyticsTableReports => 'Table Reports';

  @override
  String analyticsSelectTab(String label) {
    return 'Select $label tab';
  }

  @override
  String get customExamCreateTitle => 'Custom Exam';

  @override
  String get customExamSelectCourse => 'Select a course';

  @override
  String get customExamSearchCourses => 'Search courses';

  @override
  String get customExamNoCoursesFound => 'No courses found';

  @override
  String get customExamStepScope => 'Step 1: Practice Scope';

  @override
  String get customExamFullCourse => 'Full Course Practice';

  @override
  String get customExamCoverAllTopics => 'Cover all topics';

  @override
  String get customExamSpecificCourse => 'Practice a specific course';

  @override
  String customExamCoursePrefix(String name) {
    return 'Course: $name';
  }

  @override
  String get customExamStepSource => 'Step 2: Question Source';

  @override
  String get customExamSourcePrevYear => 'Previous Year Questions';

  @override
  String get customExamSourceBoard => 'Board Papers';

  @override
  String get customExamSourceImportant => 'Important Questions';

  @override
  String get customExamStepCount => 'Step 3: Number of Questions';

  @override
  String get customExamStepDifficulty => 'Step 4: Difficulty Level';

  @override
  String get customExamDiffEasy => 'Easy';

  @override
  String get customExamDiffMedium => 'Medium';

  @override
  String get customExamDiffHard => 'Hard';

  @override
  String get customExamDiffMixed => 'Mixed';

  @override
  String get customExamStepMode => 'Step 5: Attempt Mode';

  @override
  String get customExamModeQuiz => 'Quiz';

  @override
  String get customExamModeQuizDesc =>
      'Get instant feedback and explanations after each question';

  @override
  String get customExamModeTest => 'Test';

  @override
  String get customExamModeTestDesc =>
      'Attempt like a real exam with a timer and final result';

  @override
  String get customExamBtnCreate => 'Custom Exam';

  @override
  String get customExamBtnGoBack => 'Go back';

  @override
  String customExamCountLabel(int count) {
    return '$count questions';
  }

  @override
  String get customExamSelectAtLeastOneSubject =>
      'Please select at least one subject';

  @override
  String get customExamDifficultyLevel => 'Difficulty Level';

  @override
  String get customExamGenerateCustomExam => 'Generate Custom Exam';

  @override
  String get customExamPleaseSelectAtLeastOneQuestionType =>
      'Please select at least one question type';

  @override
  String get customExamPleaseSelectTestMode => 'Please select a test mode';

  @override
  String get customExamErrorLoading => 'Error loading courses';

  @override
  String get customExamSelectSubjects => 'Select Subjects';

  @override
  String get customExamDailyLimitExhausted =>
      'You have exhausted your daily limits for custom exams.';

  @override
  String get customExamMonthlyLimitExhausted =>
      'You have exhausted your monthly limits for custom exams.';

  @override
  String get examsTabTitle => 'Exams';

  @override
  String get availableExamCoursesTitle => 'Available Exam Courses';

  @override
  String get testSubmitting => 'Submitting test...';

  @override
  String get reviewSubjectPerformanceTitle => 'Subject-wise Performance';

  @override
  String get labelOverallPerformance => 'Overall Performance';

  @override
  String get labelSectionPerformance => 'Section Performance';

  @override
  String get reviewSubjectPerformanceDesc =>
      'Breakdown of your performance across each subject';

  @override
  String reviewSubjectAnalyticsError(String error) {
    return 'Failed to load subject analytics: $error';
  }

  @override
  String testScoreResult(String score) {
    return 'Your Score: $score';
  }

  @override
  String get reviewPerformanceOverviewTitle => 'Performance Overview';

  @override
  String get reviewSubjectPerformanceTileDesc =>
      'Analyze your performance across different subjects';

  @override
  String get reviewExamReviewTitle => 'Exam Review';

  @override
  String get reviewExamReviewDesc =>
      'Review each question with answers and explanations';

  @override
  String reviewAnalyticsForTitle(String title) {
    return 'Review Analytics for $title';
  }

  @override
  String get defaultStudentName => 'Student';

  @override
  String get examCompletedLabel => 'Exam completed';

  @override
  String get downloadingExam => 'Downloading Exam...';

  @override
  String get resumeOfflineExam => 'Resume offline exam';

  @override
  String get startOfflineExam => 'Start offline exam';

  @override
  String get downloadExamOffline => 'Download Exam (Offline)';

  @override
  String get testSavedLocallyOffline =>
      'Test saved locally. Results will be available once synced.';

  @override
  String get offlineExamSavedToast =>
      'Exam saved. Connect to the internet and tap Sync to submit.';

  @override
  String get inProgressStatus => 'In Progress';

  @override
  String get syncingStatus => 'Syncing…';

  @override
  String get pendingSyncStatus => 'Pending Sync';

  @override
  String get submittedStatus => 'Submitted';

  @override
  String get syncExamAction => 'Sync';

  @override
  String get examSyncSuccessToast => 'Exam synced successfully.';

  @override
  String get examSyncFailedToast =>
      'Failed to sync exam. Please check your internet connection.';

  @override
  String get noAnswerGiven => '(No answer given)';

  @override
  String get correctAnswerLabel => 'Correct Answer:';

  @override
  String get errorOfflineDataNotFound =>
      'Exam data not found. Your answers may not be submitted.';

  @override
  String get reviewScore => 'Score';

  @override
  String get reviewPerformanceExcellent => 'Excellent Performance';

  @override
  String get reviewPerformanceAverage => 'Average Performance';

  @override
  String get reviewPerformanceLow => 'Needs Improvement';

  @override
  String get reviewAttempted => 'Attempted';

  @override
  String get reviewCorrect => 'Correct';

  @override
  String get reviewAccuracy => 'Accuracy';

  @override
  String get reviewTimeTaken => 'Time Taken';

  @override
  String get reviewRank => 'Rank';

  @override
  String get reviewPercentile => 'Percentile';

  @override
  String get reviewOfTotal => 'of total';

  @override
  String get lessonDetails => 'Lesson Details';

  @override
  String questionIdArgs(String id) {
    return 'Question ID: $id';
  }

  @override
  String get customExamPleaseSelectDifficultyLevel =>
      'Please select a difficulty level';

  @override
  String get storeProductBack => 'Back';

  @override
  String get storeSelectPlan => 'Select Plan';

  @override
  String get storeBuyNow => 'Buy Now';

  @override
  String get storeProceedToBuy => 'Proceed to Buy';

  @override
  String get storeSubscribe => 'Subscribe';

  @override
  String get storeSelectPlanToProceed =>
      'Select a plan to proceed with your purchase';

  @override
  String get storeSpecialDiscountApplied => 'Special discount applied';

  @override
  String get storeSpecialDiscount => 'SPECIAL DISCOUNT';

  @override
  String storeSelectedPlanTapToChange(String plan) {
    return 'Selected plan: $plan. Tap to change.';
  }

  @override
  String get storeCheckoutComingSoon => 'Checkout flow coming soon';

  @override
  String storeValidityDays(String days) {
    return 'Validity: $days days';
  }

  @override
  String storeFromTo(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String get storeNoProductsFound => 'No products found.';

  @override
  String get storeProductsLabel => 'Products';

  @override
  String get storeCategoriesLabel => 'Categories';

  @override
  String storePlanSelected(String planName, String price) {
    return '$planName, $price, selected';
  }

  @override
  String storePlanUnselected(String planName, String price) {
    return '$planName, $price';
  }

  @override
  String get storeDescription => 'Description';

  @override
  String get storeCurriculum => 'Curriculum';

  @override
  String get storeMeetYourFaculty => 'Meet your faculty';

  @override
  String get storeMeetYourFacultyDescription =>
      'Learn about the expert instructors teaching this course';

  @override
  String get storeFacultyIntroduction => 'Faculty Introduction';

  @override
  String storeTaughtBy(String name) {
    return 'Taught by $name';
  }

  @override
  String storeTaughtByAndMore(String name, int count) {
    return 'Taught by $name and $count more';
  }

  @override
  String storeYearsTeaching(int years) {
    return '$years years teaching';
  }

  @override
  String get storeIntroVideo => 'Intro video';

  @override
  String get storeFacultyProfile => 'Faculty profile';

  @override
  String get storeHighlights => 'Highlights';

  @override
  String get storeQualifications => 'Qualifications';

  @override
  String get storeAbout => 'About';

  @override
  String get storeTeachesInThisProduct => 'Teaches in this product';

  @override
  String get storeNowShowing => 'Now showing';

  @override
  String get storeWatchIntro => 'Watch intro';

  @override
  String storeIntroForCourse(String course) {
    return 'Intro for $course';
  }

  @override
  String get storeShowFewer => 'Show fewer';

  @override
  String storeShowAllFaculty(int count) {
    return 'Show all $count faculty';
  }

  @override
  String get storeHaveDiscountCode => 'Have a discount code?';

  @override
  String get storePayInstallments => 'Pay in installments';

  @override
  String get storeDiscountCoupon => 'Discount Coupon';

  @override
  String get storeChoosePlan => 'Choose a Plan';

  @override
  String get storeChooseAPlan => 'Choose a plan';

  @override
  String get storePickPlanSubtitle =>
      'Pick the plan that fits you and how long you need it.';

  @override
  String get storeComparePlans => 'Compare plans';

  @override
  String get storePlansLabel => 'Plans';

  @override
  String get storeCourses => 'Courses';

  @override
  String storeCourseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses',
      one: '1 course',
    );
    return '$_temp0';
  }

  @override
  String storeBenefitCount(int count, int total) {
    return '$count of $total benefits';
  }

  @override
  String get storeWhatYouGet => 'What you get';

  @override
  String get storePlanBenefits => 'Plan Benefits';

  @override
  String storePlanNotAvailableForDuration(String duration) {
    return 'Not available for $duration.';
  }

  @override
  String storePlanAvailableForDuration(String duration) {
    return 'Available for $duration.';
  }

  @override
  String get storeBenefitIncluded => 'Included';

  @override
  String get storeBenefitNotIncluded => 'Not included';

  @override
  String storePayAmountNow(String amount) {
    return 'Pay ₹$amount now';
  }

  @override
  String storeCouponAppliedSuccess(String total) {
    return 'Coupon applied successfully! New total: $total';
  }

  @override
  String get storeCoupon => 'COUPON';

  @override
  String get storeCouponApplied => 'Coupon applied';

  @override
  String get storeCouponAppliedSuccessfully => 'Coupon applied successfully';

  @override
  String storeYouSaved(String amount) {
    return 'You saved ₹$amount';
  }

  @override
  String storeAmountSaved(String amount) {
    return '₹$amount saved!';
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
    return 'Installment $installment';
  }

  @override
  String get storeCouponHint => 'Enter Coupon Code';

  @override
  String get storeApplyCoupon => 'APPLY';

  @override
  String get storeNoInstallmentPlans =>
      'No installment plans available for this product.';

  @override
  String get storeLoading => 'Loading...';

  @override
  String get storeFailedToLoadPlans => 'Failed to load plans';

  @override
  String storeInstallmentPlansCalculationBase(String price) {
    return 'Installment plans are calculated based on the original price of ₹$price.';
  }

  @override
  String storePaidOn(String date) {
    return 'Paid on $date';
  }

  @override
  String get storeNoContentAvailable => 'No content available';

  @override
  String get storeFailedToLoadContents => 'Failed to load contents';

  @override
  String get storeBuyToUnlock => 'Buy to Unlock';

  @override
  String get storeFreePreview => 'Free Preview';

  @override
  String storeDurationYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String storeDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get paymentProcessing => 'Processing your payment...';

  @override
  String get paymentSuccessful => 'Payment Successful!';

  @override
  String get paymentSuccessDescription =>
      'Your enrollment has been confirmed successfully.';

  @override
  String get paymentFailed => 'Payment Failed';

  @override
  String get paymentFailedDescription =>
      'Something went wrong. Please try again.';

  @override
  String get paymentPending => 'Payment Pending';

  @override
  String get paymentPendingDescription => 'Your payment is being processed.';

  @override
  String get paymentCancelled => 'Payment Cancelled';

  @override
  String get paymentCancelledDescription => 'You cancelled the payment.';

  @override
  String get paymentStartLearning => 'Start Learning';

  @override
  String get paymentBackToHome => 'Back to Home';

  @override
  String get paymentTryAgain => 'Try Again';

  @override
  String get paymentCancel => 'Cancel';

  @override
  String get reviewExploreDetailsTitle => 'Explore More Details';

  @override
  String get downloadedStatus => 'Downloaded';

  @override
  String get pdfWatermarkFallbackText => 'Downloaded';

  @override
  String get totalQuestionsLabel => 'Total Qus';

  @override
  String get deleteAction => 'Delete';

  @override
  String get attendExamAction => 'Attend Exam';

  @override
  String get openExamAction => 'Open';

  @override
  String get examDeletedToast => 'Exam deleted';

  @override
  String get deleteExamTitle => 'Delete Exam?';

  @override
  String get deleteExamConfirmationMessage =>
      'Are you sure you want to delete this downloaded exam?';

  @override
  String get aiSupportTitle => 'AI Chat';

  @override
  String get aiSupportAskingAi => 'ASKING AI';

  @override
  String get contentAccessEnded => 'Your access to this content has ended!';

  @override
  String get completePreviousContentToUnlock =>
      'Complete previous content to unlock';

  @override
  String get accessExpired => 'Access expired';

  @override
  String contentAvailableOn(String date) {
    return 'Available on $date';
  }

  @override
  String accessExpiredOn(String date) {
    return 'Access expired on $date';
  }

  @override
  String get alreadyDownloadedTitle => 'Already downloaded';

  @override
  String get alreadyDownloadedMessage => 'This file is already in your device.';

  @override
  String get openFileAction => 'Open File';

  @override
  String get downloadAgainAction => 'Download Again';

  @override
  String get downloadCompleted => 'Download completed';

  @override
  String get downloadStarted => 'Download started';

  @override
  String get downloadingFile => 'Downloading...';

  @override
  String get viewAction => 'View';

  @override
  String get sessionExpiredTitle => 'Session Ended';

  @override
  String get sessionExpiredIconSemantics => 'Session ended icon';

  @override
  String get sessionExpiredLoginButton => 'Login Again';

  @override
  String get sessionExpiredFallbackMessage =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorNoInternetTitle => 'Connection Error';

  @override
  String get errorSetupConnectionTitle => 'No internet';

  @override
  String get errorSetupConnectionMessage =>
      'Connect to the internet to set up the app and try again.';

  @override
  String get errorTimeoutTitle => 'Request Timeout';

  @override
  String get errorSessionExpiredTitle => 'Session Expired';

  @override
  String get errorAccessDeniedTitle => 'Access Denied';

  @override
  String get errorNotFoundTitle => 'Not Found';

  @override
  String get errorServerTitle => 'Server Error';

  @override
  String get errorServerMessage =>
      'The server is having trouble. Please try again later.';

  @override
  String get errorRateLimitedTitle => 'Too Many Requests';

  @override
  String get labelConfirm => 'Confirm';

  @override
  String get labelRemove => 'Remove';

  @override
  String get labelClose => 'Close';

  @override
  String get labelDone => 'Done';

  @override
  String get dialogDeleteVideoTitle => 'Delete Video';

  @override
  String get dialogDeleteVideoContent =>
      'Are you sure you want to delete this downloaded video?';

  @override
  String get dialogDeleteDownloadTitle => 'Delete Download';

  @override
  String get dialogDeleteDownloadContent =>
      'Are you sure you want to delete this downloaded item?';

  @override
  String get dialogRemoveBookmarkTitle => 'Remove Bookmark';

  @override
  String get dialogRemoveBookmarkContent =>
      'Are you sure you want to remove this bookmark?';

  @override
  String get dialogCloseDoubtTitle => 'Close Doubt';

  @override
  String get dialogCloseDoubtContent =>
      'Are you sure you want to close this doubt?';

  @override
  String get dialogDeleteFolderTitle => 'Delete Folder';

  @override
  String get dialogDeleteFolderContent =>
      'Are you sure you want to delete this folder?';

  @override
  String get customExamSelectModeTitle => 'Select Mode';

  @override
  String get customExamSelectModeDesc =>
      'Choose how you want to take this exam.';

  @override
  String get customExamPracticeQuizTitle => 'Practice Quiz';

  @override
  String get customExamPracticeQuizDesc => 'Answers revealed immediately';

  @override
  String get customExamRegularTitle => 'Regular Exam';

  @override
  String get customExamRegularDesc => 'Timed · results at the end';

  @override
  String get customExamGenerating => 'Generating...';

  @override
  String get customExamStart => 'Start Exam';

  @override
  String get customExamNext => 'Next';

  @override
  String get customExamAll => 'All';

  @override
  String get customExamErrorLoadingConfig => 'Error loading config';

  @override
  String get customExamQuestionsLabel => 'Questions';

  @override
  String get customExamQuestionTypes => 'Question Types';

  @override
  String get customExamAllSubjects => 'All Subjects';

  @override
  String customExamAllOfSubject(String subject) {
    return 'All of $subject';
  }

  @override
  String get customExamEmptyStateTitle => 'No Questionnaires added yet';

  @override
  String get customExamEmptyStateDesc =>
      'Build your perfect test by combining subjects, difficulties, and question types.';

  @override
  String get customExamAddQuestionnaire => 'Add Questionnaire';

  @override
  String get customExamAddMoreQuestionnaires => 'Add more Questionnaires';

  @override
  String customExamLimitReached(int used, int total) {
    return 'Limit Reached ($used/$total)';
  }

  @override
  String get customExamTotalQuestions => 'Total Questions';

  @override
  String customExamRemainingQuestions(int remaining) {
    return 'You have $remaining questions remaining for this exam.';
  }

  @override
  String get pullToRefresh => 'Pull to refresh';

  @override
  String get refreshFailed => 'Refresh failed. Please try again.';

  @override
  String get liveStreamDuration => 'Duration';

  @override
  String get liveStreamStartTime => 'Start Time';

  @override
  String get liveStreamAttendClass => 'Attend Class';

  @override
  String get liveStreamNoRecordingTitle => 'Recording Not Available';

  @override
  String get liveStreamNoRecordingMessage =>
      'No recording is available for this class.';

  @override
  String get liveStreamNotStartedTitle => 'Not started';

  @override
  String get liveStreamWaitingForHost =>
      'Waiting for host to start the video conference';

  @override
  String get liveStreamEndedTitle => 'Ended';

  @override
  String get liveStreamEndedMessage => 'This meeting has ended.';

  @override
  String get liveStreamScheduledDefault => 'This content is scheduled';

  @override
  String get liveStreamSessionDetails => 'Session Details';

  @override
  String get liveStreamStatus => 'Status';

  @override
  String get liveStreamStatusLive => 'Live';

  @override
  String get liveStreamJoinFailed =>
      'Failed to join the meeting. Please try again.';

  @override
  String get teamsPermissionRequired =>
      'Camera and microphone access is required. Enable them in Settings to join.';

  @override
  String get teamsJoinMeetingLoading => 'Joining meeting...';

  @override
  String get teamsMissingJoinLink => 'Meeting link is missing';

  @override
  String get zoomPermissionRequired =>
      'Camera and microphone access is required. Enable them in Settings to join.';

  @override
  String get zoomJoinMeetingLoading => 'Joining meeting...';

  @override
  String get zoomPermissionDialogTitle => 'Camera & microphone required';

  @override
  String get zoomPermissionDialogContent =>
      'Camera and microphone access is blocked. Open Settings and enable them to use audio and video in this meeting.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get notNow => 'Not now';

  @override
  String get meetingParticipantDefaultName => 'Participant';

  @override
  String get aiStudyCompanionTitle => 'Your AI study companion';

  @override
  String get aiWelcomeSubtitle =>
      'Ask questions, understand concepts,\nand learn faster.';

  @override
  String get aiStartNewChat => 'Start new chat';

  @override
  String get aiRecentChatsHeader => 'Recent chats';

  @override
  String get aiViewAllRecentChats => 'View All';

  @override
  String get aiNewChatHeader => 'New Chat';

  @override
  String get aiComposerGreeting => 'How can I help you today?';

  @override
  String get aiChatHistoryTitle => 'Chat History';

  @override
  String get aiHistoryToday => 'Today';

  @override
  String get aiHistoryYesterday => 'Yesterday';

  @override
  String get aiHistoryPrevious7Days => 'Previous 7 days';

  @override
  String get aiNoChatHistory => 'No conversations yet';

  @override
  String get aiInitErrorBanner =>
      'Unable to connect to AI assistant. Check your connection.';

  @override
  String get aiComposerPlaceholder => 'Message';

  @override
  String get aiComposerAttachImage => 'Upload an image';

  @override
  String get aiComposerTakePhoto => 'Take a photo';

  @override
  String get aiComposerSendMessage => 'Send message';

  @override
  String get aiComposerDeleteAttachment => 'Remove attachment';

  @override
  String get aiComposerAttachmentUploadFailed => 'Failed to upload image';

  @override
  String get aiChatPermissionRequired =>
      'Permission is required to attach images. Please enable it in Settings.';

  @override
  String get aiChatAttachmentSizeExceeded =>
      'Image size exceeds the 5 MB limit.';

  @override
  String get aiChatUnsupportedImageFormat =>
      'Only JPEG, PNG, and WebP images are supported.';

  @override
  String get aiAssistantLabel => 'AI Assistant';

  @override
  String get aiGenerationError =>
      'Couldn\'t generate a response. Please try again.';

  @override
  String get aiTryAgain => 'Try again';

  @override
  String get aiCopyMessageSemantic => 'Copy message';

  @override
  String aiMoreActionsSemantic(String title) {
    return 'More actions: $title';
  }

  @override
  String get aiMessageSendFailed => 'Couldn\'t send message. ';

  @override
  String get aiRetrySendMessageSemantic => 'Tap to retry sending message';

  @override
  String get aiTapToRetry => 'Tap to retry';

  @override
  String get aiMessageSending => 'Sending...';

  @override
  String get aiGeneratingResponse => 'Generating response...';

  @override
  String get aiEmptyStateTitle => 'What can I help with?';

  @override
  String get aiSuggestionExplainConcept => 'Explain concept';

  @override
  String get aiSuggestionSolveProblem => 'Solve problem';

  @override
  String get aiSuggestionPracticeQuestions => 'Practice questions';

  @override
  String get aiSuggestionStudyTips => 'Study tips';

  @override
  String get aiSuggestionExplainConceptPrompt => 'Explain the concept of ';

  @override
  String get aiSuggestionSolveProblemPrompt => 'Help me solve this problem: ';

  @override
  String get aiSuggestionPracticeQuestionsPrompt =>
      'Give me practice questions on ';

  @override
  String get aiSuggestionStudyTipsPrompt => 'Give me study tips for ';

  @override
  String get announcementsQuickLinks => 'Quick Links';

  @override
  String get announcementsFilterByCategory => 'Filter by Category';

  @override
  String get announcementsAllPosts => 'All Posts';

  @override
  String get announcementsCloseFilter => 'Close category filter';

  @override
  String get announcementsFilterAction => 'Filter categories';

  @override
  String announcementsClearCategoryFilter(String category) {
    return 'Clear $category filter';
  }

  @override
  String announcementsSelectedFilter(String category) {
    return 'Selected filter: $category. Tap to change filter';
  }

  @override
  String get qotdTitle => 'Daily Questions';

  @override
  String get qotdEmptyState => 'No questions available today.';

  @override
  String get qotdErrorFailedToLoad => 'Failed to load daily questions';

  @override
  String get qotdRetry => 'Retry';

  @override
  String qotdAttemptedCount(int attempted, int total) {
    return '$attempted / $total Attempted';
  }

  @override
  String get qotdSubtitleCompleted =>
      'Fantastic job! You\'ve conquered today\'s challenge. Keep up the momentum!';

  @override
  String qotdSubtitleInProgress(int remaining) {
    return 'You\'re on track to finish your daily goal. Just $remaining more questions to go!';
  }

  @override
  String get qotdSubtitleNotStarted =>
      'Kickstart your learning journey today! Complete your daily goal to stay ahead.';

  @override
  String get qotdStatusCompleted => 'COMPLETED';

  @override
  String get qotdStatusInProgress => 'IN PROGRESS';

  @override
  String get qotdStatusNotStarted => 'NOT STARTED';

  @override
  String get qotdDifficulty => 'DIFFICULTY';

  @override
  String get qotdTargetedSubjects => 'TARGETED SUBJECTS';

  @override
  String get qotdCorrect => 'Correct';

  @override
  String get qotdIncorrect => 'Incorrect';

  @override
  String get qotdUnanswered => 'Unanswered';

  @override
  String get qotdStartQuiz => 'Start Quiz';

  @override
  String get qotdResumeQuiz => 'Resume Quiz';

  @override
  String get qotdViewSolutions => 'View Solutions';

  @override
  String get qotdMixed => 'Mixed';

  @override
  String get qotdGeneral => 'General';

  @override
  String qotdQuestionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get qotdPrevious => 'Previous';

  @override
  String get qotdNext => 'Next';

  @override
  String get qotdCheck => 'Check';

  @override
  String get qotdFinish => 'Finish';

  @override
  String get qotdProgressLabel => 'COMPLETED';

  @override
  String get qotdExplanationTitle => 'Explanation';

  @override
  String get qotdNoExplanation => 'No explanation available';

  @override
  String get qotdEmptyStateTitle => 'No Daily Questions Available';

  @override
  String get qotdEmptyStateBody =>
      'There are no questions configured for your account today. Please check back later to continue learning!';

  @override
  String get qotdBackToDashboard => 'Back to Dashboard';

  @override
  String get qotdNextQuestion => 'Next question';

  @override
  String get qotdCheckAnswer => 'Check answer';

  @override
  String get qotdOptionLabel => 'Option';

  @override
  String get qotdSingleCorrect => 'Single Correct';

  @override
  String get qotdMultipleCorrect => 'Multiple Correct';

  @override
  String get qotdErrorSubmitAnswer =>
      'Failed to submit answer. Please try again.';

  @override
  String get free => 'FREE';

  @override
  String get pdfPasswordProtectedTitle => 'Password Protected';

  @override
  String get pdfPasswordProtectedMessage =>
      'This document is password protected. Please enter the password to view.';

  @override
  String get pdfPasswordRequiredMessage =>
      'A password is required to view this document.';

  @override
  String get pdfPasswordIncorrect => 'Incorrect password. Please try again.';

  @override
  String get pdfPasswordActionOpen => 'Open';

  @override
  String dashboardLiveClassTodayTime(String timeRange) {
    return 'Today, $timeRange';
  }

  @override
  String dashboardLiveClassStartsAt(String time) {
    return 'Starts at $time';
  }

  @override
  String get dashboardLiveClassStatusLiveNow => 'LIVE NOW';

  @override
  String get dashboardLiveClassStatusUpcoming => 'UPCOMING';

  @override
  String get dashboardLiveClassStatusCompleted => 'COMPLETED';

  @override
  String get dashboardLiveClassStatusCancelled => 'CANCELLED';

  @override
  String get dashboardLiveClassJoinNow => 'Join Now';

  @override
  String get dashboardLiveClassWatchRecording => 'Watch Recording';

  @override
  String get dashboardLiveClassCancelled => 'This class has been cancelled';

  @override
  String get enforceStudentDataTitle => 'Complete Profile';

  @override
  String get enforceStudentDataLogout => 'Logout';

  @override
  String get enforceStudentDataContinue => 'Continue to App';

  @override
  String get enforceStudentDataIncomplete =>
      'Please complete and save your details first.';

  @override
  String get enforceStudentDataVerifyError =>
      'Unable to verify profile details. Please try again.';

  @override
  String get aiStoppedResponse => 'Stopped';

  @override
  String get aiAccessRestrictedTitle => 'AI chat not available';

  @override
  String get aiAccessRestrictedMessage =>
      'AI chat is not enabled for your account.\nPlease contact your administrator.';

  @override
  String get aiDeleteConversationTitle => 'Delete conversation?';

  @override
  String get aiDeleteConversationMessage =>
      'Are you sure you want to delete this conversation? This action cannot be undone.';

  @override
  String aiDeleteConversationNamedMessage(String title) {
    return 'Are you sure you want to delete \"$title\"? This action cannot be undone.';
  }

  @override
  String get aiDeleteConversationAction => 'Delete';

  @override
  String get aiConversationDeleted => 'Conversation deleted';

  @override
  String get aiCannotDeleteWhileGenerating =>
      'Cannot delete conversation while a response is generating.';

  @override
  String get aiDeleteConversationFailed =>
      'Failed to delete conversation. Please try again.';

  @override
  String aiDeleteConversationNamed(String title) {
    return 'Delete: $title';
  }

  @override
  String get aiRenameConversationAction => 'Rename';

  @override
  String get aiCannotRenameWhileGenerating =>
      'Cannot rename conversation while a response is generating.';

  @override
  String get aiRenameConversationFailed =>
      'Couldn’t reach AI Chat. Check your connection and try again.';

  @override
  String get cropImage => 'Crop Image';

  @override
  String heroBannerPageIndicator(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String heroBannerFallbackTitle(int index) {
    return 'Banner $index';
  }

  @override
  String get enterYourAnswerHint => 'Please enter your answer';

  @override
  String get appleIapUnavailableOnDevice =>
      'In-App Purchases are unavailable on this device.';

  @override
  String get appleIapLoadProductsFailed =>
      'Unable to load App Store products. Please try again.';

  @override
  String get appleIapNotConfigured =>
      'Apple In-App Purchase is not configured for this product.';

  @override
  String get appleIapProductUnavailable =>
      'This product is currently unavailable on the App Store.';

  @override
  String get appleIapStartFailed => 'Unable to start Apple In-App Purchase.';

  @override
  String get appleIapPurchaseFailed => 'Apple In-App Purchase failed.';

  @override
  String get appleIapCompleteFailed =>
      'Unable to complete Apple In-App Purchase. Please try again.';

  @override
  String get appleIapPendingApproval => 'Purchase is pending approval.';

  @override
  String get appleIapCancelled => 'Purchase was cancelled.';

  @override
  String get appleIapSuccess => 'Purchase completed successfully.';

  @override
  String get appleIapVerifyFailed =>
      'Could not verify your purchase. Please try again.';

  @override
  String get settingsPurchasesSection => 'Purchases';

  @override
  String get appleIapRestorePurchases => 'Restore Purchases';

  @override
  String get appleIapRestoreChecking => 'Checking App Store purchases...';

  @override
  String get appleIapRestoreSubtitle =>
      'Recover previous Apple In-App Purchases';

  @override
  String get appleIapRestoreSuccess => 'Purchases restored successfully.';

  @override
  String get appleIapRestoreAlreadyAvailable =>
      'Your purchases are already available.';

  @override
  String get appleIapRestoreExpired =>
      'Previous subscription has expired and cannot be restored.';

  @override
  String get appleIapRestoreWrongAccount =>
      'This Apple purchase belongs to another Testpress account.';

  @override
  String get appleIapRestoreEmpty => 'No recoverable purchases found.';

  @override
  String get appleIapRestoreFailed =>
      'Could not restore purchases. Please try again.';

  @override
  String get appleIapRestoreVerifyFailed =>
      'Could not verify restored purchases. Please try again.';

  @override
  String get appleIapAlreadyPurchasedAnotherAccount =>
      'Already purchased on another account.';

  @override
  String get courseFolderSearchHint => 'Search learning materials...';

  @override
  String courseFolderSearchEmpty(String query) {
    return 'No results found for \"$query\"';
  }

  @override
  String get examChooseLanguage => 'Choose exam language';

  @override
  String get examLanguageLookupFailed =>
      'Could not check exam languages. Try again.';

  @override
  String examLanguageWithCode(String code) {
    return 'Language ($code)';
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
      'Hello! I\'m your AI study assistant. Ask me anything about this document!';

  @override
  String get pdfMcqPracticeQuizSubtitle =>
      'Generate multiple-choice questions tailored to this document.';

  @override
  String get pdfMcqNoQuestionsDesc =>
      'There are no practice MCQs available for this document yet.';

  @override
  String get lessonTabAiSupport => 'Ask AI';

  @override
  String get lessonTabMcq => 'MCQ';

  @override
  String get reviewTimeAnalyticsTitle => 'Time Analytics';

  @override
  String get reviewTimeAnalyticsDescription =>
      'Compare time spent on each question';

  @override
  String get reviewTimeAnalyticsUnavailable =>
      'Time analytics are unavailable for this attempt.';

  @override
  String get reviewYourTime => 'Your time';

  @override
  String get reviewAverageTime => 'Average';

  @override
  String get reviewBestTime => 'Best';

  @override
  String reviewSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get reviewPartiallyCorrect => 'Partially correct';

  @override
  String get reviewPendingEvaluation => 'Pending evaluation';

  @override
  String get reviewPercentageGotCorrect => 'Got correct';

  @override
  String reviewMinutesSeconds(String minutes, String seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String get stepUpAuthTitle => 'Verify it\'s really you';

  @override
  String get stepUpAuthSubtitle =>
      'Please re-enter your password to continue with this action.';

  @override
  String get stepUpAuthPasswordHint => 'Enter your password';

  @override
  String get stepUpAuthConfirm => 'Confirm';

  @override
  String get stepUpAuthConfirming => 'Confirming...';

  @override
  String get stepUpAuthIncorrectPassword => 'Incorrect password';

  @override
  String stepUpAuthTryAgainIn(int seconds) {
    return 'Try again in ${seconds}s';
  }

  @override
  String stepUpAuthRateLimited(int seconds) {
    return 'Too many attempts. Try again in $seconds seconds.';
  }

  @override
  String get aiChatConversationLimitMessage =>
      'Conversation message limit reached. Please start a new conversation.';

  @override
  String get storeCustomFormTitle => 'Before you pay';

  @override
  String get storeCustomFormSubtitle =>
      'Complete the required details to continue.';

  @override
  String get storeCustomFormContinue => 'Continue to payment';

  @override
  String get storeCustomFormRequiredError => 'This field is required.';

  @override
  String get storeCustomFormInvalidEmail => 'Enter a valid email address.';

  @override
  String get storeCustomFormInvalidWebsite =>
      'Enter a valid URL starting with http:// or https://.';

  @override
  String get storeCustomFormInvalidNumber => 'Enter a valid whole number.';

  @override
  String get storeCustomFormInvalidDecimal => 'Enter a valid decimal number.';

  @override
  String get storeCustomFormInvalidPattern => 'Enter a valid value.';

  @override
  String storeCustomFormFileTypeError(String extensions) {
    return 'Unsupported file type. Allowed: $extensions.';
  }

  @override
  String get storeCustomFormGenericError =>
      'Please check your answers and try again.';

  @override
  String get storeCustomFormConsentRequired =>
      'Please accept the required terms to continue.';
}
