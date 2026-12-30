import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ml'),
    Locale('ta'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Cortex SDK'**
  String get appTitle;

  /// Text for the login button
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @loginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcomeBack;

  /// No description provided for @loginPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in using your username and password'**
  String get loginPasswordSubtitle;

  /// No description provided for @loginOtpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in using OTP verification'**
  String get loginOtpSubtitle;

  /// No description provided for @loginModePassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginModePassword;

  /// No description provided for @loginModeOtp.
  ///
  /// In en, this message translates to:
  /// **'OTP'**
  String get loginModeOtp;

  /// No description provided for @loginUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username or email'**
  String get loginUsernameLabel;

  /// No description provided for @loginUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter username or email'**
  String get loginUsernameHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get loginPasswordHint;

  /// No description provided for @loginSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get loginSigningIn;

  /// No description provided for @loginCountryCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get loginCountryCodeLabel;

  /// No description provided for @loginCountryCodeHint.
  ///
  /// In en, this message translates to:
  /// **'+91'**
  String get loginCountryCodeHint;

  /// No description provided for @loginPhoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get loginPhoneNumberLabel;

  /// No description provided for @loginPhoneNumberHint.
  ///
  /// In en, this message translates to:
  /// **'9876543210'**
  String get loginPhoneNumberHint;

  /// No description provided for @loginEmailOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get loginEmailOptionalLabel;

  /// No description provided for @loginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'student@example.com'**
  String get loginEmailHint;

  /// No description provided for @loginGenerateOtp.
  ///
  /// In en, this message translates to:
  /// **'Generate OTP'**
  String get loginGenerateOtp;

  /// No description provided for @loginSendingOtp.
  ///
  /// In en, this message translates to:
  /// **'Sending OTP...'**
  String get loginSendingOtp;

  /// No description provided for @loginOtpCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'OTP'**
  String get loginOtpCodeLabel;

  /// No description provided for @loginOtpCodeHint.
  ///
  /// In en, this message translates to:
  /// **'1234'**
  String get loginOtpCodeHint;

  /// No description provided for @loginVerifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get loginVerifyOtp;

  /// No description provided for @loginVerifyingOtp.
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get loginVerifyingOtp;

  /// No description provided for @loginOtpSentInfo.
  ///
  /// In en, this message translates to:
  /// **'OTP sent. Enter the code to continue.'**
  String get loginOtpSentInfo;

  /// No description provided for @loginErrorUsernamePasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Username and password are required.'**
  String get loginErrorUsernamePasswordRequired;

  /// No description provided for @loginErrorOtpIdentityRequired.
  ///
  /// In en, this message translates to:
  /// **'Country code and phone number are required for OTP.'**
  String get loginErrorOtpIdentityRequired;

  /// No description provided for @loginErrorPhoneOtpRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number and OTP are required.'**
  String get loginErrorPhoneOtpRequired;

  /// No description provided for @loginErrorGenericRequest.
  ///
  /// In en, this message translates to:
  /// **'Unable to complete request. Please try again.'**
  String get loginErrorGenericRequest;

  /// No description provided for @loginErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect username or password.'**
  String get loginErrorInvalidCredentials;

  /// No description provided for @loginErrorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check and correct the entered fields.'**
  String get loginErrorValidation;

  /// No description provided for @loginErrorThrottled.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait before retrying.'**
  String get loginErrorThrottled;

  /// No description provided for @loginErrorLockout.
  ///
  /// In en, this message translates to:
  /// **'This account is locked. Contact your administrator.'**
  String get loginErrorLockout;

  /// No description provided for @loginErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Check your internet connection.'**
  String get loginErrorNetwork;

  /// No description provided for @loginErrorServer.
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again shortly.'**
  String get loginErrorServer;

  /// No description provided for @loginErrorGoogleTokenFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to retrieve ID Token from Google.'**
  String get loginErrorGoogleTokenFailed;

  /// No description provided for @loginSignIn.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get loginSignIn;

  /// No description provided for @loginSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get loginSignUp;

  /// No description provided for @loginSignUpPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get loginSignUpPrompt;

  /// No description provided for @loginAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get loginAlreadyHaveAccount;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get loginForgotPassword;

  /// No description provided for @loginOr.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get loginOr;

  /// No description provided for @loginContinueWithMobile.
  ///
  /// In en, this message translates to:
  /// **'Continue with Mobile'**
  String get loginContinueWithMobile;

  /// No description provided for @loginContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get loginContinueWithGoogle;

  /// No description provided for @loginMobileLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Mobile Login'**
  String get loginMobileLoginTitle;

  /// No description provided for @loginMobileLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number to proceed'**
  String get loginMobileLoginSubtitle;

  /// No description provided for @loginCountryCodeShortLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get loginCountryCodeShortLabel;

  /// No description provided for @loginContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get loginContinue;

  /// No description provided for @loginSendViaSms.
  ///
  /// In en, this message translates to:
  /// **'Send via SMS'**
  String get loginSendViaSms;

  /// No description provided for @loginSendViaWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send via WhatsApp'**
  String get loginSendViaWhatsApp;

  /// No description provided for @loginVerifyOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get loginVerifyOtpTitle;

  /// No description provided for @loginVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get loginVerify;

  /// No description provided for @loginResendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String loginResendCodeIn(String time);

  /// No description provided for @loginDidntReceiveCode.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive the code? '**
  String get loginDidntReceiveCode;

  /// No description provided for @loginResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get loginResend;

  /// No description provided for @loginResendViaSms.
  ///
  /// In en, this message translates to:
  /// **'Resend via SMS'**
  String get loginResendViaSms;

  /// No description provided for @loginResendViaWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Resend via WhatsApp'**
  String get loginResendViaWhatsApp;

  /// No description provided for @loginOtpError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 4-digit OTP'**
  String get loginOtpError;

  /// No description provided for @loginResendSuccess.
  ///
  /// In en, this message translates to:
  /// **'Code Resent Successfully!'**
  String get loginResendSuccess;

  /// No description provided for @loginResendSmsSuccess.
  ///
  /// In en, this message translates to:
  /// **'Code sent again by SMS.'**
  String get loginResendSmsSuccess;

  /// No description provided for @loginResendWhatsAppSuccess.
  ///
  /// In en, this message translates to:
  /// **'Code sent again by WhatsApp.'**
  String get loginResendWhatsAppSuccess;

  /// No description provided for @loginResendFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to resend code. Please try again.'**
  String get loginResendFailed;

  /// No description provided for @loginForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get loginForgotPasswordTitle;

  /// No description provided for @loginForgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the email linked to your account. We\'ll send a verification code to reset your password.'**
  String get loginForgotPasswordSubtitle;

  /// No description provided for @loginForgotPasswordSent.
  ///
  /// In en, this message translates to:
  /// **'We have sent a password reset link to your email.'**
  String get loginForgotPasswordSent;

  /// No description provided for @loginSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get loginSendResetLink;

  /// No description provided for @loginBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get loginBackToLogin;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginEmailHintFull.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get loginEmailHintFull;

  /// No description provided for @loginEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get loginEmailRequired;

  /// No description provided for @signupSelectOption.
  ///
  /// In en, this message translates to:
  /// **'Select an option'**
  String get signupSelectOption;

  /// No description provided for @signupNoOptions.
  ///
  /// In en, this message translates to:
  /// **'No options found.'**
  String get signupNoOptions;

  /// No description provided for @signupSearchOptions.
  ///
  /// In en, this message translates to:
  /// **'Search options'**
  String get signupSearchOptions;

  /// No description provided for @signupChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get signupChooseFile;

  /// No description provided for @signupFileSize.
  ///
  /// In en, this message translates to:
  /// **'Choose a file between 1 byte and 10 MB.'**
  String get signupFileSize;

  /// No description provided for @signupAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Your account was created. Complete any verification required by your institute, then sign in.'**
  String get signupAccountCreated;

  /// No description provided for @signupSmsInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code sent to your phone.'**
  String get signupSmsInstructions;

  /// No description provided for @signupSmsCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get signupSmsCode;

  /// No description provided for @signupPhoneVerified.
  ///
  /// In en, this message translates to:
  /// **'Your phone number is verified. If your institute requires approval, wait for it before signing in.'**
  String get signupPhoneVerified;

  /// No description provided for @loginSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get loginSignUpTitle;

  /// No description provided for @loginEmailHintId.
  ///
  /// In en, this message translates to:
  /// **'Enter your mail id'**
  String get loginEmailHintId;

  /// No description provided for @loginSignupUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get loginSignupUsernameLabel;

  /// No description provided for @loginSignupUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get loginSignupUsernameHint;

  /// No description provided for @loginRequiredError.
  ///
  /// In en, this message translates to:
  /// **'*Required'**
  String get loginRequiredError;

  /// No description provided for @loginPhoneNumberShortHint.
  ///
  /// In en, this message translates to:
  /// **'92726-05921'**
  String get loginPhoneNumberShortHint;

  /// No description provided for @loginSetPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Set Password'**
  String get loginSetPasswordLabel;

  /// No description provided for @loginRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get loginRegister;

  /// No description provided for @loginGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get loginGoBack;

  /// No description provided for @loginShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get loginHidePassword;

  /// No description provided for @loginEnterFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Enter {field}'**
  String loginEnterFieldHint(String field);

  /// No description provided for @loginOtpVerifySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 4 digit code sent to your {phone}'**
  String loginOtpVerifySubtitle(String phone);

  /// No description provided for @loginOtpVerifyWhatsAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 4 digit code sent to your {phone} on WhatsApp'**
  String loginOtpVerifyWhatsAppSubtitle(String phone);

  /// A welcome message for the user
  ///
  /// In en, this message translates to:
  /// **'Welcome to Cortex'**
  String get welcomeMessage;

  /// No description provided for @courseLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Cortex'**
  String get courseLibraryTitle;

  /// No description provided for @courseLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Course Library'**
  String get courseLibrarySubtitle;

  /// No description provided for @course_1_title.
  ///
  /// In en, this message translates to:
  /// **'Flutter Fundamentals'**
  String get course_1_title;

  /// No description provided for @course_1_description.
  ///
  /// In en, this message translates to:
  /// **'Master the basics of Flutter development with hands-on projects and real-world examples.'**
  String get course_1_description;

  /// No description provided for @course_2_title.
  ///
  /// In en, this message translates to:
  /// **'Advanced State Management'**
  String get course_2_title;

  /// No description provided for @course_2_description.
  ///
  /// In en, this message translates to:
  /// **'Deep dive into state management patterns including Provider, Riverpod, and Bloc.'**
  String get course_2_description;

  /// No description provided for @course_3_title.
  ///
  /// In en, this message translates to:
  /// **'Custom Animations'**
  String get course_3_title;

  /// No description provided for @course_3_description.
  ///
  /// In en, this message translates to:
  /// **'Create stunning animations and transitions using Flutter\'s animation framework.'**
  String get course_3_description;

  /// No description provided for @course_4_title.
  ///
  /// In en, this message translates to:
  /// **'Firebase Integration'**
  String get course_4_title;

  /// No description provided for @course_4_description.
  ///
  /// In en, this message translates to:
  /// **'Build production-ready apps with Firebase authentication, Firestore, and cloud functions.'**
  String get course_4_description;

  /// No description provided for @course_5_title.
  ///
  /// In en, this message translates to:
  /// **'Testing Strategies'**
  String get course_5_title;

  /// No description provided for @course_5_description.
  ///
  /// In en, this message translates to:
  /// **'Write comprehensive unit, widget, and integration tests for bulletproof Flutter apps.'**
  String get course_5_description;

  /// No description provided for @course_6_title.
  ///
  /// In en, this message translates to:
  /// **'Performance Optimization'**
  String get course_6_title;

  /// No description provided for @course_6_description.
  ///
  /// In en, this message translates to:
  /// **'Optimize your Flutter apps for smooth 60fps performance on all devices.'**
  String get course_6_description;

  /// No description provided for @labelStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get labelStart;

  /// No description provided for @labelContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get labelContinue;

  /// No description provided for @labelRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get labelRetry;

  /// No description provided for @labelLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get labelLoading;

  /// No description provided for @labelGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get labelGeneral;

  /// No description provided for @filterBy.
  ///
  /// In en, this message translates to:
  /// **'Filter by {name}'**
  String filterBy(String name);

  /// No description provided for @labelProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get labelProgress;

  /// Label for the resume button on cards
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get labelResume;

  /// Label for pause button
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get labelPause;

  /// Status text when a download is paused
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get labelPaused;

  /// Button label to resume a download
  ///
  /// In en, this message translates to:
  /// **'Resume Download'**
  String get labelResumeDownload;

  /// Label for downloading status without ellipsis
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get labelDownloading;

  /// Button label to download attachment
  ///
  /// In en, this message translates to:
  /// **'Download Attachment'**
  String get labelDownloadAttachment;

  /// Button label to view downloaded attachment file
  ///
  /// In en, this message translates to:
  /// **'View Downloaded File'**
  String get labelViewDownloadedFile;

  /// No description provided for @labelCourseProgress.
  ///
  /// In en, this message translates to:
  /// **'Course progress'**
  String get labelCourseProgress;

  /// No description provided for @labelPageLoadProgress.
  ///
  /// In en, this message translates to:
  /// **'Page load progress'**
  String get labelPageLoadProgress;

  /// No description provided for @homeHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'BrightMinds Academy'**
  String get homeHeaderTitle;

  /// No description provided for @todayScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Schedule'**
  String get todayScheduleTitle;

  /// No description provided for @viewAllAction.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAllAction;

  /// No description provided for @nowAndNextSection.
  ///
  /// In en, this message translates to:
  /// **'NOW & NEXT'**
  String get nowAndNextSection;

  /// No description provided for @deadlinesSection.
  ///
  /// In en, this message translates to:
  /// **'DEADLINES'**
  String get deadlinesSection;

  /// No description provided for @upcomingTestsSection.
  ///
  /// In en, this message translates to:
  /// **'UPCOMING TESTS'**
  String get upcomingTestsSection;

  /// No description provided for @laterTodaySection.
  ///
  /// In en, this message translates to:
  /// **'LATER TODAY'**
  String get laterTodaySection;

  /// No description provided for @topLearnersTitle.
  ///
  /// In en, this message translates to:
  /// **'Top Learners'**
  String get topLearnersTitle;

  /// No description provided for @updatesAnnouncementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates & Announcements'**
  String get updatesAnnouncementsTitle;

  /// No description provided for @quickAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get quickAccessTitle;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @shortcutRecordings.
  ///
  /// In en, this message translates to:
  /// **'Recordings'**
  String get shortcutRecordings;

  /// No description provided for @shortcutPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get shortcutPractice;

  /// No description provided for @shortcutTests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get shortcutTests;

  /// No description provided for @shortcutNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get shortcutNotes;

  /// No description provided for @shortcutAskDoubt.
  ///
  /// In en, this message translates to:
  /// **'Ask Doubt'**
  String get shortcutAskDoubt;

  /// No description provided for @shortcutSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get shortcutSchedule;

  /// No description provided for @learningPerformanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning Performance'**
  String get learningPerformanceTitle;

  /// No description provided for @profileLearningSnapshotTitle.
  ///
  /// In en, this message translates to:
  /// **'Your learning at a glance'**
  String get profileLearningSnapshotTitle;

  /// No description provided for @profileActiveCoursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your active courses'**
  String get profileActiveCoursesTitle;

  /// No description provided for @profileRecentLearningTitle.
  ///
  /// In en, this message translates to:
  /// **'Your recent learning'**
  String get profileRecentLearningTitle;

  /// No description provided for @profileAccountSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Account & preferences'**
  String get profileAccountSettingsTitle;

  /// No description provided for @profileEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEditProfile;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotifications;

  /// No description provided for @notificationsLiveClassReminders.
  ///
  /// In en, this message translates to:
  /// **'Live class reminders'**
  String get notificationsLiveClassReminders;

  /// No description provided for @notificationsLiveClassRemindersDesc.
  ///
  /// In en, this message translates to:
  /// **'Get notified before your live classes start'**
  String get notificationsLiveClassRemindersDesc;

  /// No description provided for @notificationsTestAssessmentAlerts.
  ///
  /// In en, this message translates to:
  /// **'Test and assessment alerts'**
  String get notificationsTestAssessmentAlerts;

  /// No description provided for @notificationsTestAssessmentAlertsDesc.
  ///
  /// In en, this message translates to:
  /// **'Reminders for upcoming tests and deadlines'**
  String get notificationsTestAssessmentAlertsDesc;

  /// No description provided for @notificationsAnnouncementsUpdates.
  ///
  /// In en, this message translates to:
  /// **'Announcements and updates'**
  String get notificationsAnnouncementsUpdates;

  /// No description provided for @notificationsAnnouncementsUpdatesDesc.
  ///
  /// In en, this message translates to:
  /// **'Important news and platform updates'**
  String get notificationsAnnouncementsUpdatesDesc;

  /// No description provided for @notificationsAchievementsBadges.
  ///
  /// In en, this message translates to:
  /// **'Achievements and badges'**
  String get notificationsAchievementsBadges;

  /// No description provided for @notificationsAchievementsBadgesDesc.
  ///
  /// In en, this message translates to:
  /// **'Celebrate when you earn achievements'**
  String get notificationsAchievementsBadgesDesc;

  /// No description provided for @notificationsStateOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get notificationsStateOn;

  /// No description provided for @notificationsStateOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get notificationsStateOff;

  /// No description provided for @profileCertificates.
  ///
  /// In en, this message translates to:
  /// **'Your certificates'**
  String get profileCertificates;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get profileLogout;

  /// No description provided for @logoutConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutConfirmationTitle;

  /// No description provided for @logoutConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to log in again to access your account'**
  String get logoutConfirmationMessage;

  /// No description provided for @logoutButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutButtonLabel;

  /// No description provided for @certificatesEmptyPaidNewDesc.
  ///
  /// In en, this message translates to:
  /// **'No certificates available yet'**
  String get certificatesEmptyPaidNewDesc;

  /// No description provided for @certificatesLockedBadge.
  ///
  /// In en, this message translates to:
  /// **'COMPLETE COURSE TO UNLOCK'**
  String get certificatesLockedBadge;

  /// No description provided for @certificatesUnlockedBadge.
  ///
  /// In en, this message translates to:
  /// **'CERTIFICATE OF COMPLETION'**
  String get certificatesUnlockedBadge;

  /// No description provided for @certificatesCourseProgress.
  ///
  /// In en, this message translates to:
  /// **'Course progress'**
  String get certificatesCourseProgress;

  /// No description provided for @certificatesKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going to unlock your certificate'**
  String get certificatesKeepGoing;

  /// No description provided for @certificatesContinueCourse.
  ///
  /// In en, this message translates to:
  /// **'Continue Course'**
  String get certificatesContinueCourse;

  /// No description provided for @certificatesCompletedOn.
  ///
  /// In en, this message translates to:
  /// **'Completed on {date}'**
  String certificatesCompletedOn(String date);

  /// No description provided for @certificatesCertificateId.
  ///
  /// In en, this message translates to:
  /// **'Certificate ID'**
  String get certificatesCertificateId;

  /// No description provided for @certificatesViewCertificate.
  ///
  /// In en, this message translates to:
  /// **'View Certificate'**
  String get certificatesViewCertificate;

  /// No description provided for @certificatesDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get certificatesDownload;

  /// No description provided for @certificatesPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate Preview'**
  String get certificatesPreviewTitle;

  /// No description provided for @certificatesShareAchievementTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your achievement'**
  String get certificatesShareAchievementTitle;

  /// No description provided for @certificatesShareAchievementDescription.
  ///
  /// In en, this message translates to:
  /// **'Download or share this certificate to showcase your accomplishment'**
  String get certificatesShareAchievementDescription;

  /// No description provided for @certificatesShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get certificatesShare;

  /// No description provided for @certificatesHelpText.
  ///
  /// In en, this message translates to:
  /// **'This certificate is digitally signed and can be verified using the certificate ID'**
  String get certificatesHelpText;

  /// No description provided for @certificatesCertificateOfCompletion.
  ///
  /// In en, this message translates to:
  /// **'Certificate of Completion'**
  String get certificatesCertificateOfCompletion;

  /// No description provided for @certificatesCertifyLine.
  ///
  /// In en, this message translates to:
  /// **'This is to certify that'**
  String get certificatesCertifyLine;

  /// No description provided for @certificatesCompletedCourseLine.
  ///
  /// In en, this message translates to:
  /// **'has successfully completed the course'**
  String get certificatesCompletedCourseLine;

  /// No description provided for @certificatesAwardedOn.
  ///
  /// In en, this message translates to:
  /// **'Awarded on {date}'**
  String certificatesAwardedOn(String date);

  /// No description provided for @certificatesVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get certificatesVerified;

  /// No description provided for @activityStatusStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get activityStatusStarted;

  /// No description provided for @activityScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score: {score}%'**
  String activityScoreLabel(int score);

  /// No description provided for @activityProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'{progress}% watched so far'**
  String activityProgressLabel(int progress);

  /// No description provided for @profileTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTabTitle;

  /// Label showing when the user joined
  ///
  /// In en, this message translates to:
  /// **'Learning with us since {date}'**
  String profileMembershipLabel(String date);

  /// No description provided for @latestActivityLabel.
  ///
  /// In en, this message translates to:
  /// **'Latest Activity'**
  String get latestActivityLabel;

  /// No description provided for @streakMomentumLabel.
  ///
  /// In en, this message translates to:
  /// **'{days}-day momentum'**
  String streakMomentumLabel(int days);

  /// No description provided for @weeklyHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'{hours}h this week'**
  String weeklyHoursLabel(String hours);

  /// No description provided for @lessonsFinishedLabel.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessonsFinishedLabel;

  /// No description provided for @testsAttemptedLabel.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get testsAttemptedLabel;

  /// No description provided for @assessmentsDoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Assessments'**
  String get assessmentsDoneLabel;

  /// No description provided for @strongestSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'YOU\'RE STRONGEST IN'**
  String get strongestSubjectLabel;

  /// No description provided for @weakSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'NEED FOCUS HERE'**
  String get weakSubjectLabel;

  /// No description provided for @noActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'No study activity yet'**
  String get noActivityTitle;

  /// No description provided for @noActivitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start with a session to build momentum'**
  String get noActivitySubtitle;

  /// No description provided for @allCaughtUpTitle.
  ///
  /// In en, this message translates to:
  /// **'All Caught Up!'**
  String get allCaughtUpTitle;

  /// No description provided for @noScheduledActivitiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No scheduled activities right now'**
  String get noScheduledActivitiesSubtitle;

  /// No description provided for @liveLabel.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get liveLabel;

  /// No description provided for @importantLabel.
  ///
  /// In en, this message translates to:
  /// **'IMPORTANT'**
  String get importantLabel;

  /// No description provided for @testTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'{type} Test'**
  String testTypeLabel(String type);

  /// No description provided for @achievementsLabel.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsLabel;

  /// No description provided for @moreBadgesLabel.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String moreBadgesLabel(int count);

  /// No description provided for @drawerMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get drawerMenuTitle;

  /// No description provided for @drawerBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get drawerBookmark;

  /// No description provided for @drawerPosts.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get drawerPosts;

  /// No description provided for @drawerAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get drawerAnalytics;

  /// No description provided for @drawerForum.
  ///
  /// In en, this message translates to:
  /// **'Discussions Forum'**
  String get drawerForum;

  /// No description provided for @drawerDoubts.
  ///
  /// In en, this message translates to:
  /// **'Doubts'**
  String get drawerDoubts;

  /// No description provided for @drawerCustomExam.
  ///
  /// In en, this message translates to:
  /// **'Custom Exam'**
  String get drawerCustomExam;

  /// No description provided for @drawerOfflineExams.
  ///
  /// In en, this message translates to:
  /// **'Offline Exams'**
  String get drawerOfflineExams;

  /// No description provided for @drawerMyResults.
  ///
  /// In en, this message translates to:
  /// **'My Results'**
  String get drawerMyResults;

  /// No description provided for @drawerBrilliantPalaAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get drawerBrilliantPalaAnnouncements;

  /// No description provided for @announcementsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Announcement'**
  String get announcementsEmpty;

  /// No description provided for @announcementsColumnSerial.
  ///
  /// In en, this message translates to:
  /// **'S.No.'**
  String get announcementsColumnSerial;

  /// No description provided for @announcementsColumnAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get announcementsColumnAction;

  /// No description provided for @announcementsPageSelectedSemantics.
  ///
  /// In en, this message translates to:
  /// **'Page {page}, selected'**
  String announcementsPageSelectedSemantics(int page);

  /// No description provided for @announcementsPageSemantics.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String announcementsPageSemantics(int page);

  /// No description provided for @announcementsSkeletonSubject.
  ///
  /// In en, this message translates to:
  /// **'Loading announcement subject'**
  String get announcementsSkeletonSubject;

  /// No description provided for @drawerLiveClasses.
  ///
  /// In en, this message translates to:
  /// **'Live Classes'**
  String get drawerLiveClasses;

  /// No description provided for @liveClassesTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Classes'**
  String get liveClassesTitle;

  /// No description provided for @liveClassesCalendarView.
  ///
  /// In en, this message translates to:
  /// **'Calendar view'**
  String get liveClassesCalendarView;

  /// No description provided for @liveClassesCalendarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch to calendar to see classes by date'**
  String get liveClassesCalendarSubtitle;

  /// No description provided for @liveClassesToggleCalendarSemantics.
  ///
  /// In en, this message translates to:
  /// **'Toggle Calendar View'**
  String get liveClassesToggleCalendarSemantics;

  /// No description provided for @liveClassesNoClassesFound.
  ///
  /// In en, this message translates to:
  /// **'No classes found'**
  String get liveClassesNoClassesFound;

  /// No description provided for @liveClassesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get liveClassesFilterAll;

  /// No description provided for @liveClassesFilterLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveClassesFilterLive;

  /// No description provided for @liveClassesFilterUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get liveClassesFilterUpcoming;

  /// No description provided for @liveClassesFilterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get liveClassesFilterCompleted;

  /// No description provided for @liveClassesFilterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get liveClassesFilterCancelled;

  /// No description provided for @liveClassesNoClassesScheduledForDay.
  ///
  /// In en, this message translates to:
  /// **'No classes scheduled for this day'**
  String get liveClassesNoClassesScheduledForDay;

  /// No description provided for @liveClassesDurationMins.
  ///
  /// In en, this message translates to:
  /// **'{minutes} mins'**
  String liveClassesDurationMins(Object minutes);

  /// No description provided for @liveClassesListSemanticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Live classes list'**
  String get liveClassesListSemanticsLabel;

  /// No description provided for @liveClassesAgendaSemanticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Live classes agenda'**
  String get liveClassesAgendaSemanticsLabel;

  /// No description provided for @noDownloadedExamAvailable.
  ///
  /// In en, this message translates to:
  /// **'No downloaded exam available'**
  String get noDownloadedExamAvailable;

  /// No description provided for @drawerReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get drawerReports;

  /// No description provided for @drawerMyReport.
  ///
  /// In en, this message translates to:
  /// **'My report'**
  String get drawerMyReport;

  /// No description provided for @drawerMessages.
  ///
  /// In en, this message translates to:
  /// **'Chat with Us'**
  String get drawerMessages;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @messagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat with Us'**
  String get messagesTitle;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link'**
  String get couldNotOpenLink;

  /// No description provided for @drawerProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get drawerProfile;

  /// No description provided for @drawerSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get drawerSettings;

  /// No description provided for @drawerLoginActivity.
  ///
  /// In en, this message translates to:
  /// **'Login Activity'**
  String get drawerLoginActivity;

  /// No description provided for @drawerLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get drawerLogout;

  /// No description provided for @drawerPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get drawerPrivacy;

  /// No description provided for @drawerThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get drawerThemeLight;

  /// No description provided for @drawerThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get drawerThemeDark;

  /// No description provided for @drawerVersion.
  ///
  /// In en, this message translates to:
  /// **'Version - {version}'**
  String drawerVersion(String version);

  /// No description provided for @studyTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get studyTabTitle;

  /// No description provided for @studySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search courses'**
  String get studySearchHint;

  /// No description provided for @studyYourCoursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Courses'**
  String get studyYourCoursesTitle;

  /// No description provided for @studyLessonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get studyLessonsTitle;

  /// No description provided for @noCoursesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No courses available'**
  String get noCoursesAvailable;

  /// No description provided for @selectExamToViewQuestions.
  ///
  /// In en, this message translates to:
  /// **'Select an exam to view question papers'**
  String get selectExamToViewQuestions;

  /// No description provided for @filterVideo.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get filterVideo;

  /// No description provided for @filterAssessment.
  ///
  /// In en, this message translates to:
  /// **'Assessments'**
  String get filterAssessment;

  /// No description provided for @filterTest.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get filterTest;

  /// No description provided for @filterNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get filterNotes;

  /// No description provided for @filterAttachment.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get filterAttachment;

  /// No description provided for @resumeStudyHeader.
  ///
  /// In en, this message translates to:
  /// **'Resume Study'**
  String get resumeStudyHeader;

  /// No description provided for @labelCompleted.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get labelCompleted;

  /// No description provided for @errorGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGenericTitle;

  /// No description provided for @errorGenericMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data. Please check your connection and try again.'**
  String get errorGenericMessage;

  /// No description provided for @errorLessonLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load lesson. Please check your connection.'**
  String get errorLessonLoad;

  /// No description provided for @errorLoadingLesson.
  ///
  /// In en, this message translates to:
  /// **'Error loading lesson: {error}'**
  String errorLoadingLesson(String error);

  /// No description provided for @noQuestionsFound.
  ///
  /// In en, this message translates to:
  /// **'No questions found.'**
  String get noQuestionsFound;

  /// No description provided for @semanticExamStatistics.
  ///
  /// In en, this message translates to:
  /// **'Exam statistics'**
  String get semanticExamStatistics;

  /// No description provided for @semanticMarksPerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Marks per question'**
  String get semanticMarksPerQuestion;

  /// No description provided for @semanticExamTimeline.
  ///
  /// In en, this message translates to:
  /// **'Exam timeline'**
  String get semanticExamTimeline;

  /// No description provided for @lessonNotFound.
  ///
  /// In en, this message translates to:
  /// **'Lesson not found'**
  String get lessonNotFound;

  /// No description provided for @labelLessonsPlural.
  ///
  /// In en, this message translates to:
  /// **'lessons'**
  String get labelLessonsPlural;

  /// No description provided for @labelContentsPlural.
  ///
  /// In en, this message translates to:
  /// **'contents'**
  String get labelContentsPlural;

  /// No description provided for @curriculumBackButton.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get curriculumBackButton;

  /// No description provided for @commonCloseButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonCloseButton;

  /// No description provided for @curriculumChaptersCount.
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 Chapter} other{{count} Chapters}}'**
  String curriculumChaptersCount(int count);

  /// No description provided for @courseContentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 content} other{{count} contents}}'**
  String courseContentsCount(int count);

  /// No description provided for @openCourse.
  ///
  /// In en, this message translates to:
  /// **'Open course: {title}'**
  String openCourse(String title);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @curriculumLessonsLabel.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get curriculumLessonsLabel;

  /// No description provided for @curriculumAssessmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Assessments'**
  String get curriculumAssessmentsLabel;

  /// No description provided for @curriculumTestsCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} tests completed'**
  String curriculumTestsCompletedLabel(Object count);

  /// No description provided for @chapterIndexLabel.
  ///
  /// In en, this message translates to:
  /// **'Chapter {index}: {title}'**
  String chapterIndexLabel(int index, String title);

  /// No description provided for @chapterMetadata.
  ///
  /// In en, this message translates to:
  /// **'{lessons} {lessonsLabel} · {assessments} {assessmentsLabel}'**
  String chapterMetadata(
    int lessons,
    String lessonsLabel,
    int assessments,
    String assessmentsLabel,
  );

  /// No description provided for @statusLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get statusLocked;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @chapterStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get chapterStatusRunning;

  /// No description provided for @chapterStatusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get chapterStatusUpcoming;

  /// No description provided for @chapterStatusHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get chapterStatusHistory;

  /// No description provided for @chapterTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video Lesson'**
  String get chapterTypeVideo;

  /// No description provided for @chapterTypePdf.
  ///
  /// In en, this message translates to:
  /// **'PDF Notes'**
  String get chapterTypePdf;

  /// No description provided for @chapterTypeAssessment.
  ///
  /// In en, this message translates to:
  /// **'Practice Assessment'**
  String get chapterTypeAssessment;

  /// No description provided for @chapterTypeTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get chapterTypeTest;

  /// No description provided for @chapterTypeLiveStream.
  ///
  /// In en, this message translates to:
  /// **'Live Stream'**
  String get chapterTypeLiveStream;

  /// No description provided for @chapterTypeEmbed.
  ///
  /// In en, this message translates to:
  /// **'Embed Content'**
  String get chapterTypeEmbed;

  /// No description provided for @chapterTypeNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get chapterTypeNotes;

  /// No description provided for @chapterTypeAttachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get chapterTypeAttachment;

  /// No description provided for @chapterTypeAssignment.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get chapterTypeAssignment;

  /// No description provided for @chapterTypeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get chapterTypeUnknown;

  /// No description provided for @chapterNoContent.
  ///
  /// In en, this message translates to:
  /// **'No content available'**
  String get chapterNoContent;

  /// No description provided for @chapterNotFound.
  ///
  /// In en, this message translates to:
  /// **'Chapter not found'**
  String get chapterNotFound;

  /// No description provided for @lessonXofY.
  ///
  /// In en, this message translates to:
  /// **'Lesson {index} of {total}'**
  String lessonXofY(int index, int total);

  /// No description provided for @lessonBookmarkAdd.
  ///
  /// In en, this message translates to:
  /// **'Add bookmark'**
  String get lessonBookmarkAdd;

  /// No description provided for @lessonBookmarkRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get lessonBookmarkRemove;

  /// No description provided for @lessonDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get lessonDownload;

  /// No description provided for @lessonMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get lessonMarkCompleted;

  /// No description provided for @lessonMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get lessonMoreActions;

  /// No description provided for @navigationPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get navigationPrevious;

  /// No description provided for @navigationNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get navigationNext;

  /// No description provided for @openDetailedLesson.
  ///
  /// In en, this message translates to:
  /// **'Open lesson: {title}'**
  String openDetailedLesson(String title);

  /// No description provided for @openChatSession.
  ///
  /// In en, this message translates to:
  /// **'Open chat: {title}'**
  String openChatSession(String title);

  /// No description provided for @videoLessonTabNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get videoLessonTabNotes;

  /// No description provided for @videoLessonTabTranscript.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get videoLessonTabTranscript;

  /// No description provided for @videoLessonSyncToVideo.
  ///
  /// In en, this message translates to:
  /// **'Sync to Video'**
  String get videoLessonSyncToVideo;

  /// No description provided for @videoLessonTabAskDoubt.
  ///
  /// In en, this message translates to:
  /// **'Ask Doubt'**
  String get videoLessonTabAskDoubt;

  /// No description provided for @videoLessonTabAiSupport.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get videoLessonTabAiSupport;

  /// No description provided for @videoLessonLectureNotes.
  ///
  /// In en, this message translates to:
  /// **'Lecture Notes'**
  String get videoLessonLectureNotes;

  /// No description provided for @videoLessonDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get videoLessonDownloadPdf;

  /// No description provided for @videoLessonKeyFormula.
  ///
  /// In en, this message translates to:
  /// **'Key Formula'**
  String get videoLessonKeyFormula;

  /// No description provided for @videoLessonTranscript.
  ///
  /// In en, this message translates to:
  /// **'Video Transcript'**
  String get videoLessonTranscript;

  /// No description provided for @videoLessonContinueNext.
  ///
  /// In en, this message translates to:
  /// **'Continue to Next Lesson'**
  String get videoLessonContinueNext;

  /// No description provided for @videoLessonAskYourDoubt.
  ///
  /// In en, this message translates to:
  /// **'Ask Your Doubt'**
  String get videoLessonAskYourDoubt;

  /// No description provided for @videoLessonDoubtDescription.
  ///
  /// In en, this message translates to:
  /// **'Have a question about this lecture? Our expert instructors will answer within 24 hours.'**
  String get videoLessonDoubtDescription;

  /// No description provided for @videoLessonRecentDoubts.
  ///
  /// In en, this message translates to:
  /// **'Recent Doubts'**
  String get videoLessonRecentDoubts;

  /// No description provided for @videoLessonPostYourDoubt.
  ///
  /// In en, this message translates to:
  /// **'Post Your Doubt'**
  String get videoLessonPostYourDoubt;

  /// No description provided for @videoLessonDoubtHint.
  ///
  /// In en, this message translates to:
  /// **'Type your question here... Be specific about what you\'re confused about.'**
  String get videoLessonDoubtHint;

  /// No description provided for @videoLessonCharacterCount.
  ///
  /// In en, this message translates to:
  /// **'{current}/{max} characters'**
  String videoLessonCharacterCount(int current, int max);

  /// No description provided for @videoLessonSubmitDoubt.
  ///
  /// In en, this message translates to:
  /// **'Submit Doubt'**
  String get videoLessonSubmitDoubt;

  /// No description provided for @videoLessonPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get videoLessonPending;

  /// No description provided for @videoLessonAiHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a question about this lesson...'**
  String get videoLessonAiHint;

  /// No description provided for @videoLessonTabMcq.
  ///
  /// In en, this message translates to:
  /// **'MCQ'**
  String get videoLessonTabMcq;

  /// No description provided for @videoMcqGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating practice questions with AI...'**
  String get videoMcqGenerating;

  /// No description provided for @videoMcqRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get videoMcqRetry;

  /// No description provided for @videoMcqNoQuestionsGenerated.
  ///
  /// In en, this message translates to:
  /// **'No questions generated'**
  String get videoMcqNoQuestionsGenerated;

  /// No description provided for @videoMcqNoQuestionsDesc.
  ///
  /// In en, this message translates to:
  /// **'There are no practice MCQs available for this video lesson yet.'**
  String get videoMcqNoQuestionsDesc;

  /// No description provided for @videoMcqFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load MCQ questions. Please try again.'**
  String get videoMcqFailedToLoad;

  /// No description provided for @videoAiGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello! I\'m your AI study assistant. Ask me anything about this lecture!'**
  String get videoAiGreeting;

  /// No description provided for @videoTranscodingProcessing.
  ///
  /// In en, this message translates to:
  /// **'This video is currently being processed. Please check back shortly.'**
  String get videoTranscodingProcessing;

  /// No description provided for @videoProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Video is Being Processed'**
  String get videoProcessingTitle;

  /// No description provided for @videoAiThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get videoAiThinking;

  /// No description provided for @videoAiError.
  ///
  /// In en, this message translates to:
  /// **'Sorry, I encountered an error while processing your request. Please try again.'**
  String get videoAiError;

  /// No description provided for @videoAiSessionError.
  ///
  /// In en, this message translates to:
  /// **'Unable to start AI session. Please try again.'**
  String get videoAiSessionError;

  /// No description provided for @videoMcqSessionError.
  ///
  /// In en, this message translates to:
  /// **'Unable to start AI session for quiz generation. Please try again.'**
  String get videoMcqSessionError;

  /// No description provided for @videoMcqPracticeQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Practice Quiz'**
  String get videoMcqPracticeQuizTitle;

  /// No description provided for @videoMcqPracticeQuizSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate multiple-choice questions tailored to this video lesson.'**
  String get videoMcqPracticeQuizSubtitle;

  /// No description provided for @videoMcqGenerateButton.
  ///
  /// In en, this message translates to:
  /// **'Generate MCQs'**
  String get videoMcqGenerateButton;

  /// No description provided for @videoMcqSeeHint.
  ///
  /// In en, this message translates to:
  /// **'See Hint'**
  String get videoMcqSeeHint;

  /// No description provided for @videoMcqHideHint.
  ///
  /// In en, this message translates to:
  /// **'Hide Hint'**
  String get videoMcqHideHint;

  /// No description provided for @videoMcqExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get videoMcqExplanation;

  /// No description provided for @videoMcqQuizCompleted.
  ///
  /// In en, this message translates to:
  /// **'Quiz Completed!'**
  String get videoMcqQuizCompleted;

  /// No description provided for @videoMcqRetakeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Retake Quiz'**
  String get videoMcqRetakeQuiz;

  /// No description provided for @videoMcqBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get videoMcqBack;

  /// No description provided for @videoMcqQuizOptions.
  ///
  /// In en, this message translates to:
  /// **'Quiz Options'**
  String get videoMcqQuizOptions;

  /// No description provided for @videoMcqDifficultyLevel.
  ///
  /// In en, this message translates to:
  /// **'Difficulty Level'**
  String get videoMcqDifficultyLevel;

  /// No description provided for @videoMcqApplyOptions.
  ///
  /// In en, this message translates to:
  /// **'Apply Options'**
  String get videoMcqApplyOptions;

  /// No description provided for @videoMcqQuestionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Questions'**
  String videoMcqQuestionsCount(int count);

  /// No description provided for @videoMcqDifficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get videoMcqDifficultyEasy;

  /// No description provided for @videoMcqDifficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get videoMcqDifficultyMedium;

  /// No description provided for @videoMcqDifficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get videoMcqDifficultyHard;

  /// No description provided for @videoMcqPreviousQuestion.
  ///
  /// In en, this message translates to:
  /// **'Previous Question'**
  String get videoMcqPreviousQuestion;

  /// No description provided for @videoMcqNextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next Question'**
  String get videoMcqNextQuestion;

  /// No description provided for @videoMcqPracticeTestHeading.
  ///
  /// In en, this message translates to:
  /// **'Practice Test'**
  String get videoMcqPracticeTestHeading;

  /// No description provided for @videoMcqAnsweredCount.
  ///
  /// In en, this message translates to:
  /// **'{count} answered'**
  String videoMcqAnsweredCount(int count);

  /// No description provided for @videoMcqCheckAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check Answer'**
  String get videoMcqCheckAnswer;

  /// No description provided for @videoMcqPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get videoMcqPrevious;

  /// No description provided for @videoMcqNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get videoMcqNext;

  /// No description provided for @videoMcqCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get videoMcqCorrect;

  /// No description provided for @videoMcqIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get videoMcqIncorrect;

  /// No description provided for @videoMcqQuestionsPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get videoMcqQuestionsPaletteTitle;

  /// No description provided for @videoAiSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send Message'**
  String get videoAiSendMessage;

  /// No description provided for @videoAiSenderAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get videoAiSenderAi;

  /// No description provided for @videoAiSenderYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get videoAiSenderYou;

  /// Semantic announcement for a chat message with sender, message text, and timestamp
  ///
  /// In en, this message translates to:
  /// **'{sender}: {message}, {time}'**
  String videoAiChatMessageSemantic(String sender, String message, String time);

  /// Semantic announcement for an in-progress AI response
  ///
  /// In en, this message translates to:
  /// **'{sender}, {status}'**
  String videoAiLoadingSemantic(String sender, String status);

  /// No description provided for @videoMcqScoreSummary.
  ///
  /// In en, this message translates to:
  /// **'{correct} out of {total} Correct ({percentage}%)'**
  String videoMcqScoreSummary(int correct, int total, int percentage);

  /// No description provided for @testExit.
  ///
  /// In en, this message translates to:
  /// **'Exit Test'**
  String get testExit;

  /// No description provided for @testTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String testTimeLeft(Object time);

  /// No description provided for @testQuestionXofY.
  ///
  /// In en, this message translates to:
  /// **'Question {index} of {total}'**
  String testQuestionXofY(int index, int total);

  /// No description provided for @testSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get testSaved;

  /// No description provided for @testMarked.
  ///
  /// In en, this message translates to:
  /// **'Marked'**
  String get testMarked;

  /// No description provided for @testMarkForReview.
  ///
  /// In en, this message translates to:
  /// **'Mark for Review'**
  String get testMarkForReview;

  /// No description provided for @testSkipQuestion.
  ///
  /// In en, this message translates to:
  /// **'Skip This Question'**
  String get testSkipQuestion;

  /// No description provided for @testExplicitlySkipped.
  ///
  /// In en, this message translates to:
  /// **'Explicitly skipped'**
  String get testExplicitlySkipped;

  /// No description provided for @testClearResponse.
  ///
  /// In en, this message translates to:
  /// **'Clear Response'**
  String get testClearResponse;

  /// No description provided for @testPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get testPrevious;

  /// No description provided for @testNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get testNext;

  /// No description provided for @testFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get testFinish;

  /// No description provided for @testViewAllQuestions.
  ///
  /// In en, this message translates to:
  /// **'View All Questions ({answered}/{total} answered)'**
  String testViewAllQuestions(Object answered, Object total);

  /// No description provided for @testViewAllQuestionsShort.
  ///
  /// In en, this message translates to:
  /// **'View All Questions'**
  String get testViewAllQuestionsShort;

  /// No description provided for @testCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Test Complete!'**
  String get testCompleteTitle;

  /// No description provided for @testCompleteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Great job! You\'ve completed the practice test.'**
  String get testCompleteSubtitle;

  /// No description provided for @testRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake Test'**
  String get testRetake;

  /// No description provided for @testBackToChapter.
  ///
  /// In en, this message translates to:
  /// **'Back to Chapter'**
  String get testBackToChapter;

  /// No description provided for @testScorePercentage.
  ///
  /// In en, this message translates to:
  /// **'{percentage}%'**
  String testScorePercentage(Object percentage);

  /// No description provided for @testScoreSummary.
  ///
  /// In en, this message translates to:
  /// **'{correct} out of {total} correct'**
  String testScoreSummary(Object correct, Object total);

  /// No description provided for @testPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Hey! Review Your Answers'**
  String get testPaletteTitle;

  /// No description provided for @testPaletteAnsweredCount.
  ///
  /// In en, this message translates to:
  /// **'{answered} of {total} answered'**
  String testPaletteAnsweredCount(Object answered, Object total);

  /// No description provided for @testStatusNotVisited.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get testStatusNotVisited;

  /// No description provided for @testStatusAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get testStatusAnswered;

  /// No description provided for @testStatusMarked.
  ///
  /// In en, this message translates to:
  /// **'Marked'**
  String get testStatusMarked;

  /// No description provided for @testStatusAnsweredMarked.
  ///
  /// In en, this message translates to:
  /// **'Answered & Reviewed'**
  String get testStatusAnsweredMarked;

  /// No description provided for @testAttemptXofY.
  ///
  /// In en, this message translates to:
  /// **'Attempt {index} of {total}'**
  String testAttemptXofY(int index, int total);

  /// No description provided for @testSelectAllApply.
  ///
  /// In en, this message translates to:
  /// **'Select all that apply'**
  String get testSelectAllApply;

  /// No description provided for @testSubmitConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit Test?'**
  String get testSubmitConfirmationTitle;

  /// No description provided for @testSubmitConfirmationBody.
  ///
  /// In en, this message translates to:
  /// **'You have answered {answered} out of {total} questions.'**
  String testSubmitConfirmationBody(int answered, int total);

  /// No description provided for @testSubmitConfirmationUnanswered.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All questions answered} =1{1 question remains unanswered} other{{count} questions remain unanswered}}'**
  String testSubmitConfirmationUnanswered(int count);

  /// No description provided for @labelCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get labelCancel;

  /// No description provided for @labelSubmitNow.
  ///
  /// In en, this message translates to:
  /// **'Submit Now'**
  String get labelSubmitNow;

  /// No description provided for @testSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Test Submitted!'**
  String get testSubmittedTitle;

  /// No description provided for @testSubmittedBody.
  ///
  /// In en, this message translates to:
  /// **'Your test has been successfully submitted. Review your answers or view detailed analytics.'**
  String get testSubmittedBody;

  /// No description provided for @testReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get testReview;

  /// No description provided for @testReviewAnswers.
  ///
  /// In en, this message translates to:
  /// **'Review Answers'**
  String get testReviewAnswers;

  /// No description provided for @testViewAnalytics.
  ///
  /// In en, this message translates to:
  /// **'View Analytics'**
  String get testViewAnalytics;

  /// No description provided for @assessmentCheckAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check Answer'**
  String get assessmentCheckAnswer;

  /// No description provided for @assessmentCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get assessmentCorrect;

  /// No description provided for @assessmentIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite right'**
  String get assessmentIncorrect;

  /// No description provided for @assessmentTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get assessmentTryAgain;

  /// No description provided for @assessmentNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get assessmentNext;

  /// No description provided for @assessmentExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get assessmentExplanation;

  /// No description provided for @assessmentPracticeComplete.
  ///
  /// In en, this message translates to:
  /// **'Practice Assessment Complete!'**
  String get assessmentPracticeComplete;

  /// No description provided for @assessmentExit.
  ///
  /// In en, this message translates to:
  /// **'Exit Assessment'**
  String get assessmentExit;

  /// No description provided for @assessmentPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Question Palette'**
  String get assessmentPaletteTitle;

  /// No description provided for @assessmentUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get assessmentUnanswered;

  /// No description provided for @assessmentBackToChapter.
  ///
  /// In en, this message translates to:
  /// **'Back to Chapter'**
  String get assessmentBackToChapter;

  /// No description provided for @examReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam Review'**
  String get examReviewTitle;

  /// No description provided for @examReviewFilterWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get examReviewFilterWrong;

  /// No description provided for @examReviewFilterCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get examReviewFilterCorrect;

  /// No description provided for @examReviewFilterUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get examReviewFilterUnanswered;

  /// No description provided for @examReviewCorrectAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct Answer:'**
  String get examReviewCorrectAnswerLabel;

  /// No description provided for @examReviewYourAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Answer:'**
  String get examReviewYourAnswerLabel;

  /// No description provided for @examReviewFilterAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get examReviewFilterAnswered;

  /// No description provided for @labelAskDoubt.
  ///
  /// In en, this message translates to:
  /// **'Ask Doubt'**
  String get labelAskDoubt;

  /// No description provided for @labelComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get labelComment;

  /// No description provided for @labelReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get labelReport;

  /// No description provided for @labelReported.
  ///
  /// In en, this message translates to:
  /// **'Reported'**
  String get labelReported;

  /// No description provided for @labelOverallSummary.
  ///
  /// In en, this message translates to:
  /// **'Overall Summary'**
  String get labelOverallSummary;

  /// No description provided for @labelFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter:'**
  String get labelFilter;

  /// No description provided for @labelAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get labelAccuracy;

  /// No description provided for @labelScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get labelScore;

  /// No description provided for @labelTimeTaken.
  ///
  /// In en, this message translates to:
  /// **'Time Taken'**
  String get labelTimeTaken;

  /// No description provided for @labelPercentile.
  ///
  /// In en, this message translates to:
  /// **'Percentile'**
  String get labelPercentile;

  /// No description provided for @labelRank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get labelRank;

  /// No description provided for @labelPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get labelPerformance;

  /// No description provided for @labelSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get labelSubject;

  /// No description provided for @labelAttempted.
  ///
  /// In en, this message translates to:
  /// **'Attempted'**
  String get labelAttempted;

  /// No description provided for @labelTotalQuestions.
  ///
  /// In en, this message translates to:
  /// **'Total Questions'**
  String get labelTotalQuestions;

  /// No description provided for @performanceExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get performanceExcellent;

  /// No description provided for @performanceGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get performanceGood;

  /// No description provided for @performanceAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get performanceAverage;

  /// No description provided for @performancePoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get performancePoor;

  /// No description provided for @recommendationHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get recommendationHigh;

  /// No description provided for @recommendationMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get recommendationMedium;

  /// No description provided for @recommendationLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get recommendationLow;

  /// No description provided for @reviewAskDoubtTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask a Doubt'**
  String get reviewAskDoubtTitle;

  /// No description provided for @reviewSubmitDoubt.
  ///
  /// In en, this message translates to:
  /// **'Submit Doubt'**
  String get reviewSubmitDoubt;

  /// No description provided for @reviewAddCommentTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Comment'**
  String get reviewAddCommentTitle;

  /// No description provided for @reviewPostComment.
  ///
  /// In en, this message translates to:
  /// **'Post Comment'**
  String get reviewPostComment;

  /// No description provided for @reviewReportIssueTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Issue'**
  String get reviewReportIssueTitle;

  /// No description provided for @reviewSubmitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit Report'**
  String get reviewSubmitReport;

  /// No description provided for @reviewReportReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Please Select Reason to continue'**
  String get reviewReportReasonRequired;

  /// No description provided for @reviewReportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report submitted successfully'**
  String get reviewReportSuccess;

  /// No description provided for @reviewReportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit report'**
  String get reviewReportFailed;

  /// No description provided for @reviewReportIssueWithQuestion.
  ///
  /// In en, this message translates to:
  /// **'Report an issue with Question {number}'**
  String reviewReportIssueWithQuestion(int number);

  /// No description provided for @reviewDescribeDoubtHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your doubt here...'**
  String get reviewDescribeDoubtHint;

  /// No description provided for @reviewWriteCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Write your comment...'**
  String get reviewWriteCommentHint;

  /// No description provided for @reviewReportOptionErrorInQuestion.
  ///
  /// In en, this message translates to:
  /// **'Error in Question'**
  String get reviewReportOptionErrorInQuestion;

  /// No description provided for @reviewReportOptionIncorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Incorrect Answer'**
  String get reviewReportOptionIncorrectAnswer;

  /// No description provided for @reviewReportOptionNoExplanation.
  ///
  /// In en, this message translates to:
  /// **'No Explanation'**
  String get reviewReportOptionNoExplanation;

  /// No description provided for @reviewReportOptionIncompleteExplanation.
  ///
  /// In en, this message translates to:
  /// **'Incomplete Explanation'**
  String get reviewReportOptionIncompleteExplanation;

  /// No description provided for @reviewReportOptionOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get reviewReportOptionOthers;

  /// No description provided for @reviewReportDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Additional details (optional)...'**
  String get reviewReportDetailsHint;

  /// No description provided for @reviewShareThoughtsOnQuestion.
  ///
  /// In en, this message translates to:
  /// **'Share your thoughts on Question {number}'**
  String reviewShareThoughtsOnQuestion(int number);

  /// No description provided for @reviewQuestionLabel.
  ///
  /// In en, this message translates to:
  /// **'Question {number}'**
  String reviewQuestionLabel(String number);

  /// No description provided for @examsEmptyStateDesc.
  ///
  /// In en, this message translates to:
  /// **'No exams available right now. Please check back later.'**
  String get examsEmptyStateDesc;

  /// No description provided for @customExamTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Exam'**
  String get customExamTitle;

  /// No description provided for @customExamCourseSelectionInfo.
  ///
  /// In en, this message translates to:
  /// **'After selecting a course, you can choose subjects, difficulty level, test mode and number of questions.'**
  String get customExamCourseSelectionInfo;

  /// No description provided for @customExamLoadingCourse.
  ///
  /// In en, this message translates to:
  /// **'Loading course name...'**
  String get customExamLoadingCourse;

  /// No description provided for @customExamSelectedCourse.
  ///
  /// In en, this message translates to:
  /// **'Selected Course'**
  String get customExamSelectedCourse;

  /// No description provided for @customExamQuestionType.
  ///
  /// In en, this message translates to:
  /// **'Question Type'**
  String get customExamQuestionType;

  /// No description provided for @customExamSelectQuestionType.
  ///
  /// In en, this message translates to:
  /// **'Select the type of questions'**
  String get customExamSelectQuestionType;

  /// No description provided for @customExamTestMode.
  ///
  /// In en, this message translates to:
  /// **'Test Mode'**
  String get customExamTestMode;

  /// No description provided for @customExamChooseTestExperience.
  ///
  /// In en, this message translates to:
  /// **'Choose the test experience'**
  String get customExamChooseTestExperience;

  /// No description provided for @customExamNumberOfQuestions.
  ///
  /// In en, this message translates to:
  /// **'Number of Questions'**
  String get customExamNumberOfQuestions;

  /// No description provided for @customExamChooseNumberOfQuestions.
  ///
  /// In en, this message translates to:
  /// **'Choose the number of questions'**
  String get customExamChooseNumberOfQuestions;

  /// No description provided for @customExamSelectOneOrMoreSubjects.
  ///
  /// In en, this message translates to:
  /// **'Select one or more subjects'**
  String get customExamSelectOneOrMoreSubjects;

  /// No description provided for @customExamSelectDifficultyLevel.
  ///
  /// In en, this message translates to:
  /// **'Select difficulty level'**
  String get customExamSelectDifficultyLevel;

  /// No description provided for @customExamRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove {item}'**
  String customExamRemoveItem(String item);

  /// No description provided for @reviewEmptyStateMessage.
  ///
  /// In en, this message translates to:
  /// **'No questions found for this filter.'**
  String get reviewEmptyStateMessage;

  /// No description provided for @reviewAnswersTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Answers - {title}'**
  String reviewAnswersTitle(String title);

  /// No description provided for @reviewQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String reviewQuestionCount(int current, int total);

  /// No description provided for @settingsAppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceTitle;

  /// No description provided for @settingsPlaybackTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning & Playback'**
  String get settingsPlaybackTitle;

  /// No description provided for @settingsAccessibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get settingsAccessibilityTitle;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsVideoQuality.
  ///
  /// In en, this message translates to:
  /// **'Video quality'**
  String get settingsVideoQuality;

  /// No description provided for @settingsVideoQualityCaption.
  ///
  /// In en, this message translates to:
  /// **'Set your preferred default quality'**
  String get settingsVideoQualityCaption;

  /// No description provided for @settingsAutoPlay.
  ///
  /// In en, this message translates to:
  /// **'Auto-play next lesson'**
  String get settingsAutoPlay;

  /// No description provided for @settingsTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSize;

  /// No description provided for @settingsHighContrast.
  ///
  /// In en, this message translates to:
  /// **'High Contrast'**
  String get settingsHighContrast;

  /// No description provided for @settingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Customize your learning experience'**
  String get settingsDescription;

  /// No description provided for @settingsThemeLightMode.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get settingsThemeLightMode;

  /// No description provided for @settingsThemeDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get settingsThemeDarkMode;

  /// No description provided for @settingsThemeSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsThemeSystemDefault;

  /// No description provided for @settingsPlaybackDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose playback quality'**
  String get settingsPlaybackDescription;

  /// No description provided for @settingsTextSizeDescription.
  ///
  /// In en, this message translates to:
  /// **'Adjust reading comfort'**
  String get settingsTextSizeDescription;

  /// No description provided for @settingsRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get settingsRecommended;

  /// No description provided for @settingsDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get settingsDefault;

  /// No description provided for @settingsAutoPlaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically start the next lesson'**
  String get settingsAutoPlaySubtitle;

  /// No description provided for @settingsRememberPlaybackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Remember playback speed'**
  String get settingsRememberPlaybackSpeed;

  /// No description provided for @settingsRememberPlaybackSpeedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start each video at the speed you last used'**
  String get settingsRememberPlaybackSpeedSubtitle;

  /// No description provided for @playbackSpeedRestored.
  ///
  /// In en, this message translates to:
  /// **'Playing at {speed}X'**
  String playbackSpeedRestored(String speed);

  /// No description provided for @playbackSpeedReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get playbackSpeedReset;

  /// No description provided for @rememberPlaybackSpeedPrompt.
  ///
  /// In en, this message translates to:
  /// **'Remember {speed}X for future videos?'**
  String rememberPlaybackSpeedPrompt(String speed);

  /// No description provided for @actionYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get actionYes;

  /// No description provided for @actionNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get actionNo;

  /// No description provided for @settingsHighContrastSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Increase visual contrast'**
  String get settingsHighContrastSubtitle;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// No description provided for @editProfileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get editProfileNameLabel;

  /// No description provided for @editProfileNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get editProfileNameHint;

  /// No description provided for @editProfileEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get editProfileEmailLabel;

  /// No description provided for @editProfileEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get editProfileEmailHint;

  /// No description provided for @editProfileEmailHelper.
  ///
  /// In en, this message translates to:
  /// **'Email cannot be changed'**
  String get editProfileEmailHelper;

  /// No description provided for @editProfilePhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get editProfilePhoneLabel;

  /// No description provided for @editProfilePhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get editProfilePhoneHint;

  /// No description provided for @editProfileSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get editProfileSave;

  /// No description provided for @editProfileSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get editProfileSuccess;

  /// No description provided for @editProfileErrorNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Name cannot be empty'**
  String get editProfileErrorNameEmpty;

  /// No description provided for @editProfilePhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile Photo'**
  String get editProfilePhotoLabel;

  /// No description provided for @editProfileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get editProfileChangePhoto;

  /// No description provided for @editProfileAvatarSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Profile Picture'**
  String get editProfileAvatarSheetTitle;

  /// No description provided for @editProfileCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get editProfileCamera;

  /// No description provided for @editProfileGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get editProfileGallery;

  /// No description provided for @editProfileRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get editProfileRemovePhoto;

  /// No description provided for @storeTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get storeTabTitle;

  /// No description provided for @storeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get storeSearchHint;

  /// No description provided for @storeSearchResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Results'**
  String get storeSearchResultsTitle;

  /// No description provided for @storeTrendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Trending Now'**
  String get storeTrendingTitle;

  /// No description provided for @storeRecommendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended For You'**
  String get storeRecommendedTitle;

  /// No description provided for @storeShortLessonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Most Viewed Videos'**
  String get storeShortLessonsTitle;

  /// No description provided for @storePopularTestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Popular Tests'**
  String get storePopularTestsTitle;

  /// No description provided for @storeStudyTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Study Tips & Updates'**
  String get storeStudyTipsTitle;

  /// No description provided for @storeFilterTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get storeFilterTrending;

  /// No description provided for @storeFilterRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get storeFilterRecommended;

  /// No description provided for @storeFilterShortLessons.
  ///
  /// In en, this message translates to:
  /// **'Short Lessons'**
  String get storeFilterShortLessons;

  /// No description provided for @storeFilterPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get storeFilterPopular;

  /// No description provided for @storeFilterStudyTips.
  ///
  /// In en, this message translates to:
  /// **'Study Tips'**
  String get storeFilterStudyTips;

  /// No description provided for @editProfileFirstNameLabel.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get editProfileFirstNameLabel;

  /// No description provided for @editProfileFirstNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your first name'**
  String get editProfileFirstNameHint;

  /// No description provided for @editProfileLastNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get editProfileLastNameLabel;

  /// No description provided for @editProfileLastNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your last name'**
  String get editProfileLastNameHint;

  /// No description provided for @labelMock.
  ///
  /// In en, this message translates to:
  /// **'Mock'**
  String get labelMock;

  /// No description provided for @labelPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get labelPractice;

  /// No description provided for @forumTitle.
  ///
  /// In en, this message translates to:
  /// **'Discussion Forum'**
  String get forumTitle;

  /// No description provided for @forumFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get forumFilterTitle;

  /// No description provided for @forumFilterByActivity.
  ///
  /// In en, this message translates to:
  /// **'Filter by Activity'**
  String get forumFilterByActivity;

  /// No description provided for @forumFilterClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get forumFilterClearAll;

  /// No description provided for @commonBackSemantic.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBackSemantic;

  /// No description provided for @commonClearSearchSemantic.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get commonClearSearchSemantic;

  /// No description provided for @forumFilterSemantic.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get forumFilterSemantic;

  /// No description provided for @forumFilterActivityPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted by me'**
  String get forumFilterActivityPosted;

  /// No description provided for @forumFilterActivityCommented.
  ///
  /// In en, this message translates to:
  /// **'Commented by me'**
  String get forumFilterActivityCommented;

  /// No description provided for @forumFilterActivityLiked.
  ///
  /// In en, this message translates to:
  /// **'Liked by me'**
  String get forumFilterActivityLiked;

  /// No description provided for @forumFilterActivityBookmarked.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked by me'**
  String get forumFilterActivityBookmarked;

  /// No description provided for @forumSortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get forumSortRecent;

  /// No description provided for @forumSortMostLiked.
  ///
  /// In en, this message translates to:
  /// **'Most Liked'**
  String get forumSortMostLiked;

  /// No description provided for @forumSortMostViewed.
  ///
  /// In en, this message translates to:
  /// **'Most Viewed'**
  String get forumSortMostViewed;

  /// No description provided for @forumSelectCourse.
  ///
  /// In en, this message translates to:
  /// **'Select a course to view discussions'**
  String get forumSelectCourse;

  /// No description provided for @forumThreadsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Threads'**
  String forumThreadsCount(int count);

  /// No description provided for @forumUnansweredCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Unanswered'**
  String forumUnansweredCount(int count);

  /// No description provided for @forumLabelAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get forumLabelAnswered;

  /// No description provided for @forumLabelUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get forumLabelUnanswered;

  /// No description provided for @forumSearchDiscussions.
  ///
  /// In en, this message translates to:
  /// **'Search discussions'**
  String get forumSearchDiscussions;

  /// No description provided for @forumCreatePost.
  ///
  /// In en, this message translates to:
  /// **'Create New Post'**
  String get forumCreatePost;

  /// No description provided for @forumNoDiscussions.
  ///
  /// In en, this message translates to:
  /// **'No discussions found yet'**
  String get forumNoDiscussions;

  /// No description provided for @forumDiscussion.
  ///
  /// In en, this message translates to:
  /// **'Discussion'**
  String get forumDiscussion;

  /// No description provided for @forumReplyPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write your reply here...'**
  String get forumReplyPlaceholder;

  /// No description provided for @forumCreateNewPost.
  ///
  /// In en, this message translates to:
  /// **'Create New Post'**
  String get forumCreateNewPost;

  /// No description provided for @forumPostTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Add a title...'**
  String get forumPostTitleHint;

  /// No description provided for @forumPostDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your question in detail...'**
  String get forumPostDescriptionHint;

  /// No description provided for @forumPostSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get forumPostSubjectLabel;

  /// No description provided for @forumPostDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get forumPostDescriptionLabel;

  /// No description provided for @forumPostCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get forumPostCategoryLabel;

  /// No description provided for @forumPostSelectCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get forumPostSelectCategoryTitle;

  /// No description provided for @forumButtonSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get forumButtonSubmit;

  /// No description provided for @forumButtonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get forumButtonCancel;

  /// No description provided for @attachmentSize.
  ///
  /// In en, this message translates to:
  /// **'Size: {size}'**
  String attachmentSize(String size);

  /// No description provided for @attachmentDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get attachmentDownload;

  /// No description provided for @attachmentDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get attachmentDownloading;

  /// No description provided for @attachmentViewFile.
  ///
  /// In en, this message translates to:
  /// **'View Downloaded File'**
  String get attachmentViewFile;

  /// No description provided for @dashboardWhatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s New'**
  String get dashboardWhatsNewTitle;

  /// No description provided for @dashboardRecentlyCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently Completed'**
  String get dashboardRecentlyCompletedTitle;

  /// No description provided for @dashboardResumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Resume Learning'**
  String get dashboardResumeTitle;

  /// No description provided for @dashboardPopularCoursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Popular Courses'**
  String get dashboardPopularCoursesTitle;

  /// No description provided for @dashboardRecentlyAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently Added'**
  String get dashboardRecentlyAddedTitle;

  /// No description provided for @downloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloadsTitle;

  /// No description provided for @downloadsVideosTab.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get downloadsVideosTab;

  /// No description provided for @downloadsAttachmentsTab.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get downloadsAttachmentsTab;

  /// No description provided for @downloadsVideosTabCount.
  ///
  /// In en, this message translates to:
  /// **'Videos ({count})'**
  String downloadsVideosTabCount(int count);

  /// No description provided for @downloadsAttachmentsTabCount.
  ///
  /// In en, this message translates to:
  /// **'Attachments ({count})'**
  String downloadsAttachmentsTabCount(int count);

  /// No description provided for @downloadsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No downloads found'**
  String get downloadsEmpty;

  /// No description provided for @downloadsEmptyVideosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your downloaded videos will appear here'**
  String get downloadsEmptyVideosSubtitle;

  /// No description provided for @downloadsEmptyAttachmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your downloaded files will appear here'**
  String get downloadsEmptyAttachmentsSubtitle;

  /// No description provided for @downloadsTotalVideos.
  ///
  /// In en, this message translates to:
  /// **'Total videos: {count}'**
  String downloadsTotalVideos(int count);

  /// No description provided for @downloadsTotalFiles.
  ///
  /// In en, this message translates to:
  /// **'Total files: {count}'**
  String downloadsTotalFiles(int count);

  /// No description provided for @downloadsStorageUsed.
  ///
  /// In en, this message translates to:
  /// **'{size} used'**
  String downloadsStorageUsed(String size);

  /// No description provided for @doubtsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No doubts found'**
  String get doubtsEmptyTitle;

  /// No description provided for @doubtsHeaderAskDoubt.
  ///
  /// In en, this message translates to:
  /// **'Ask a Doubt'**
  String get doubtsHeaderAskDoubt;

  /// No description provided for @doubtsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search doubts'**
  String get doubtsSearchHint;

  /// No description provided for @doubtsLabelUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get doubtsLabelUnanswered;

  /// No description provided for @doubtsLabelAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get doubtsLabelAnswered;

  /// No description provided for @doubtsReplyCount.
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 reply} other{{count} replies}}'**
  String doubtsReplyCount(num count);

  /// No description provided for @doubtsFormTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'What is your doubt about?'**
  String get doubtsFormTitleLabel;

  /// No description provided for @doubtsFormTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g I\'m unable to understand this question'**
  String get doubtsFormTitleHint;

  /// No description provided for @doubtsFormTitleError.
  ///
  /// In en, this message translates to:
  /// **'This field is required. Please enter a title describing your doubt.'**
  String get doubtsFormTitleError;

  /// No description provided for @doubtsFormDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Explain in detail about your doubt'**
  String get doubtsFormDescriptionLabel;

  /// No description provided for @doubtsFormDescriptionError.
  ///
  /// In en, this message translates to:
  /// **'This field is required. Please enter a detailed description of your doubt.'**
  String get doubtsFormDescriptionError;

  /// No description provided for @doubtsFormCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Topic'**
  String get doubtsFormCategoryLabel;

  /// No description provided for @doubtsFormCategoryError.
  ///
  /// In en, this message translates to:
  /// **'This field is required. Please select a topic.'**
  String get doubtsFormCategoryError;

  /// No description provided for @doubtsFormAttachmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Attachments (Optional)'**
  String get doubtsFormAttachmentsLabel;

  /// No description provided for @doubtsFormUploadAction.
  ///
  /// In en, this message translates to:
  /// **'Upload Image or PDF'**
  String get doubtsFormUploadAction;

  /// No description provided for @doubtsFormSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Submit Doubt'**
  String get doubtsFormSubmitAction;

  /// No description provided for @doubtsFormNextAction.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get doubtsFormNextAction;

  /// No description provided for @doubtsSubmitSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'How would you like to ask?'**
  String get doubtsSubmitSheetTitle;

  /// No description provided for @doubtsSubmitSheetAskAi.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get doubtsSubmitSheetAskAi;

  /// No description provided for @doubtsSubmitSheetAskAiDesc.
  ///
  /// In en, this message translates to:
  /// **'Get an instant AI-generated answer for your doubt'**
  String get doubtsSubmitSheetAskAiDesc;

  /// No description provided for @doubtsSubmitSheetAskMentor.
  ///
  /// In en, this message translates to:
  /// **'Ask Mentor'**
  String get doubtsSubmitSheetAskMentor;

  /// No description provided for @doubtsSubmitSheetAskMentorDesc.
  ///
  /// In en, this message translates to:
  /// **'Get assistance from a mentor for your doubt'**
  String get doubtsSubmitSheetAskMentorDesc;

  /// No description provided for @doubtsSubmitSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Doubt submitted successfully'**
  String get doubtsSubmitSuccessMessage;

  /// No description provided for @doubtsSubmitErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit doubt. Please try again.'**
  String get doubtsSubmitErrorMessage;

  /// No description provided for @doubtsFormCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get doubtsFormCancelAction;

  /// No description provided for @doubtsFormTopicsLabel.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get doubtsFormTopicsLabel;

  /// No description provided for @doubtsFormIdkLabel.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know'**
  String get doubtsFormIdkLabel;

  /// No description provided for @doubtsFormFailedToLoadTopics.
  ///
  /// In en, this message translates to:
  /// **'Failed to load topics'**
  String get doubtsFormFailedToLoadTopics;

  /// No description provided for @examInstructions.
  ///
  /// In en, this message translates to:
  /// **'Exam Instructions'**
  String get examInstructions;

  /// No description provided for @startExam.
  ///
  /// In en, this message translates to:
  /// **'Start Exam'**
  String get startExam;

  /// No description provided for @examTotalQuestions.
  ///
  /// In en, this message translates to:
  /// **'Total Questions'**
  String get examTotalQuestions;

  /// No description provided for @examDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get examDuration;

  /// No description provided for @examTotalMarks.
  ///
  /// In en, this message translates to:
  /// **'Total Marks'**
  String get examTotalMarks;

  /// No description provided for @examCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct Answer'**
  String get examCorrectAnswer;

  /// No description provided for @examWrongAnswer.
  ///
  /// In en, this message translates to:
  /// **'Wrong Answer'**
  String get examWrongAnswer;

  /// No description provided for @examStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Starts On'**
  String get examStartsOn;

  /// No description provided for @examEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends On'**
  String get examEndsOn;

  /// No description provided for @examForever.
  ///
  /// In en, this message translates to:
  /// **'Forever'**
  String get examForever;

  /// No description provided for @examDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam Details'**
  String get examDetailsTitle;

  /// No description provided for @errorCannotStartExam.
  ///
  /// In en, this message translates to:
  /// **'Oops! Cannot start exam'**
  String get errorCannotStartExam;

  /// No description provided for @errorUnknownOccurred.
  ///
  /// In en, this message translates to:
  /// **'An unknown error occurred.'**
  String get errorUnknownOccurred;

  /// No description provided for @actionGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get actionGoBack;

  /// No description provided for @nextSubject.
  ///
  /// In en, this message translates to:
  /// **'Next Subject'**
  String get nextSubject;

  /// No description provided for @nextSection.
  ///
  /// In en, this message translates to:
  /// **'Next Section'**
  String get nextSection;

  /// No description provided for @doubtDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Doubt'**
  String get doubtDetailTitle;

  /// No description provided for @errorFailedToLoadReplies.
  ///
  /// In en, this message translates to:
  /// **'Failed to load replies'**
  String get errorFailedToLoadReplies;

  /// No description provided for @errorFailedToLoadDoubtDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to load doubt details'**
  String get errorFailedToLoadDoubtDetails;

  /// No description provided for @labelMentor.
  ///
  /// In en, this message translates to:
  /// **'Mentor'**
  String get labelMentor;

  /// No description provided for @infoPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning Resources'**
  String get infoPageTitle;

  /// No description provided for @infoPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select a resource to view details'**
  String get infoPageSubtitle;

  /// No description provided for @infoPageEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No learning resources available yet.'**
  String get infoPageEmptyState;

  /// No description provided for @infoPageLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load resources. Please try again.'**
  String get infoPageLoadError;

  /// No description provided for @infoPageOpenCourse.
  ///
  /// In en, this message translates to:
  /// **'Open {title}'**
  String infoPageOpenCourse(String title);

  /// No description provided for @infoPageLessonsCount.
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 Lesson} other{{count} Lessons}}'**
  String infoPageLessonsCount(int count);

  /// No description provided for @videoLessonNoTranscriptAvailable.
  ///
  /// In en, this message translates to:
  /// **'No transcript available for this lesson.'**
  String get videoLessonNoTranscriptAvailable;

  /// No description provided for @videoLessonTranscriptionInProgress.
  ///
  /// In en, this message translates to:
  /// **'Transcription in progress'**
  String get videoLessonTranscriptionInProgress;

  /// No description provided for @videoLessonTranscriptionInProgressDesc.
  ///
  /// In en, this message translates to:
  /// **'We are currently generating the transcript for this video. Please check back shortly.'**
  String get videoLessonTranscriptionInProgressDesc;

  /// No description provided for @videoLessonFailedToLoadTranscript.
  ///
  /// In en, this message translates to:
  /// **'Failed to load transcript.'**
  String get videoLessonFailedToLoadTranscript;

  /// No description provided for @videoLessonNoNotesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No notes available for this lesson.'**
  String get videoLessonNoNotesAvailable;

  /// No description provided for @videoLessonNotesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Notes are currently empty.'**
  String get videoLessonNotesEmpty;

  /// No description provided for @videoLessonFailedToLoadNotes.
  ///
  /// In en, this message translates to:
  /// **'Failed to load lecture notes.'**
  String get videoLessonFailedToLoadNotes;

  /// No description provided for @labelSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get labelSave;

  /// No description provided for @labelUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get labelUncategorized;

  /// No description provided for @labelNewFolder.
  ///
  /// In en, this message translates to:
  /// **'New Folder'**
  String get labelNewFolder;

  /// No description provided for @actionCreateNewFolder.
  ///
  /// In en, this message translates to:
  /// **'Create new folder'**
  String get actionCreateNewFolder;

  /// No description provided for @hintEnterFolderName.
  ///
  /// In en, this message translates to:
  /// **'Enter Folder name'**
  String get hintEnterFolderName;

  /// No description provided for @hintExampleFolderName.
  ///
  /// In en, this message translates to:
  /// **'e.g. Physics, Revision'**
  String get hintExampleFolderName;

  /// No description provided for @errorFailedToLoadFolders.
  ///
  /// In en, this message translates to:
  /// **'Failed to load folders.'**
  String get errorFailedToLoadFolders;

  /// No description provided for @errorFailedToCreateFolder.
  ///
  /// In en, this message translates to:
  /// **'Failed to create folder. Please try again.'**
  String get errorFailedToCreateFolder;

  /// No description provided for @errorFailedToRenameFolder.
  ///
  /// In en, this message translates to:
  /// **'Failed to rename folder. Please try again.'**
  String get errorFailedToRenameFolder;

  /// No description provided for @bookmarkSaveToFolders.
  ///
  /// In en, this message translates to:
  /// **'Save to playlist or folders'**
  String get bookmarkSaveToFolders;

  /// No description provided for @bookmarkSaveTo.
  ///
  /// In en, this message translates to:
  /// **'Save to...'**
  String get bookmarkSaveTo;

  /// No description provided for @bookmarkAddedToFolder.
  ///
  /// In en, this message translates to:
  /// **'Added bookmark to {folderName}'**
  String bookmarkAddedToFolder(String folderName);

  /// No description provided for @bookmarkMovedToFolder.
  ///
  /// In en, this message translates to:
  /// **'Moved bookmark to {folderName}'**
  String bookmarkMovedToFolder(String folderName);

  /// No description provided for @bookmarkRemovedFromFolder.
  ///
  /// In en, this message translates to:
  /// **'Removed bookmark from {folderName}'**
  String bookmarkRemovedFromFolder(String folderName);

  /// No description provided for @bookmarkRemoved.
  ///
  /// In en, this message translates to:
  /// **'Bookmark removed'**
  String get bookmarkRemoved;

  /// No description provided for @errorFailedToUpdateBookmark.
  ///
  /// In en, this message translates to:
  /// **'Failed to update bookmark. Please try again.'**
  String get errorFailedToUpdateBookmark;

  /// No description provided for @errorFailedToRemoveBookmark.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove bookmark. Please try again.'**
  String get errorFailedToRemoveBookmark;

  /// No description provided for @lessonSpecializedViewerRequired.
  ///
  /// In en, this message translates to:
  /// **'Specialized viewer required for {type}'**
  String lessonSpecializedViewerRequired(String type);

  /// No description provided for @leaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboardTitle;

  /// No description provided for @leaderboardRankListTab.
  ///
  /// In en, this message translates to:
  /// **'Rank List'**
  String get leaderboardRankListTab;

  /// No description provided for @leaderboardCompetitorsTab.
  ///
  /// In en, this message translates to:
  /// **'Competitors'**
  String get leaderboardCompetitorsTab;

  /// No description provided for @leaderboardTimelineThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get leaderboardTimelineThisWeek;

  /// No description provided for @leaderboardTimelineThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get leaderboardTimelineThisMonth;

  /// No description provided for @leaderboardTimelineAllTime.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get leaderboardTimelineAllTime;

  /// No description provided for @leaderboardNoLearnersFound.
  ///
  /// In en, this message translates to:
  /// **'No learners found'**
  String get leaderboardNoLearnersFound;

  /// No description provided for @leaderboardErrorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading leaderboard'**
  String get leaderboardErrorLoading;

  /// No description provided for @leaderboardNoCompetitorsFound.
  ///
  /// In en, this message translates to:
  /// **'No competitors found'**
  String get leaderboardNoCompetitorsFound;

  /// No description provided for @leaderboardErrorLoadingCompetitors.
  ///
  /// In en, this message translates to:
  /// **'Error loading competitors'**
  String get leaderboardErrorLoadingCompetitors;

  /// No description provided for @leaderboardYouSuffix.
  ///
  /// In en, this message translates to:
  /// **' (You)'**
  String get leaderboardYouSuffix;

  /// No description provided for @loginActivityCurrentDevice.
  ///
  /// In en, this message translates to:
  /// **'Current Device'**
  String get loginActivityCurrentDevice;

  /// No description provided for @loginActivityNoActivityFound.
  ///
  /// In en, this message translates to:
  /// **'No login activity found'**
  String get loginActivityNoActivityFound;

  /// No description provided for @loginActivityLogoutOtherDevices.
  ///
  /// In en, this message translates to:
  /// **'Logout other devices'**
  String get loginActivityLogoutOtherDevices;

  /// No description provided for @loginActivityLogoutSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully logged out of other devices'**
  String get loginActivityLogoutSuccess;

  /// No description provided for @actionCloseDoubt.
  ///
  /// In en, this message translates to:
  /// **'Close Doubt'**
  String get actionCloseDoubt;

  /// No description provided for @messageDoubtResolved.
  ///
  /// In en, this message translates to:
  /// **'This doubt has been marked as resolved.'**
  String get messageDoubtResolved;

  /// No description provided for @messageDiscussionClosed.
  ///
  /// In en, this message translates to:
  /// **'This discussion thread is closed and read-only.'**
  String get messageDiscussionClosed;

  /// No description provided for @loginActivityLogoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to logout'**
  String get loginActivityLogoutFailed;

  /// No description provided for @forumErrorFailedToCreatePost.
  ///
  /// In en, this message translates to:
  /// **'Failed to create post'**
  String get forumErrorFailedToCreatePost;

  /// No description provided for @forumErrorDiscussionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Discussion not found'**
  String get forumErrorDiscussionNotFound;

  /// No description provided for @forumErrorLoadingComments.
  ///
  /// In en, this message translates to:
  /// **'Error loading comments'**
  String get forumErrorLoadingComments;

  /// No description provided for @forumCommentsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Comments Yet'**
  String get forumCommentsEmptyTitle;

  /// No description provided for @forumCommentsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Be the first to reply to this thread.'**
  String get forumCommentsEmptySubtitle;

  /// No description provided for @forumRepliesCount.
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 Reply} other{{count} Replies}}'**
  String forumRepliesCount(int count);

  /// No description provided for @forumRoleInstructor.
  ///
  /// In en, this message translates to:
  /// **'Instructor'**
  String get forumRoleInstructor;

  /// No description provided for @forumPendingModeration.
  ///
  /// In en, this message translates to:
  /// **'Pending Moderation'**
  String get forumPendingModeration;

  /// No description provided for @forumErrorFailedToPostReply.
  ///
  /// In en, this message translates to:
  /// **'Failed to post reply'**
  String get forumErrorFailedToPostReply;

  /// No description provided for @noAnnouncementsFound.
  ///
  /// In en, this message translates to:
  /// **'No announcements found.'**
  String get noAnnouncementsFound;

  /// No description provided for @commentsDisabledByAdmin.
  ///
  /// In en, this message translates to:
  /// **'Comments are disabled for this post by Administrator'**
  String get commentsDisabledByAdmin;

  /// No description provided for @bookmarkFolderItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 item} other{{count} items}}'**
  String bookmarkFolderItemsCount(int count);

  /// No description provided for @bookmarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarksTitle;

  /// No description provided for @bookmarkFilterAllContents.
  ///
  /// In en, this message translates to:
  /// **'All contents'**
  String get bookmarkFilterAllContents;

  /// No description provided for @bookmarkFilterQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get bookmarkFilterQuestions;

  /// No description provided for @bookmarkFilterVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get bookmarkFilterVideos;

  /// No description provided for @bookmarkFilterPDFs.
  ///
  /// In en, this message translates to:
  /// **'PDFs'**
  String get bookmarkFilterPDFs;

  /// No description provided for @bookmarkFilterNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get bookmarkFilterNotes;

  /// No description provided for @bookmarkFilterExamsAndQuiz.
  ///
  /// In en, this message translates to:
  /// **'Exams and Quiz'**
  String get bookmarkFilterExamsAndQuiz;

  /// No description provided for @bookmarkFilterLiveClasses.
  ///
  /// In en, this message translates to:
  /// **'Live Classes'**
  String get bookmarkFilterLiveClasses;

  /// No description provided for @bookmarkSortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get bookmarkSortRecent;

  /// No description provided for @bookmarkSortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get bookmarkSortOldest;

  /// No description provided for @bookmarkSortLastlyOpened.
  ///
  /// In en, this message translates to:
  /// **'Lastly opened'**
  String get bookmarkSortLastlyOpened;

  /// No description provided for @bookmarkTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get bookmarkTabAll;

  /// No description provided for @bookmarkTabFolders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get bookmarkTabFolders;

  /// No description provided for @bookmarkActionRenameFolder.
  ///
  /// In en, this message translates to:
  /// **'Rename Folder'**
  String get bookmarkActionRenameFolder;

  /// No description provided for @bookmarkActionDeleteFolder.
  ///
  /// In en, this message translates to:
  /// **'Delete Folder'**
  String get bookmarkActionDeleteFolder;

  /// No description provided for @bookmarkActionMoveBookmark.
  ///
  /// In en, this message translates to:
  /// **'Move Bookmark'**
  String get bookmarkActionMoveBookmark;

  /// No description provided for @bookmarkActionRemoveBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove Bookmark'**
  String get bookmarkActionRemoveBookmark;

  /// No description provided for @bookmarkDeleteFolderConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this folder?'**
  String get bookmarkDeleteFolderConfirmation;

  /// No description provided for @bookmarkLabelContentType.
  ///
  /// In en, this message translates to:
  /// **'Content Type'**
  String get bookmarkLabelContentType;

  /// No description provided for @bookmarkLabelSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get bookmarkLabelSortBy;

  /// No description provided for @bookmarkActionCreateFolder.
  ///
  /// In en, this message translates to:
  /// **'Create folder'**
  String get bookmarkActionCreateFolder;

  /// No description provided for @bookmarkLabelName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get bookmarkLabelName;

  /// No description provided for @bookmarkActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get bookmarkActionDelete;

  /// No description provided for @actionCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get actionCheck;

  /// No description provided for @examModeSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Exam Mode'**
  String get examModeSelectTitle;

  /// No description provided for @examModeRegularTitle.
  ///
  /// In en, this message translates to:
  /// **'Regular Mode'**
  String get examModeRegularTitle;

  /// No description provided for @examModeRegularDesc.
  ///
  /// In en, this message translates to:
  /// **'Take standard exam with a timer.'**
  String get examModeRegularDesc;

  /// No description provided for @examModeQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz Mode'**
  String get examModeQuizTitle;

  /// No description provided for @examModeQuizDesc.
  ///
  /// In en, this message translates to:
  /// **'Check answers as you go.'**
  String get examModeQuizDesc;

  /// No description provided for @resumeExamOnline.
  ///
  /// In en, this message translates to:
  /// **'Resume Exam Online'**
  String get resumeExamOnline;

  /// No description provided for @startExamOnline.
  ///
  /// In en, this message translates to:
  /// **'Start Exam Online'**
  String get startExamOnline;

  /// No description provided for @retakeExamOnline.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retakeExamOnline;

  /// No description provided for @retakeIncorrectExamOnline.
  ///
  /// In en, this message translates to:
  /// **'Retake Incorrect'**
  String get retakeIncorrectExamOnline;

  /// No description provided for @examMaxAttemptsReached.
  ///
  /// In en, this message translates to:
  /// **'You have reached the maximum attempts for this exam.'**
  String get examMaxAttemptsReached;

  /// No description provided for @examPreviousAttempts.
  ///
  /// In en, this message translates to:
  /// **'Previous Attempts'**
  String get examPreviousAttempts;

  /// No description provided for @examAttachFile.
  ///
  /// In en, this message translates to:
  /// **'Add file'**
  String get examAttachFile;

  /// No description provided for @examFilesOnlineModeOnly.
  ///
  /// In en, this message translates to:
  /// **'File answers are available in regular online exams.'**
  String get examFilesOnlineModeOnly;

  /// No description provided for @examFileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the file answer. Please try again.'**
  String get examFileSaveFailed;

  /// No description provided for @examFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Choose a file that is 50 MB or smaller.'**
  String get examFileTooLarge;

  /// No description provided for @examFileAttachment.
  ///
  /// In en, this message translates to:
  /// **'File {number}'**
  String examFileAttachment(int number);

  /// No description provided for @examFilePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get examFilePreview;

  /// No description provided for @labelDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get labelDate;

  /// No description provided for @analyticsInvalidTopicId.
  ///
  /// In en, this message translates to:
  /// **'Invalid Topic ID'**
  String get analyticsInvalidTopicId;

  /// No description provided for @analyticsTopicNotFound.
  ///
  /// In en, this message translates to:
  /// **'Topic not found'**
  String get analyticsTopicNotFound;

  /// No description provided for @analyticsErrorLoadingTopic.
  ///
  /// In en, this message translates to:
  /// **'Error loading topic analytics: {error}'**
  String analyticsErrorLoadingTopic(String error);

  /// No description provided for @analyticsSubCategory.
  ///
  /// In en, this message translates to:
  /// **'Sub Category'**
  String get analyticsSubCategory;

  /// No description provided for @analyticsStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get analyticsStrength;

  /// No description provided for @analyticsWeakness.
  ///
  /// In en, this message translates to:
  /// **'Weakness'**
  String get analyticsWeakness;

  /// No description provided for @analyticsUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get analyticsUnanswered;

  /// No description provided for @analyticsCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get analyticsCorrect;

  /// No description provided for @analyticsIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get analyticsIncorrect;

  /// No description provided for @analyticsAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get analyticsAccuracy;

  /// No description provided for @analyticsNoSubjectsFound.
  ///
  /// In en, this message translates to:
  /// **'No subjects found.'**
  String get analyticsNoSubjectsFound;

  /// No description provided for @filterEmptyStateMessage.
  ///
  /// In en, this message translates to:
  /// **'No {name} found.'**
  String filterEmptyStateMessage(String name);

  /// No description provided for @labelExams.
  ///
  /// In en, this message translates to:
  /// **'exams'**
  String get labelExams;

  /// No description provided for @analyticsStrengthCorrect.
  ///
  /// In en, this message translates to:
  /// **'Strength / Correct'**
  String get analyticsStrengthCorrect;

  /// No description provided for @analyticsWeaknessIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Weakness / Incorrect'**
  String get analyticsWeaknessIncorrect;

  /// No description provided for @analyticsSubjectUppercase.
  ///
  /// In en, this message translates to:
  /// **'SUBJECT'**
  String get analyticsSubjectUppercase;

  /// No description provided for @analyticsCorrectUppercase.
  ///
  /// In en, this message translates to:
  /// **'CORRECT'**
  String get analyticsCorrectUppercase;

  /// No description provided for @analyticsIncorrectUppercase.
  ///
  /// In en, this message translates to:
  /// **'INCORRECT'**
  String get analyticsIncorrectUppercase;

  /// No description provided for @analyticsUnansweredUppercase.
  ///
  /// In en, this message translates to:
  /// **'UNANSWERED'**
  String get analyticsUnansweredUppercase;

  /// No description provided for @analyticsFilterSubjects.
  ///
  /// In en, this message translates to:
  /// **'Filter subjects'**
  String get analyticsFilterSubjects;

  /// No description provided for @analyticsGraphReports.
  ///
  /// In en, this message translates to:
  /// **'Graph Reports'**
  String get analyticsGraphReports;

  /// No description provided for @analyticsTableReports.
  ///
  /// In en, this message translates to:
  /// **'Table Reports'**
  String get analyticsTableReports;

  /// No description provided for @analyticsSelectTab.
  ///
  /// In en, this message translates to:
  /// **'Select {label} tab'**
  String analyticsSelectTab(String label);

  /// No description provided for @customExamCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Exam'**
  String get customExamCreateTitle;

  /// No description provided for @customExamSelectCourse.
  ///
  /// In en, this message translates to:
  /// **'Select a course'**
  String get customExamSelectCourse;

  /// No description provided for @customExamSearchCourses.
  ///
  /// In en, this message translates to:
  /// **'Search courses'**
  String get customExamSearchCourses;

  /// No description provided for @customExamNoCoursesFound.
  ///
  /// In en, this message translates to:
  /// **'No courses found'**
  String get customExamNoCoursesFound;

  /// No description provided for @customExamStepScope.
  ///
  /// In en, this message translates to:
  /// **'Step 1: Practice Scope'**
  String get customExamStepScope;

  /// No description provided for @customExamFullCourse.
  ///
  /// In en, this message translates to:
  /// **'Full Course Practice'**
  String get customExamFullCourse;

  /// No description provided for @customExamCoverAllTopics.
  ///
  /// In en, this message translates to:
  /// **'Cover all topics'**
  String get customExamCoverAllTopics;

  /// No description provided for @customExamSpecificCourse.
  ///
  /// In en, this message translates to:
  /// **'Practice a specific course'**
  String get customExamSpecificCourse;

  /// No description provided for @customExamCoursePrefix.
  ///
  /// In en, this message translates to:
  /// **'Course: {name}'**
  String customExamCoursePrefix(String name);

  /// No description provided for @customExamStepSource.
  ///
  /// In en, this message translates to:
  /// **'Step 2: Question Source'**
  String get customExamStepSource;

  /// No description provided for @customExamSourcePrevYear.
  ///
  /// In en, this message translates to:
  /// **'Previous Year Questions'**
  String get customExamSourcePrevYear;

  /// No description provided for @customExamSourceBoard.
  ///
  /// In en, this message translates to:
  /// **'Board Papers'**
  String get customExamSourceBoard;

  /// No description provided for @customExamSourceImportant.
  ///
  /// In en, this message translates to:
  /// **'Important Questions'**
  String get customExamSourceImportant;

  /// No description provided for @customExamStepCount.
  ///
  /// In en, this message translates to:
  /// **'Step 3: Number of Questions'**
  String get customExamStepCount;

  /// No description provided for @customExamStepDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Step 4: Difficulty Level'**
  String get customExamStepDifficulty;

  /// No description provided for @customExamDiffEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get customExamDiffEasy;

  /// No description provided for @customExamDiffMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get customExamDiffMedium;

  /// No description provided for @customExamDiffHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get customExamDiffHard;

  /// No description provided for @customExamDiffMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get customExamDiffMixed;

  /// No description provided for @customExamStepMode.
  ///
  /// In en, this message translates to:
  /// **'Step 5: Attempt Mode'**
  String get customExamStepMode;

  /// No description provided for @customExamModeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get customExamModeQuiz;

  /// No description provided for @customExamModeQuizDesc.
  ///
  /// In en, this message translates to:
  /// **'Get instant feedback and explanations after each question'**
  String get customExamModeQuizDesc;

  /// No description provided for @customExamModeTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get customExamModeTest;

  /// No description provided for @customExamModeTestDesc.
  ///
  /// In en, this message translates to:
  /// **'Attempt like a real exam with a timer and final result'**
  String get customExamModeTestDesc;

  /// No description provided for @customExamBtnCreate.
  ///
  /// In en, this message translates to:
  /// **'Custom Exam'**
  String get customExamBtnCreate;

  /// No description provided for @customExamBtnGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get customExamBtnGoBack;

  /// No description provided for @customExamCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String customExamCountLabel(int count);

  /// No description provided for @customExamSelectAtLeastOneSubject.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one subject'**
  String get customExamSelectAtLeastOneSubject;

  /// No description provided for @customExamDifficultyLevel.
  ///
  /// In en, this message translates to:
  /// **'Difficulty Level'**
  String get customExamDifficultyLevel;

  /// No description provided for @customExamGenerateCustomExam.
  ///
  /// In en, this message translates to:
  /// **'Generate Custom Exam'**
  String get customExamGenerateCustomExam;

  /// No description provided for @customExamPleaseSelectAtLeastOneQuestionType.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one question type'**
  String get customExamPleaseSelectAtLeastOneQuestionType;

  /// No description provided for @customExamPleaseSelectTestMode.
  ///
  /// In en, this message translates to:
  /// **'Please select a test mode'**
  String get customExamPleaseSelectTestMode;

  /// No description provided for @customExamErrorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading courses'**
  String get customExamErrorLoading;

  /// No description provided for @customExamSelectSubjects.
  ///
  /// In en, this message translates to:
  /// **'Select Subjects'**
  String get customExamSelectSubjects;

  /// No description provided for @customExamDailyLimitExhausted.
  ///
  /// In en, this message translates to:
  /// **'You have exhausted your daily limits for custom exams.'**
  String get customExamDailyLimitExhausted;

  /// No description provided for @customExamMonthlyLimitExhausted.
  ///
  /// In en, this message translates to:
  /// **'You have exhausted your monthly limits for custom exams.'**
  String get customExamMonthlyLimitExhausted;

  /// No description provided for @examsTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get examsTabTitle;

  /// No description provided for @availableExamCoursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Available Exam Courses'**
  String get availableExamCoursesTitle;

  /// No description provided for @testSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting test...'**
  String get testSubmitting;

  /// No description provided for @reviewSubjectPerformanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject-wise Performance'**
  String get reviewSubjectPerformanceTitle;

  /// No description provided for @labelOverallPerformance.
  ///
  /// In en, this message translates to:
  /// **'Overall Performance'**
  String get labelOverallPerformance;

  /// No description provided for @labelSectionPerformance.
  ///
  /// In en, this message translates to:
  /// **'Section Performance'**
  String get labelSectionPerformance;

  /// No description provided for @reviewSubjectPerformanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Breakdown of your performance across each subject'**
  String get reviewSubjectPerformanceDesc;

  /// No description provided for @reviewSubjectAnalyticsError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load subject analytics: {error}'**
  String reviewSubjectAnalyticsError(String error);

  /// Label for the score obtained in the test
  ///
  /// In en, this message translates to:
  /// **'Your Score: {score}'**
  String testScoreResult(String score);

  /// No description provided for @reviewPerformanceOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Performance Overview'**
  String get reviewPerformanceOverviewTitle;

  /// No description provided for @reviewSubjectPerformanceTileDesc.
  ///
  /// In en, this message translates to:
  /// **'Analyze your performance across different subjects'**
  String get reviewSubjectPerformanceTileDesc;

  /// No description provided for @reviewExamReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam Review'**
  String get reviewExamReviewTitle;

  /// No description provided for @reviewExamReviewDesc.
  ///
  /// In en, this message translates to:
  /// **'Review each question with answers and explanations'**
  String get reviewExamReviewDesc;

  /// No description provided for @reviewAnalyticsForTitle.
  ///
  /// In en, this message translates to:
  /// **'Review Analytics for {title}'**
  String reviewAnalyticsForTitle(String title);

  /// No description provided for @defaultStudentName.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get defaultStudentName;

  /// No description provided for @examCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'Exam completed'**
  String get examCompletedLabel;

  /// No description provided for @downloadingExam.
  ///
  /// In en, this message translates to:
  /// **'Downloading Exam...'**
  String get downloadingExam;

  /// No description provided for @resumeOfflineExam.
  ///
  /// In en, this message translates to:
  /// **'Resume offline exam'**
  String get resumeOfflineExam;

  /// No description provided for @startOfflineExam.
  ///
  /// In en, this message translates to:
  /// **'Start offline exam'**
  String get startOfflineExam;

  /// No description provided for @downloadExamOffline.
  ///
  /// In en, this message translates to:
  /// **'Download Exam (Offline)'**
  String get downloadExamOffline;

  /// No description provided for @testSavedLocallyOffline.
  ///
  /// In en, this message translates to:
  /// **'Test saved locally. Results will be available once synced.'**
  String get testSavedLocallyOffline;

  /// No description provided for @offlineExamSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Exam saved. Connect to the internet and tap Sync to submit.'**
  String get offlineExamSavedToast;

  /// No description provided for @inProgressStatus.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get inProgressStatus;

  /// No description provided for @syncingStatus.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncingStatus;

  /// No description provided for @pendingSyncStatus.
  ///
  /// In en, this message translates to:
  /// **'Pending Sync'**
  String get pendingSyncStatus;

  /// No description provided for @submittedStatus.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get submittedStatus;

  /// No description provided for @syncExamAction.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncExamAction;

  /// No description provided for @examSyncSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Exam synced successfully.'**
  String get examSyncSuccessToast;

  /// No description provided for @examSyncFailedToast.
  ///
  /// In en, this message translates to:
  /// **'Failed to sync exam. Please check your internet connection.'**
  String get examSyncFailedToast;

  /// No description provided for @noAnswerGiven.
  ///
  /// In en, this message translates to:
  /// **'(No answer given)'**
  String get noAnswerGiven;

  /// No description provided for @correctAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct Answer:'**
  String get correctAnswerLabel;

  /// Error message when local offline exam data goes missing
  ///
  /// In en, this message translates to:
  /// **'Exam data not found. Your answers may not be submitted.'**
  String get errorOfflineDataNotFound;

  /// No description provided for @reviewScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get reviewScore;

  /// No description provided for @reviewPerformanceExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent Performance'**
  String get reviewPerformanceExcellent;

  /// No description provided for @reviewPerformanceAverage.
  ///
  /// In en, this message translates to:
  /// **'Average Performance'**
  String get reviewPerformanceAverage;

  /// No description provided for @reviewPerformanceLow.
  ///
  /// In en, this message translates to:
  /// **'Needs Improvement'**
  String get reviewPerformanceLow;

  /// No description provided for @reviewAttempted.
  ///
  /// In en, this message translates to:
  /// **'Attempted'**
  String get reviewAttempted;

  /// No description provided for @reviewCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get reviewCorrect;

  /// No description provided for @reviewAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get reviewAccuracy;

  /// No description provided for @reviewTimeTaken.
  ///
  /// In en, this message translates to:
  /// **'Time Taken'**
  String get reviewTimeTaken;

  /// No description provided for @reviewRank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get reviewRank;

  /// No description provided for @reviewPercentile.
  ///
  /// In en, this message translates to:
  /// **'Percentile'**
  String get reviewPercentile;

  /// No description provided for @reviewOfTotal.
  ///
  /// In en, this message translates to:
  /// **'of total'**
  String get reviewOfTotal;

  /// No description provided for @lessonDetails.
  ///
  /// In en, this message translates to:
  /// **'Lesson Details'**
  String get lessonDetails;

  /// No description provided for @questionIdArgs.
  ///
  /// In en, this message translates to:
  /// **'Question ID: {id}'**
  String questionIdArgs(String id);

  /// No description provided for @customExamPleaseSelectDifficultyLevel.
  ///
  /// In en, this message translates to:
  /// **'Please select a difficulty level'**
  String get customExamPleaseSelectDifficultyLevel;

  /// No description provided for @storeProductBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get storeProductBack;

  /// No description provided for @storeSelectPlan.
  ///
  /// In en, this message translates to:
  /// **'Select Plan'**
  String get storeSelectPlan;

  /// No description provided for @storeBuyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get storeBuyNow;

  /// No description provided for @storeProceedToBuy.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Buy'**
  String get storeProceedToBuy;

  /// No description provided for @storeSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get storeSubscribe;

  /// No description provided for @storeSelectPlanToProceed.
  ///
  /// In en, this message translates to:
  /// **'Select a plan to proceed with your purchase'**
  String get storeSelectPlanToProceed;

  /// No description provided for @storeSpecialDiscountApplied.
  ///
  /// In en, this message translates to:
  /// **'Special discount applied'**
  String get storeSpecialDiscountApplied;

  /// No description provided for @storeSpecialDiscount.
  ///
  /// In en, this message translates to:
  /// **'SPECIAL DISCOUNT'**
  String get storeSpecialDiscount;

  /// No description provided for @storeSelectedPlanTapToChange.
  ///
  /// In en, this message translates to:
  /// **'Selected plan: {plan}. Tap to change.'**
  String storeSelectedPlanTapToChange(String plan);

  /// No description provided for @storeCheckoutComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Checkout flow coming soon'**
  String get storeCheckoutComingSoon;

  /// No description provided for @storeValidityDays.
  ///
  /// In en, this message translates to:
  /// **'Validity: {days} days'**
  String storeValidityDays(String days);

  /// No description provided for @storeFromTo.
  ///
  /// In en, this message translates to:
  /// **'From {start} to {end}'**
  String storeFromTo(String start, String end);

  /// No description provided for @storeNoProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found.'**
  String get storeNoProductsFound;

  /// No description provided for @storeProductsLabel.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get storeProductsLabel;

  /// No description provided for @storeCategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get storeCategoriesLabel;

  /// No description provided for @storePlanSelected.
  ///
  /// In en, this message translates to:
  /// **'{planName}, {price}, selected'**
  String storePlanSelected(String planName, String price);

  /// No description provided for @storePlanUnselected.
  ///
  /// In en, this message translates to:
  /// **'{planName}, {price}'**
  String storePlanUnselected(String planName, String price);

  /// No description provided for @storeDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get storeDescription;

  /// No description provided for @storeCurriculum.
  ///
  /// In en, this message translates to:
  /// **'Curriculum'**
  String get storeCurriculum;

  /// No description provided for @storeMeetYourFaculty.
  ///
  /// In en, this message translates to:
  /// **'Meet your faculty'**
  String get storeMeetYourFaculty;

  /// No description provided for @storeMeetYourFacultyDescription.
  ///
  /// In en, this message translates to:
  /// **'Learn about the expert instructors teaching this course'**
  String get storeMeetYourFacultyDescription;

  /// No description provided for @storeFacultyIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Faculty Introduction'**
  String get storeFacultyIntroduction;

  /// No description provided for @storeTaughtBy.
  ///
  /// In en, this message translates to:
  /// **'Taught by {name}'**
  String storeTaughtBy(String name);

  /// No description provided for @storeTaughtByAndMore.
  ///
  /// In en, this message translates to:
  /// **'Taught by {name} and {count} more'**
  String storeTaughtByAndMore(String name, int count);

  /// No description provided for @storeYearsTeaching.
  ///
  /// In en, this message translates to:
  /// **'{years} years teaching'**
  String storeYearsTeaching(int years);

  /// No description provided for @storeIntroVideo.
  ///
  /// In en, this message translates to:
  /// **'Intro video'**
  String get storeIntroVideo;

  /// No description provided for @storeFacultyProfile.
  ///
  /// In en, this message translates to:
  /// **'Faculty profile'**
  String get storeFacultyProfile;

  /// No description provided for @storeHighlights.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get storeHighlights;

  /// No description provided for @storeQualifications.
  ///
  /// In en, this message translates to:
  /// **'Qualifications'**
  String get storeQualifications;

  /// No description provided for @storeAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get storeAbout;

  /// No description provided for @storeTeachesInThisProduct.
  ///
  /// In en, this message translates to:
  /// **'Teaches in this product'**
  String get storeTeachesInThisProduct;

  /// No description provided for @storeNowShowing.
  ///
  /// In en, this message translates to:
  /// **'Now showing'**
  String get storeNowShowing;

  /// No description provided for @storeWatchIntro.
  ///
  /// In en, this message translates to:
  /// **'Watch intro'**
  String get storeWatchIntro;

  /// No description provided for @storeIntroForCourse.
  ///
  /// In en, this message translates to:
  /// **'Intro for {course}'**
  String storeIntroForCourse(String course);

  /// No description provided for @storeShowFewer.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get storeShowFewer;

  /// No description provided for @storeShowAllFaculty.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} faculty'**
  String storeShowAllFaculty(int count);

  /// No description provided for @storeHaveDiscountCode.
  ///
  /// In en, this message translates to:
  /// **'Have a discount code?'**
  String get storeHaveDiscountCode;

  /// No description provided for @storePayInstallments.
  ///
  /// In en, this message translates to:
  /// **'Pay in installments'**
  String get storePayInstallments;

  /// No description provided for @storeDiscountCoupon.
  ///
  /// In en, this message translates to:
  /// **'Discount Coupon'**
  String get storeDiscountCoupon;

  /// No description provided for @storeChoosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose a Plan'**
  String get storeChoosePlan;

  /// No description provided for @storeChooseAPlan.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan'**
  String get storeChooseAPlan;

  /// No description provided for @storePickPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick the plan that fits you and how long you need it.'**
  String get storePickPlanSubtitle;

  /// No description provided for @storeComparePlans.
  ///
  /// In en, this message translates to:
  /// **'Compare plans'**
  String get storeComparePlans;

  /// No description provided for @storePlansLabel.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get storePlansLabel;

  /// No description provided for @storeCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get storeCourses;

  /// No description provided for @storeCourseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 course} other{{count} courses}}'**
  String storeCourseCount(int count);

  /// No description provided for @storeBenefitCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} benefits'**
  String storeBenefitCount(int count, int total);

  /// No description provided for @storeWhatYouGet.
  ///
  /// In en, this message translates to:
  /// **'What you get'**
  String get storeWhatYouGet;

  /// No description provided for @storePlanBenefits.
  ///
  /// In en, this message translates to:
  /// **'Plan Benefits'**
  String get storePlanBenefits;

  /// No description provided for @storePlanNotAvailableForDuration.
  ///
  /// In en, this message translates to:
  /// **'Not available for {duration}.'**
  String storePlanNotAvailableForDuration(String duration);

  /// No description provided for @storePlanAvailableForDuration.
  ///
  /// In en, this message translates to:
  /// **'Available for {duration}.'**
  String storePlanAvailableForDuration(String duration);

  /// No description provided for @storeBenefitIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get storeBenefitIncluded;

  /// No description provided for @storeBenefitNotIncluded.
  ///
  /// In en, this message translates to:
  /// **'Not included'**
  String get storeBenefitNotIncluded;

  /// No description provided for @storePayAmountNow.
  ///
  /// In en, this message translates to:
  /// **'Pay ₹{amount} now'**
  String storePayAmountNow(String amount);

  /// No description provided for @storeCouponAppliedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Coupon applied successfully! New total: {total}'**
  String storeCouponAppliedSuccess(String total);

  /// No description provided for @storeCoupon.
  ///
  /// In en, this message translates to:
  /// **'COUPON'**
  String get storeCoupon;

  /// No description provided for @storeCouponApplied.
  ///
  /// In en, this message translates to:
  /// **'Coupon applied'**
  String get storeCouponApplied;

  /// No description provided for @storeCouponAppliedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Coupon applied successfully'**
  String get storeCouponAppliedSuccessfully;

  /// No description provided for @storeYouSaved.
  ///
  /// In en, this message translates to:
  /// **'You saved ₹{amount}'**
  String storeYouSaved(String amount);

  /// No description provided for @storeAmountSaved.
  ///
  /// In en, this message translates to:
  /// **'₹{amount} saved!'**
  String storeAmountSaved(String amount);

  /// No description provided for @storeStatisticsChapters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Chapter} other{{count} Chapters}}'**
  String storeStatisticsChapters(int count);

  /// No description provided for @storeStatisticsVideos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Video} other{{count} Videos}}'**
  String storeStatisticsVideos(int count);

  /// No description provided for @storeStatisticsExams.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Exam} other{{count} Exams}}'**
  String storeStatisticsExams(int count);

  /// No description provided for @storeStatisticsAttachments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Attachment} other{{count} Attachments}}'**
  String storeStatisticsAttachments(int count);

  /// No description provided for @storeStatisticsNotes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Note} other{{count} Notes}}'**
  String storeStatisticsNotes(int count);

  /// No description provided for @storeInstallmentOrdinal.
  ///
  /// In en, this message translates to:
  /// **'Installment {installment}'**
  String storeInstallmentOrdinal(String installment);

  /// No description provided for @storeCouponHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Coupon Code'**
  String get storeCouponHint;

  /// No description provided for @storeApplyCoupon.
  ///
  /// In en, this message translates to:
  /// **'APPLY'**
  String get storeApplyCoupon;

  /// No description provided for @storeNoInstallmentPlans.
  ///
  /// In en, this message translates to:
  /// **'No installment plans available for this product.'**
  String get storeNoInstallmentPlans;

  /// No description provided for @storeLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get storeLoading;

  /// No description provided for @storeFailedToLoadPlans.
  ///
  /// In en, this message translates to:
  /// **'Failed to load plans'**
  String get storeFailedToLoadPlans;

  /// No description provided for @storeInstallmentPlansCalculationBase.
  ///
  /// In en, this message translates to:
  /// **'Installment plans are calculated based on the original price of ₹{price}.'**
  String storeInstallmentPlansCalculationBase(String price);

  /// No description provided for @storePaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on {date}'**
  String storePaidOn(String date);

  /// No description provided for @storeNoContentAvailable.
  ///
  /// In en, this message translates to:
  /// **'No content available'**
  String get storeNoContentAvailable;

  /// No description provided for @storeFailedToLoadContents.
  ///
  /// In en, this message translates to:
  /// **'Failed to load contents'**
  String get storeFailedToLoadContents;

  /// No description provided for @storeBuyToUnlock.
  ///
  /// In en, this message translates to:
  /// **'Buy to Unlock'**
  String get storeBuyToUnlock;

  /// No description provided for @storeFreePreview.
  ///
  /// In en, this message translates to:
  /// **'Free Preview'**
  String get storeFreePreview;

  /// No description provided for @storeDurationYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String storeDurationYears(int count);

  /// No description provided for @storeDurationDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String storeDurationDays(int count);

  /// No description provided for @paymentProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing your payment...'**
  String get paymentProcessing;

  /// No description provided for @paymentSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Payment Successful!'**
  String get paymentSuccessful;

  /// No description provided for @paymentSuccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Your enrollment has been confirmed successfully.'**
  String get paymentSuccessDescription;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment Failed'**
  String get paymentFailed;

  /// No description provided for @paymentFailedDescription.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get paymentFailedDescription;

  /// No description provided for @paymentPending.
  ///
  /// In en, this message translates to:
  /// **'Payment Pending'**
  String get paymentPending;

  /// No description provided for @paymentPendingDescription.
  ///
  /// In en, this message translates to:
  /// **'Your payment is being processed.'**
  String get paymentPendingDescription;

  /// No description provided for @paymentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment Cancelled'**
  String get paymentCancelled;

  /// No description provided for @paymentCancelledDescription.
  ///
  /// In en, this message translates to:
  /// **'You cancelled the payment.'**
  String get paymentCancelledDescription;

  /// No description provided for @paymentStartLearning.
  ///
  /// In en, this message translates to:
  /// **'Start Learning'**
  String get paymentStartLearning;

  /// No description provided for @paymentBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get paymentBackToHome;

  /// No description provided for @paymentTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get paymentTryAgain;

  /// No description provided for @paymentCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get paymentCancel;

  /// No description provided for @reviewExploreDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore More Details'**
  String get reviewExploreDetailsTitle;

  /// No description provided for @downloadedStatus.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloadedStatus;

  /// No description provided for @pdfWatermarkFallbackText.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get pdfWatermarkFallbackText;

  /// No description provided for @totalQuestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Qus'**
  String get totalQuestionsLabel;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @attendExamAction.
  ///
  /// In en, this message translates to:
  /// **'Attend Exam'**
  String get attendExamAction;

  /// No description provided for @openExamAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openExamAction;

  /// No description provided for @examDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Exam deleted'**
  String get examDeletedToast;

  /// No description provided for @deleteExamTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Exam?'**
  String get deleteExamTitle;

  /// No description provided for @deleteExamConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this downloaded exam?'**
  String get deleteExamConfirmationMessage;

  /// No description provided for @aiSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Chat'**
  String get aiSupportTitle;

  /// No description provided for @aiSupportAskingAi.
  ///
  /// In en, this message translates to:
  /// **'ASKING AI'**
  String get aiSupportAskingAi;

  /// No description provided for @contentAccessEnded.
  ///
  /// In en, this message translates to:
  /// **'Your access to this content has ended!'**
  String get contentAccessEnded;

  /// No description provided for @completePreviousContentToUnlock.
  ///
  /// In en, this message translates to:
  /// **'Complete previous content to unlock'**
  String get completePreviousContentToUnlock;

  /// No description provided for @accessExpired.
  ///
  /// In en, this message translates to:
  /// **'Access expired'**
  String get accessExpired;

  /// No description provided for @contentAvailableOn.
  ///
  /// In en, this message translates to:
  /// **'Available on {date}'**
  String contentAvailableOn(String date);

  /// No description provided for @accessExpiredOn.
  ///
  /// In en, this message translates to:
  /// **'Access expired on {date}'**
  String accessExpiredOn(String date);

  /// No description provided for @alreadyDownloadedTitle.
  ///
  /// In en, this message translates to:
  /// **'Already downloaded'**
  String get alreadyDownloadedTitle;

  /// No description provided for @alreadyDownloadedMessage.
  ///
  /// In en, this message translates to:
  /// **'This file is already in your device.'**
  String get alreadyDownloadedMessage;

  /// No description provided for @openFileAction.
  ///
  /// In en, this message translates to:
  /// **'Open File'**
  String get openFileAction;

  /// No description provided for @downloadAgainAction.
  ///
  /// In en, this message translates to:
  /// **'Download Again'**
  String get downloadAgainAction;

  /// No description provided for @downloadCompleted.
  ///
  /// In en, this message translates to:
  /// **'Download completed'**
  String get downloadCompleted;

  /// No description provided for @downloadStarted.
  ///
  /// In en, this message translates to:
  /// **'Download started'**
  String get downloadStarted;

  /// No description provided for @downloadingFile.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get downloadingFile;

  /// No description provided for @viewAction.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewAction;

  /// No description provided for @sessionExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Session Ended'**
  String get sessionExpiredTitle;

  /// No description provided for @sessionExpiredIconSemantics.
  ///
  /// In en, this message translates to:
  /// **'Session ended icon'**
  String get sessionExpiredIconSemantics;

  /// No description provided for @sessionExpiredLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Login Again'**
  String get sessionExpiredLoginButton;

  /// No description provided for @sessionExpiredFallbackMessage.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get sessionExpiredFallbackMessage;

  /// No description provided for @errorNoInternetTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection Error'**
  String get errorNoInternetTitle;

  /// No description provided for @errorSetupConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get errorSetupConnectionTitle;

  /// No description provided for @errorSetupConnectionMessage.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to set up the app and try again.'**
  String get errorSetupConnectionMessage;

  /// No description provided for @errorTimeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Timeout'**
  String get errorTimeoutTitle;

  /// No description provided for @errorSessionExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Session Expired'**
  String get errorSessionExpiredTitle;

  /// No description provided for @errorAccessDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Access Denied'**
  String get errorAccessDeniedTitle;

  /// No description provided for @errorNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Not Found'**
  String get errorNotFoundTitle;

  /// No description provided for @errorServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Server Error'**
  String get errorServerTitle;

  /// No description provided for @errorServerMessage.
  ///
  /// In en, this message translates to:
  /// **'The server is having trouble. Please try again later.'**
  String get errorServerMessage;

  /// No description provided for @errorRateLimitedTitle.
  ///
  /// In en, this message translates to:
  /// **'Too Many Requests'**
  String get errorRateLimitedTitle;

  /// No description provided for @labelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get labelConfirm;

  /// No description provided for @labelRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get labelRemove;

  /// No description provided for @labelClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get labelClose;

  /// No description provided for @labelDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get labelDone;

  /// No description provided for @dialogDeleteVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Video'**
  String get dialogDeleteVideoTitle;

  /// No description provided for @dialogDeleteVideoContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this downloaded video?'**
  String get dialogDeleteVideoContent;

  /// No description provided for @dialogDeleteDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Download'**
  String get dialogDeleteDownloadTitle;

  /// No description provided for @dialogDeleteDownloadContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this downloaded item?'**
  String get dialogDeleteDownloadContent;

  /// No description provided for @dialogRemoveBookmarkTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Bookmark'**
  String get dialogRemoveBookmarkTitle;

  /// No description provided for @dialogRemoveBookmarkContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this bookmark?'**
  String get dialogRemoveBookmarkContent;

  /// No description provided for @dialogCloseDoubtTitle.
  ///
  /// In en, this message translates to:
  /// **'Close Doubt'**
  String get dialogCloseDoubtTitle;

  /// No description provided for @dialogCloseDoubtContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to close this doubt?'**
  String get dialogCloseDoubtContent;

  /// No description provided for @dialogDeleteFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Folder'**
  String get dialogDeleteFolderTitle;

  /// No description provided for @dialogDeleteFolderContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this folder?'**
  String get dialogDeleteFolderContent;

  /// No description provided for @customExamSelectModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Mode'**
  String get customExamSelectModeTitle;

  /// No description provided for @customExamSelectModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to take this exam.'**
  String get customExamSelectModeDesc;

  /// No description provided for @customExamPracticeQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice Quiz'**
  String get customExamPracticeQuizTitle;

  /// No description provided for @customExamPracticeQuizDesc.
  ///
  /// In en, this message translates to:
  /// **'Answers revealed immediately'**
  String get customExamPracticeQuizDesc;

  /// No description provided for @customExamRegularTitle.
  ///
  /// In en, this message translates to:
  /// **'Regular Exam'**
  String get customExamRegularTitle;

  /// No description provided for @customExamRegularDesc.
  ///
  /// In en, this message translates to:
  /// **'Timed · results at the end'**
  String get customExamRegularDesc;

  /// No description provided for @customExamGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get customExamGenerating;

  /// No description provided for @customExamStart.
  ///
  /// In en, this message translates to:
  /// **'Start Exam'**
  String get customExamStart;

  /// No description provided for @customExamNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get customExamNext;

  /// No description provided for @customExamAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get customExamAll;

  /// No description provided for @customExamErrorLoadingConfig.
  ///
  /// In en, this message translates to:
  /// **'Error loading config'**
  String get customExamErrorLoadingConfig;

  /// No description provided for @customExamQuestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get customExamQuestionsLabel;

  /// No description provided for @customExamQuestionTypes.
  ///
  /// In en, this message translates to:
  /// **'Question Types'**
  String get customExamQuestionTypes;

  /// No description provided for @customExamAllSubjects.
  ///
  /// In en, this message translates to:
  /// **'All Subjects'**
  String get customExamAllSubjects;

  /// No description provided for @customExamAllOfSubject.
  ///
  /// In en, this message translates to:
  /// **'All of {subject}'**
  String customExamAllOfSubject(String subject);

  /// No description provided for @customExamEmptyStateTitle.
  ///
  /// In en, this message translates to:
  /// **'No Questionnaires added yet'**
  String get customExamEmptyStateTitle;

  /// No description provided for @customExamEmptyStateDesc.
  ///
  /// In en, this message translates to:
  /// **'Build your perfect test by combining subjects, difficulties, and question types.'**
  String get customExamEmptyStateDesc;

  /// No description provided for @customExamAddQuestionnaire.
  ///
  /// In en, this message translates to:
  /// **'Add Questionnaire'**
  String get customExamAddQuestionnaire;

  /// No description provided for @customExamAddMoreQuestionnaires.
  ///
  /// In en, this message translates to:
  /// **'Add more Questionnaires'**
  String get customExamAddMoreQuestionnaires;

  /// No description provided for @customExamLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Limit Reached ({used}/{total})'**
  String customExamLimitReached(int used, int total);

  /// No description provided for @customExamTotalQuestions.
  ///
  /// In en, this message translates to:
  /// **'Total Questions'**
  String get customExamTotalQuestions;

  /// No description provided for @customExamRemainingQuestions.
  ///
  /// In en, this message translates to:
  /// **'You have {remaining} questions remaining for this exam.'**
  String customExamRemainingQuestions(int remaining);

  /// Accessibility label for pull-to-refresh gesture
  ///
  /// In en, this message translates to:
  /// **'Pull to refresh'**
  String get pullToRefresh;

  /// Toast message shown when a pull-to-refresh operation fails
  ///
  /// In en, this message translates to:
  /// **'Refresh failed. Please try again.'**
  String get refreshFailed;

  /// No description provided for @liveStreamDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get liveStreamDuration;

  /// No description provided for @liveStreamStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get liveStreamStartTime;

  /// No description provided for @liveStreamAttendClass.
  ///
  /// In en, this message translates to:
  /// **'Attend Class'**
  String get liveStreamAttendClass;

  /// No description provided for @liveStreamNoRecordingTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording Not Available'**
  String get liveStreamNoRecordingTitle;

  /// No description provided for @liveStreamNoRecordingMessage.
  ///
  /// In en, this message translates to:
  /// **'No recording is available for this class.'**
  String get liveStreamNoRecordingMessage;

  /// No description provided for @liveStreamNotStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get liveStreamNotStartedTitle;

  /// No description provided for @liveStreamWaitingForHost.
  ///
  /// In en, this message translates to:
  /// **'Waiting for host to start the video conference'**
  String get liveStreamWaitingForHost;

  /// No description provided for @liveStreamEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get liveStreamEndedTitle;

  /// No description provided for @liveStreamEndedMessage.
  ///
  /// In en, this message translates to:
  /// **'This meeting has ended.'**
  String get liveStreamEndedMessage;

  /// No description provided for @liveStreamScheduledDefault.
  ///
  /// In en, this message translates to:
  /// **'This content is scheduled'**
  String get liveStreamScheduledDefault;

  /// No description provided for @liveStreamSessionDetails.
  ///
  /// In en, this message translates to:
  /// **'Session Details'**
  String get liveStreamSessionDetails;

  /// No description provided for @liveStreamStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get liveStreamStatus;

  /// No description provided for @liveStreamStatusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveStreamStatusLive;

  /// No description provided for @liveStreamJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to join the meeting. Please try again.'**
  String get liveStreamJoinFailed;

  /// No description provided for @teamsPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera and microphone access is required. Enable them in Settings to join.'**
  String get teamsPermissionRequired;

  /// No description provided for @teamsJoinMeetingLoading.
  ///
  /// In en, this message translates to:
  /// **'Joining meeting...'**
  String get teamsJoinMeetingLoading;

  /// No description provided for @teamsMissingJoinLink.
  ///
  /// In en, this message translates to:
  /// **'Meeting link is missing'**
  String get teamsMissingJoinLink;

  /// No description provided for @zoomPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera and microphone access is required. Enable them in Settings to join.'**
  String get zoomPermissionRequired;

  /// No description provided for @zoomJoinMeetingLoading.
  ///
  /// In en, this message translates to:
  /// **'Joining meeting...'**
  String get zoomJoinMeetingLoading;

  /// No description provided for @zoomPermissionDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera & microphone required'**
  String get zoomPermissionDialogTitle;

  /// No description provided for @zoomPermissionDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Camera and microphone access is blocked. Open Settings and enable them to use audio and video in this meeting.'**
  String get zoomPermissionDialogContent;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @meetingParticipantDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Participant'**
  String get meetingParticipantDefaultName;

  /// No description provided for @aiStudyCompanionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your AI study companion'**
  String get aiStudyCompanionTitle;

  /// No description provided for @aiWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask questions, understand concepts,\nand learn faster.'**
  String get aiWelcomeSubtitle;

  /// No description provided for @aiStartNewChat.
  ///
  /// In en, this message translates to:
  /// **'Start new chat'**
  String get aiStartNewChat;

  /// No description provided for @aiRecentChatsHeader.
  ///
  /// In en, this message translates to:
  /// **'Recent chats'**
  String get aiRecentChatsHeader;

  /// No description provided for @aiViewAllRecentChats.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get aiViewAllRecentChats;

  /// No description provided for @aiNewChatHeader.
  ///
  /// In en, this message translates to:
  /// **'New Chat'**
  String get aiNewChatHeader;

  /// No description provided for @aiComposerGreeting.
  ///
  /// In en, this message translates to:
  /// **'How can I help you today?'**
  String get aiComposerGreeting;

  /// No description provided for @aiChatHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat History'**
  String get aiChatHistoryTitle;

  /// Section header for conversations updated today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get aiHistoryToday;

  /// Section header for conversations updated yesterday
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get aiHistoryYesterday;

  /// Section header for conversations updated in the previous 7 days
  ///
  /// In en, this message translates to:
  /// **'Previous 7 days'**
  String get aiHistoryPrevious7Days;

  /// No description provided for @aiNoChatHistory.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get aiNoChatHistory;

  /// No description provided for @aiInitErrorBanner.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to AI assistant. Check your connection.'**
  String get aiInitErrorBanner;

  /// No description provided for @aiComposerPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get aiComposerPlaceholder;

  /// No description provided for @aiComposerAttachImage.
  ///
  /// In en, this message translates to:
  /// **'Upload an image'**
  String get aiComposerAttachImage;

  /// No description provided for @aiComposerTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get aiComposerTakePhoto;

  /// No description provided for @aiComposerSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get aiComposerSendMessage;

  /// No description provided for @aiComposerDeleteAttachment.
  ///
  /// In en, this message translates to:
  /// **'Remove attachment'**
  String get aiComposerDeleteAttachment;

  /// No description provided for @aiComposerAttachmentUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload image'**
  String get aiComposerAttachmentUploadFailed;

  /// No description provided for @aiChatPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Permission is required to attach images. Please enable it in Settings.'**
  String get aiChatPermissionRequired;

  /// No description provided for @aiChatAttachmentSizeExceeded.
  ///
  /// In en, this message translates to:
  /// **'Image size exceeds the 5 MB limit.'**
  String get aiChatAttachmentSizeExceeded;

  /// No description provided for @aiChatUnsupportedImageFormat.
  ///
  /// In en, this message translates to:
  /// **'Only JPEG, PNG, and WebP images are supported.'**
  String get aiChatUnsupportedImageFormat;

  /// No description provided for @aiAssistantLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiAssistantLabel;

  /// No description provided for @aiGenerationError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t generate a response. Please try again.'**
  String get aiGenerationError;

  /// No description provided for @aiTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get aiTryAgain;

  /// No description provided for @aiCopyMessageSemantic.
  ///
  /// In en, this message translates to:
  /// **'Copy message'**
  String get aiCopyMessageSemantic;

  /// No description provided for @aiMoreActionsSemantic.
  ///
  /// In en, this message translates to:
  /// **'More actions: {title}'**
  String aiMoreActionsSemantic(String title);

  /// No description provided for @aiMessageSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send message. '**
  String get aiMessageSendFailed;

  /// No description provided for @aiRetrySendMessageSemantic.
  ///
  /// In en, this message translates to:
  /// **'Tap to retry sending message'**
  String get aiRetrySendMessageSemantic;

  /// No description provided for @aiTapToRetry.
  ///
  /// In en, this message translates to:
  /// **'Tap to retry'**
  String get aiTapToRetry;

  /// No description provided for @aiMessageSending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get aiMessageSending;

  /// No description provided for @aiGeneratingResponse.
  ///
  /// In en, this message translates to:
  /// **'Generating response...'**
  String get aiGeneratingResponse;

  /// No description provided for @aiEmptyStateTitle.
  ///
  /// In en, this message translates to:
  /// **'What can I help with?'**
  String get aiEmptyStateTitle;

  /// No description provided for @aiSuggestionExplainConcept.
  ///
  /// In en, this message translates to:
  /// **'Explain concept'**
  String get aiSuggestionExplainConcept;

  /// No description provided for @aiSuggestionSolveProblem.
  ///
  /// In en, this message translates to:
  /// **'Solve problem'**
  String get aiSuggestionSolveProblem;

  /// No description provided for @aiSuggestionPracticeQuestions.
  ///
  /// In en, this message translates to:
  /// **'Practice questions'**
  String get aiSuggestionPracticeQuestions;

  /// No description provided for @aiSuggestionStudyTips.
  ///
  /// In en, this message translates to:
  /// **'Study tips'**
  String get aiSuggestionStudyTips;

  /// No description provided for @aiSuggestionExplainConceptPrompt.
  ///
  /// In en, this message translates to:
  /// **'Explain the concept of '**
  String get aiSuggestionExplainConceptPrompt;

  /// No description provided for @aiSuggestionSolveProblemPrompt.
  ///
  /// In en, this message translates to:
  /// **'Help me solve this problem: '**
  String get aiSuggestionSolveProblemPrompt;

  /// No description provided for @aiSuggestionPracticeQuestionsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Give me practice questions on '**
  String get aiSuggestionPracticeQuestionsPrompt;

  /// No description provided for @aiSuggestionStudyTipsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Give me study tips for '**
  String get aiSuggestionStudyTipsPrompt;

  /// No description provided for @announcementsQuickLinks.
  ///
  /// In en, this message translates to:
  /// **'Quick Links'**
  String get announcementsQuickLinks;

  /// No description provided for @announcementsFilterByCategory.
  ///
  /// In en, this message translates to:
  /// **'Filter by Category'**
  String get announcementsFilterByCategory;

  /// No description provided for @announcementsAllPosts.
  ///
  /// In en, this message translates to:
  /// **'All Posts'**
  String get announcementsAllPosts;

  /// No description provided for @announcementsCloseFilter.
  ///
  /// In en, this message translates to:
  /// **'Close category filter'**
  String get announcementsCloseFilter;

  /// No description provided for @announcementsFilterAction.
  ///
  /// In en, this message translates to:
  /// **'Filter categories'**
  String get announcementsFilterAction;

  /// No description provided for @announcementsClearCategoryFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear {category} filter'**
  String announcementsClearCategoryFilter(String category);

  /// No description provided for @announcementsSelectedFilter.
  ///
  /// In en, this message translates to:
  /// **'Selected filter: {category}. Tap to change filter'**
  String announcementsSelectedFilter(String category);

  /// No description provided for @qotdTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Questions'**
  String get qotdTitle;

  /// No description provided for @qotdEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No questions available today.'**
  String get qotdEmptyState;

  /// No description provided for @qotdErrorFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load daily questions'**
  String get qotdErrorFailedToLoad;

  /// No description provided for @qotdRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get qotdRetry;

  /// No description provided for @qotdAttemptedCount.
  ///
  /// In en, this message translates to:
  /// **'{attempted} / {total} Attempted'**
  String qotdAttemptedCount(int attempted, int total);

  /// No description provided for @qotdSubtitleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Fantastic job! You\'ve conquered today\'s challenge. Keep up the momentum!'**
  String get qotdSubtitleCompleted;

  /// No description provided for @qotdSubtitleInProgress.
  ///
  /// In en, this message translates to:
  /// **'You\'re on track to finish your daily goal. Just {remaining} more questions to go!'**
  String qotdSubtitleInProgress(int remaining);

  /// No description provided for @qotdSubtitleNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Kickstart your learning journey today! Complete your daily goal to stay ahead.'**
  String get qotdSubtitleNotStarted;

  /// No description provided for @qotdStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get qotdStatusCompleted;

  /// No description provided for @qotdStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'IN PROGRESS'**
  String get qotdStatusInProgress;

  /// No description provided for @qotdStatusNotStarted.
  ///
  /// In en, this message translates to:
  /// **'NOT STARTED'**
  String get qotdStatusNotStarted;

  /// No description provided for @qotdDifficulty.
  ///
  /// In en, this message translates to:
  /// **'DIFFICULTY'**
  String get qotdDifficulty;

  /// No description provided for @qotdTargetedSubjects.
  ///
  /// In en, this message translates to:
  /// **'TARGETED SUBJECTS'**
  String get qotdTargetedSubjects;

  /// No description provided for @qotdCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get qotdCorrect;

  /// No description provided for @qotdIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get qotdIncorrect;

  /// No description provided for @qotdUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get qotdUnanswered;

  /// No description provided for @qotdStartQuiz.
  ///
  /// In en, this message translates to:
  /// **'Start Quiz'**
  String get qotdStartQuiz;

  /// No description provided for @qotdResumeQuiz.
  ///
  /// In en, this message translates to:
  /// **'Resume Quiz'**
  String get qotdResumeQuiz;

  /// No description provided for @qotdViewSolutions.
  ///
  /// In en, this message translates to:
  /// **'View Solutions'**
  String get qotdViewSolutions;

  /// No description provided for @qotdMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get qotdMixed;

  /// No description provided for @qotdGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get qotdGeneral;

  /// No description provided for @qotdQuestionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String qotdQuestionProgress(int current, int total);

  /// No description provided for @qotdPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get qotdPrevious;

  /// No description provided for @qotdNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get qotdNext;

  /// No description provided for @qotdCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get qotdCheck;

  /// No description provided for @qotdFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get qotdFinish;

  /// No description provided for @qotdProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get qotdProgressLabel;

  /// No description provided for @qotdExplanationTitle.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get qotdExplanationTitle;

  /// No description provided for @qotdNoExplanation.
  ///
  /// In en, this message translates to:
  /// **'No explanation available'**
  String get qotdNoExplanation;

  /// No description provided for @qotdEmptyStateTitle.
  ///
  /// In en, this message translates to:
  /// **'No Daily Questions Available'**
  String get qotdEmptyStateTitle;

  /// No description provided for @qotdEmptyStateBody.
  ///
  /// In en, this message translates to:
  /// **'There are no questions configured for your account today. Please check back later to continue learning!'**
  String get qotdEmptyStateBody;

  /// No description provided for @qotdBackToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to Dashboard'**
  String get qotdBackToDashboard;

  /// No description provided for @qotdNextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get qotdNextQuestion;

  /// No description provided for @qotdCheckAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get qotdCheckAnswer;

  /// No description provided for @qotdOptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Option'**
  String get qotdOptionLabel;

  /// No description provided for @qotdSingleCorrect.
  ///
  /// In en, this message translates to:
  /// **'Single Correct'**
  String get qotdSingleCorrect;

  /// No description provided for @qotdMultipleCorrect.
  ///
  /// In en, this message translates to:
  /// **'Multiple Correct'**
  String get qotdMultipleCorrect;

  /// No description provided for @qotdErrorSubmitAnswer.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit answer. Please try again.'**
  String get qotdErrorSubmitAnswer;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get free;

  /// No description provided for @pdfPasswordProtectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Password Protected'**
  String get pdfPasswordProtectedTitle;

  /// No description provided for @pdfPasswordProtectedMessage.
  ///
  /// In en, this message translates to:
  /// **'This document is password protected. Please enter the password to view.'**
  String get pdfPasswordProtectedMessage;

  /// No description provided for @pdfPasswordRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'A password is required to view this document.'**
  String get pdfPasswordRequiredMessage;

  /// No description provided for @pdfPasswordIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get pdfPasswordIncorrect;

  /// No description provided for @pdfPasswordActionOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pdfPasswordActionOpen;

  /// No description provided for @dashboardLiveClassTodayTime.
  ///
  /// In en, this message translates to:
  /// **'Today, {timeRange}'**
  String dashboardLiveClassTodayTime(String timeRange);

  /// No description provided for @dashboardLiveClassStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts at {time}'**
  String dashboardLiveClassStartsAt(String time);

  /// No description provided for @dashboardLiveClassStatusLiveNow.
  ///
  /// In en, this message translates to:
  /// **'LIVE NOW'**
  String get dashboardLiveClassStatusLiveNow;

  /// No description provided for @dashboardLiveClassStatusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'UPCOMING'**
  String get dashboardLiveClassStatusUpcoming;

  /// No description provided for @dashboardLiveClassStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get dashboardLiveClassStatusCompleted;

  /// No description provided for @dashboardLiveClassStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'CANCELLED'**
  String get dashboardLiveClassStatusCancelled;

  /// No description provided for @dashboardLiveClassJoinNow.
  ///
  /// In en, this message translates to:
  /// **'Join Now'**
  String get dashboardLiveClassJoinNow;

  /// No description provided for @dashboardLiveClassWatchRecording.
  ///
  /// In en, this message translates to:
  /// **'Watch Recording'**
  String get dashboardLiveClassWatchRecording;

  /// No description provided for @dashboardLiveClassCancelled.
  ///
  /// In en, this message translates to:
  /// **'This class has been cancelled'**
  String get dashboardLiveClassCancelled;

  /// Header title on the enforce student data screen
  ///
  /// In en, this message translates to:
  /// **'Complete Profile'**
  String get enforceStudentDataTitle;

  /// Logout button label on the enforce student data screen
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get enforceStudentDataLogout;

  /// Primary action button to proceed after completing student data form
  ///
  /// In en, this message translates to:
  /// **'Continue to App'**
  String get enforceStudentDataContinue;

  /// Toast shown when the student taps Continue but the form is still incomplete
  ///
  /// In en, this message translates to:
  /// **'Please complete and save your details first.'**
  String get enforceStudentDataIncomplete;

  /// Toast shown when the permission check API call fails
  ///
  /// In en, this message translates to:
  /// **'Unable to verify profile details. Please try again.'**
  String get enforceStudentDataVerifyError;

  /// Label indicating an AI assistant generation was stopped by the user or system
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get aiStoppedResponse;

  /// Title for restricted AI chat card
  ///
  /// In en, this message translates to:
  /// **'AI chat not available'**
  String get aiAccessRestrictedTitle;

  /// Body message displayed in the restricted AI chat card
  ///
  /// In en, this message translates to:
  /// **'AI chat is not enabled for your account.\nPlease contact your administrator.'**
  String get aiAccessRestrictedMessage;

  /// Title for the confirmation dialog when deleting an AI chat conversation
  ///
  /// In en, this message translates to:
  /// **'Delete conversation?'**
  String get aiDeleteConversationTitle;

  /// Message in confirmation dialog warning that conversation deletion is irreversible
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this conversation? This action cannot be undone.'**
  String get aiDeleteConversationMessage;

  /// Message in confirmation dialog with conversation title warning that deletion is irreversible
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{title}\"? This action cannot be undone.'**
  String aiDeleteConversationNamedMessage(String title);

  /// Button label for confirming conversation deletion
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get aiDeleteConversationAction;

  /// Feedback message shown after a conversation is successfully deleted
  ///
  /// In en, this message translates to:
  /// **'Conversation deleted'**
  String get aiConversationDeleted;

  /// Warning message when user tries to delete a conversation while generation is in flight
  ///
  /// In en, this message translates to:
  /// **'Cannot delete conversation while a response is generating.'**
  String get aiCannotDeleteWhileGenerating;

  /// Error message when conversation deletion fails
  ///
  /// In en, this message translates to:
  /// **'Failed to delete conversation. Please try again.'**
  String get aiDeleteConversationFailed;

  /// Accessibility label for deleting a specific conversation from history
  ///
  /// In en, this message translates to:
  /// **'Delete: {title}'**
  String aiDeleteConversationNamed(String title);

  /// Action label for renaming a conversation
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get aiRenameConversationAction;

  /// Warning message when user tries to rename a conversation while generation is in flight
  ///
  /// In en, this message translates to:
  /// **'Cannot rename conversation while a response is generating.'**
  String get aiCannotRenameWhileGenerating;

  /// Error message when conversation renaming fails
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach AI Chat. Check your connection and try again.'**
  String get aiRenameConversationFailed;

  /// Title displayed on the image cropping screen or toolbar
  ///
  /// In en, this message translates to:
  /// **'Crop Image'**
  String get cropImage;

  /// Accessibility semantic label for hero banner pagination indicator
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String heroBannerPageIndicator(int current, int total);

  /// Accessibility semantic label fallback for hero banner without a title
  ///
  /// In en, this message translates to:
  /// **'Banner {index}'**
  String heroBannerFallbackTitle(int index);

  /// Hint text for text/essay/numerical answer input field in exam questions
  ///
  /// In en, this message translates to:
  /// **'Please enter your answer'**
  String get enterYourAnswerHint;

  /// Message shown when Apple StoreKit In-App Purchases are disabled or unavailable on the device
  ///
  /// In en, this message translates to:
  /// **'In-App Purchases are unavailable on this device.'**
  String get appleIapUnavailableOnDevice;

  /// Error message when loading StoreKit product details fails
  ///
  /// In en, this message translates to:
  /// **'Unable to load App Store products. Please try again.'**
  String get appleIapLoadProductsFailed;

  /// Error message when a product has no Apple product ID configured
  ///
  /// In en, this message translates to:
  /// **'Apple In-App Purchase is not configured for this product.'**
  String get appleIapNotConfigured;

  /// Error message when the App Store product details could not be loaded
  ///
  /// In en, this message translates to:
  /// **'This product is currently unavailable on the App Store.'**
  String get appleIapProductUnavailable;

  /// Error message when StoreKit fails to start the purchase sheet
  ///
  /// In en, this message translates to:
  /// **'Unable to start Apple In-App Purchase.'**
  String get appleIapStartFailed;

  /// Generic error message when an Apple In-App Purchase fails
  ///
  /// In en, this message translates to:
  /// **'Apple In-App Purchase failed.'**
  String get appleIapPurchaseFailed;

  /// Error message when initiating or completing an Apple In-App Purchase fails
  ///
  /// In en, this message translates to:
  /// **'Unable to complete Apple In-App Purchase. Please try again.'**
  String get appleIapCompleteFailed;

  /// Status message when an Apple In-App Purchase is awaiting approval such as Ask to Buy
  ///
  /// In en, this message translates to:
  /// **'Purchase is pending approval.'**
  String get appleIapPendingApproval;

  /// Message shown when the user cancels an Apple In-App Purchase
  ///
  /// In en, this message translates to:
  /// **'Purchase was cancelled.'**
  String get appleIapCancelled;

  /// Success message shown after an Apple In-App Purchase is verified
  ///
  /// In en, this message translates to:
  /// **'Purchase completed successfully.'**
  String get appleIapSuccess;

  /// Error message shown when backend verification of an Apple In-App Purchase fails
  ///
  /// In en, this message translates to:
  /// **'Could not verify your purchase. Please try again.'**
  String get appleIapVerifyFailed;

  /// Section header for purchase settings on iOS
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get settingsPurchasesSection;

  /// Title and button label for restoring previous Apple In-App Purchases
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get appleIapRestorePurchases;

  /// Subtitle shown while checking App Store for restorable purchases
  ///
  /// In en, this message translates to:
  /// **'Checking App Store purchases...'**
  String get appleIapRestoreChecking;

  /// Subtitle for the Restore Purchases row in Settings
  ///
  /// In en, this message translates to:
  /// **'Recover previous Apple In-App Purchases'**
  String get appleIapRestoreSubtitle;

  /// Message shown when Apple In-App Purchases are restored
  ///
  /// In en, this message translates to:
  /// **'Purchases restored successfully.'**
  String get appleIapRestoreSuccess;

  /// Message shown when restored Apple purchases are already active on the account
  ///
  /// In en, this message translates to:
  /// **'Your purchases are already available.'**
  String get appleIapRestoreAlreadyAvailable;

  /// Message shown when a previous Apple subscription is expired
  ///
  /// In en, this message translates to:
  /// **'Previous subscription has expired and cannot be restored.'**
  String get appleIapRestoreExpired;

  /// Message shown when a restored Apple purchase belongs to a different student account
  ///
  /// In en, this message translates to:
  /// **'This Apple purchase belongs to another Testpress account.'**
  String get appleIapRestoreWrongAccount;

  /// Message shown when StoreKit finds no recoverable purchases
  ///
  /// In en, this message translates to:
  /// **'No recoverable purchases found.'**
  String get appleIapRestoreEmpty;

  /// Fallback error message when StoreKit restore fails
  ///
  /// In en, this message translates to:
  /// **'Could not restore purchases. Please try again.'**
  String get appleIapRestoreFailed;

  /// Fallback error message when backend verification of restored purchases fails
  ///
  /// In en, this message translates to:
  /// **'Could not verify restored purchases. Please try again.'**
  String get appleIapRestoreVerifyFailed;

  /// Message shown when an Apple In-App Purchase conflicts with a purchase on another account
  ///
  /// In en, this message translates to:
  /// **'Already purchased on another account.'**
  String get appleIapAlreadyPurchasedAnotherAccount;

  /// Placeholder text in the search bar inside a course folder
  ///
  /// In en, this message translates to:
  /// **'Search learning materials...'**
  String get courseFolderSearchHint;

  /// Empty state message when course folder search returns no matching learning materials
  ///
  /// In en, this message translates to:
  /// **'No results found for \"{query}\"'**
  String courseFolderSearchEmpty(String query);

  /// No description provided for @examChooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose exam language'**
  String get examChooseLanguage;

  /// No description provided for @examLanguageLookupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check exam languages. Try again.'**
  String get examLanguageLookupFailed;

  /// No description provided for @examLanguageWithCode.
  ///
  /// In en, this message translates to:
  /// **'Language ({code})'**
  String examLanguageWithCode(String code);

  /// Title for the custom exam history screen and header
  ///
  /// In en, this message translates to:
  /// **'Custom exam history'**
  String get customExamHistoryTitle;

  /// Footer message shown at the end of custom exam history list
  ///
  /// In en, this message translates to:
  /// **'That\'s all your custom exams'**
  String get customExamHistoryAllExamsLoaded;

  /// Title shown when there are no custom exam attempts
  ///
  /// In en, this message translates to:
  /// **'No custom exams yet'**
  String get customExamHistoryNoExamsYet;

  /// Description shown when there are no custom exam attempts
  ///
  /// In en, this message translates to:
  /// **'Custom exams you take in this course will show up here.'**
  String get customExamHistoryEmptyDesc;

  /// Button label to create a new custom exam
  ///
  /// In en, this message translates to:
  /// **'Create custom exam'**
  String get customExamHistoryCreateButton;

  /// Title shown when attempts fail to load
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your attempts'**
  String get customExamHistoryErrorTitle;

  /// Description shown when attempts fail to load
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get customExamHistoryErrorDesc;

  /// Title for confirmation dialog when retaking an exam
  ///
  /// In en, this message translates to:
  /// **'Retake this exam?'**
  String get customExamHistoryRetakeDialogTitle;

  /// Description for retake confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'This starts a new attempt of “{title}”.'**
  String customExamHistoryRetakeDialogDesc(String title);

  /// Toast message when starting retake
  ///
  /// In en, this message translates to:
  /// **'Starting retake'**
  String get customExamHistoryRetakeStarting;

  /// Toast error message when retake fails
  ///
  /// In en, this message translates to:
  /// **'Failed to start retake. Please try again.'**
  String get customExamHistoryRetakeFailed;

  /// Title for rename exam dialog
  ///
  /// In en, this message translates to:
  /// **'Rename exam'**
  String get customExamHistoryRenameDialogTitle;

  /// Placeholder hint for exam rename input field
  ///
  /// In en, this message translates to:
  /// **'e.g. Physics revision'**
  String get customExamHistoryRenameHint;

  /// Toast message confirming exam was renamed
  ///
  /// In en, this message translates to:
  /// **'Exam renamed'**
  String get customExamHistoryRenamedSuccess;

  /// Toast error message when renaming custom exam fails
  ///
  /// In en, this message translates to:
  /// **'Failed to rename exam. Please try again.'**
  String get customExamHistoryRenameFailed;

  /// Action label to resume an in-progress exam attempt
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get customExamHistoryActionResume;

  /// Action label to review a completed exam attempt
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get customExamHistoryActionReview;

  /// Action label to retake an exam attempt
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get customExamHistoryActionRetake;

  /// Action label to rename an exam attempt
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get customExamHistoryActionRename;

  /// Label for accuracy metric
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get customExamHistoryAccuracy;

  /// Label for correct answers count
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get customExamHistoryCorrect;

  /// Remaining time label for in-progress attempt
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String customExamHistoryTimeLeft(String time);

  /// Start date label for attempt
  ///
  /// In en, this message translates to:
  /// **'Started {date}'**
  String customExamHistoryStarted(String date);

  /// Accessibility label for more options button
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get customExamHistoryMoreOptions;

  /// Accessibility label for custom exam history icon button
  ///
  /// In en, this message translates to:
  /// **'Custom exam history'**
  String get customExamHistoryButtonSemantic;

  /// Section header for in-progress custom exam attempts
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get customExamHistoryGroupInProgress;

  /// Fallback section header for completed custom exam attempts
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get customExamHistoryGroupThisWeek;

  /// Section header for earlier attempts in the current month
  ///
  /// In en, this message translates to:
  /// **'Earlier in {month}'**
  String customExamHistoryGroupEarlierInMonth(String month);

  /// Relative date format for an attempt started today
  ///
  /// In en, this message translates to:
  /// **'today, {time}'**
  String customExamHistoryTodayTime(String time);

  /// Relative date format for an attempt started yesterday
  ///
  /// In en, this message translates to:
  /// **'yesterday, {time}'**
  String customExamHistoryYesterdayTime(String time);

  /// Tab label for viewing the PDF document in a PDF lesson with AI tabs
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get pdfLessonTabDocument;

  /// Initial AI assistant greeting shown in the PDF lesson AI chat tab
  ///
  /// In en, this message translates to:
  /// **'Hello! I\'m your AI study assistant. Ask me anything about this document!'**
  String get pdfAiGreeting;

  /// Subtitle on the initial AI Practice Quiz card for PDF lessons
  ///
  /// In en, this message translates to:
  /// **'Generate multiple-choice questions tailored to this document.'**
  String get pdfMcqPracticeQuizSubtitle;

  /// Empty-state description when no AI practice MCQs are generated for a PDF lesson
  ///
  /// In en, this message translates to:
  /// **'There are no practice MCQs available for this document yet.'**
  String get pdfMcqNoQuestionsDesc;

  /// Tab label for LearnLens AI Chat in lesson viewers
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get lessonTabAiSupport;

  /// Tab label for LearnLens AI Practice Quiz in lesson viewers
  ///
  /// In en, this message translates to:
  /// **'MCQ'**
  String get lessonTabMcq;

  /// No description provided for @reviewTimeAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Time Analytics'**
  String get reviewTimeAnalyticsTitle;

  /// No description provided for @reviewTimeAnalyticsDescription.
  ///
  /// In en, this message translates to:
  /// **'Compare time spent on each question'**
  String get reviewTimeAnalyticsDescription;

  /// No description provided for @reviewTimeAnalyticsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Time analytics are unavailable for this attempt.'**
  String get reviewTimeAnalyticsUnavailable;

  /// No description provided for @reviewYourTime.
  ///
  /// In en, this message translates to:
  /// **'Your time'**
  String get reviewYourTime;

  /// No description provided for @reviewAverageTime.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get reviewAverageTime;

  /// No description provided for @reviewBestTime.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get reviewBestTime;

  /// No description provided for @reviewSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String reviewSeconds(String seconds);

  /// No description provided for @reviewPartiallyCorrect.
  ///
  /// In en, this message translates to:
  /// **'Partially correct'**
  String get reviewPartiallyCorrect;

  /// No description provided for @reviewPendingEvaluation.
  ///
  /// In en, this message translates to:
  /// **'Pending evaluation'**
  String get reviewPendingEvaluation;

  /// No description provided for @reviewPercentageGotCorrect.
  ///
  /// In en, this message translates to:
  /// **'Got correct'**
  String get reviewPercentageGotCorrect;

  /// No description provided for @reviewMinutesSeconds.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m {seconds}s'**
  String reviewMinutesSeconds(String minutes, String seconds);

  /// No description provided for @stepUpAuthTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify it\'s really you'**
  String get stepUpAuthTitle;

  /// No description provided for @stepUpAuthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please re-enter your password to continue with this action.'**
  String get stepUpAuthSubtitle;

  /// No description provided for @stepUpAuthPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get stepUpAuthPasswordHint;

  /// No description provided for @stepUpAuthConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get stepUpAuthConfirm;

  /// No description provided for @stepUpAuthConfirming.
  ///
  /// In en, this message translates to:
  /// **'Confirming...'**
  String get stepUpAuthConfirming;

  /// No description provided for @stepUpAuthIncorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get stepUpAuthIncorrectPassword;

  /// No description provided for @stepUpAuthTryAgainIn.
  ///
  /// In en, this message translates to:
  /// **'Try again in {seconds}s'**
  String stepUpAuthTryAgainIn(int seconds);

  /// No description provided for @stepUpAuthRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} seconds.'**
  String stepUpAuthRateLimited(int seconds);

  /// Notice displayed when the active AI chat conversation reaches its maximum message limit
  ///
  /// In en, this message translates to:
  /// **'Conversation message limit reached. Please start a new conversation.'**
  String get aiChatConversationLimitMessage;

  /// No description provided for @festiveChristmasGreeting.
  ///
  /// In en, this message translates to:
  /// **'Merry Christmas!'**
  String get festiveChristmasGreeting;

  /// No description provided for @festiveChristmasTagline.
  ///
  /// In en, this message translates to:
  /// **'Joy, peace and happy learning.'**
  String get festiveChristmasTagline;

  /// No description provided for @festiveNewYearGreeting.
  ///
  /// In en, this message translates to:
  /// **'Happy New Year!'**
  String get festiveNewYearGreeting;

  /// No description provided for @festiveNewYearTagline.
  ///
  /// In en, this message translates to:
  /// **'New goals. A fresh start.'**
  String get festiveNewYearTagline;

  /// No description provided for @festiveHalloweenGreeting.
  ///
  /// In en, this message translates to:
  /// **'Happy Halloween!'**
  String get festiveHalloweenGreeting;

  /// No description provided for @festiveHalloweenTagline.
  ///
  /// In en, this message translates to:
  /// **'Have a spooky good time.'**
  String get festiveHalloweenTagline;

  /// No description provided for @festiveHoliGreeting.
  ///
  /// In en, this message translates to:
  /// **'Happy Holi!'**
  String get festiveHoliGreeting;

  /// No description provided for @festiveHoliTagline.
  ///
  /// In en, this message translates to:
  /// **'May your days be full of colour.'**
  String get festiveHoliTagline;

  /// No description provided for @festiveDiwaliGreeting.
  ///
  /// In en, this message translates to:
  /// **'Happy Diwali!'**
  String get festiveDiwaliGreeting;

  /// No description provided for @festiveDiwaliTagline.
  ///
  /// In en, this message translates to:
  /// **'Light, joy and prosperity to you.'**
  String get festiveDiwaliTagline;

  /// No description provided for @festiveRepublicDayGreeting.
  ///
  /// In en, this message translates to:
  /// **'Happy Republic Day!'**
  String get festiveRepublicDayGreeting;

  /// No description provided for @festiveRepublicDayTagline.
  ///
  /// In en, this message translates to:
  /// **'Celebrating our Constitution.'**
  String get festiveRepublicDayTagline;

  /// No description provided for @festiveIndependenceDayGreeting.
  ///
  /// In en, this message translates to:
  /// **'Happy Independence Day!'**
  String get festiveIndependenceDayGreeting;

  /// No description provided for @festiveIndependenceDayTagline.
  ///
  /// In en, this message translates to:
  /// **'Celebrating our freedom.'**
  String get festiveIndependenceDayTagline;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ml', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ml':
      return AppLocalizationsMl();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
