# login-ui

## Purpose
Define requirements for the login user interface, supporting password and OTP authentication modes with interactive feedback and localization.
## Requirements
### Requirement: Login screen architectural location
The Login Screen SHALL be implemented within the `profile` package as part of the unified user identity and session management domain.

#### Scenario: Verification of package structure
- **WHEN** the login screen is implemented
- **THEN** its source file SHALL reside in `packages/profile/lib/screens/login_screen.dart`
- **AND** it SHALL be exported from the `profile` package library.

### Requirement: Login screen layout
The system SHALL provide a centered, card-style login layout supporting Password and OTP modes, with fields and buttons configured by the institute settings.

#### Scenario: Displaying multiple login options
- **WHEN** the `instituteSettings` configure two or more active login methods
- **THEN** the login options screen SHALL display only the buttons for the currently active methods
- **AND** it SHALL conditionally evaluate `googleLoginEnabled` alongside `socialLogin`.

#### Scenario: Auto-routing for a single login option
- **WHEN** the `instituteSettings` configure exactly one active login method
- **THEN** the system SHALL skip the login options screen
- **AND** automatically route the user directly to the respective authentication screen (e.g., `/password-login`).

#### Scenario: Disabling forgot password
- **WHEN** the institute settings have `disableForgotPassword` set to true
- **THEN** the login screen SHALL hide the forgot password link

#### Scenario: Controlling signup visibility
- **WHEN** the institute settings have `allowSignup` set to false
- **THEN** the login screen SHALL hide the sign up link/button

### Requirement: Authentication mode switching
The system SHALL allow users to toggle between "Password" and "OTP" login methods.

#### Scenario: Switching to OTP mode
- **WHEN** the user selects the "OTP" tab/button
- **THEN** the system SHALL replace the credential fields with Country Code, Phone Number, and an optional Email field.

### Requirement: Interactive form feedback
The system SHALL display visual feedback for user interactions, including loading indicators and error messages.

#### Scenario: Displaying busy state
- **WHEN** a login or OTP intent is triggered
- **THEN** the system SHALL disable input fields and show a loading indicator on the primary button.

### Requirement: Localized UI copy
All user-facing text in the login flow SHALL be localized.

#### Scenario: Displaying default localized labels
- **WHEN** the app locale is set to English
- **THEN** the system SHALL display default labels from the localization bundle

### Requirement: API-backed login screen actions
The login UI SHALL execute auth actions via auth provider/repository instead of direct mock client calls. After obtaining an auth token, the login flow MUST wait for parallel login verification before navigating to Home.

#### Scenario: Password flow wiring — success
- **WHEN** user submits valid username and password in the password login screen
- **THEN** the screen SHALL call `authProvider.notifier.loginWithPassword(...)`
- **AND** on success it SHALL navigate to `/home`

#### Scenario: Password flow wiring — parallel login restriction
- **WHEN** user submits valid username and password in the password login screen
- **AND** a `ParallelLoginException` is thrown
- **THEN** the screen SHALL navigate to `LoginActivityScreen`
- **AND** SHALL display the message "Parallel login is restricted. Logout of other devices to continue."

#### Scenario: Mobile OTP flow wiring
- **WHEN** user submits phone details in the mobile login screen
- **THEN** the screen SHALL call the auth provider OTP generation action
- **AND** on success it SHALL navigate to the OTP screen

#### Scenario: OTP verification wiring — success
- **WHEN** user submits OTP in the OTP screen
- **THEN** the screen SHALL call `authProvider.notifier.verifyOtp(...)`
- **AND** on success it SHALL navigate to `/home`

#### Scenario: OTP verification wiring — parallel login restriction
- **WHEN** user submits OTP in the OTP screen
- **AND** a `ParallelLoginException` is thrown
- **THEN** the screen SHALL navigate to `LoginActivityScreen`
- **AND** SHALL display the message "Parallel login is restricted. Logout of other devices to continue."

#### Scenario: Error and loading behavior
- **WHEN** auth action fails or is running
- **THEN** existing loading indicators and error message surfaces SHALL remain functional

### Requirement: Dynamic Branding Integration
The system SHALL display the organization's dynamic branding (e.g., logo or text-based institute name) at the top of the authentication screens, utilizing `instituteSettingsProvider`, while removing the legacy carousel UI.

#### Scenario: App loads login screen
- **WHEN** the user navigates to any authentication screen
- **THEN** they see the correctly formatted logo or institute name at the top center of the screen, styled according to the new design system.

### Requirement: Email and Password Input
The system SHALL provide input fields for the user's email address and password on the Login screen, matching the Figma design system.

#### Scenario: User enters credentials
- **WHEN** the user navigates to the Login screen
- **THEN** they see standard text fields for "Email" and "Password" with appropriate typography and styling.

### Requirement: 4-Digit OTP Verification
The system SHALL provide an OTP verification screen with exactly 4 input boxes for code entry, overriding the Figma's 6-digit design.

#### Scenario: User enters OTP
- **WHEN** the user is prompted to verify their mobile number or email
- **THEN** they see a screen with exactly 4 boxed inputs for the code, a "Resend" countdown, and a primary "Verify" button.

### Requirement: Dynamic Login Options
The system SHALL dynamically render the allowed login options (e.g., Email, Mobile, Google) using the new button styles.

#### Scenario: User sees login options
- **WHEN** the user lands on the primary authentication screen
- **THEN** the system displays only the options enabled in `instituteSettingsProvider` styled as per the new Figma design.

### Requirement: Signup screen form fields
The Signup screen SHALL collect exactly the fields required by the registration API: Username, Email, Phone (with Country Code), and Password.

#### Scenario: Rendering the signup form
- **WHEN** the user views the Signup screen
- **THEN** the system SHALL display fields for Username, Email, Phone, and Password
- **AND** the system SHALL NOT display a Date of Birth field
- **AND** the Country Code field SHALL capture the ISO Alpha-2 string and default to "IN"

### Requirement: Google login flow wiring
The login UI SHALL execute Google auth actions via auth provider when the Google button is tapped. After obtaining an auth token, the login flow MUST wait for parallel login verification before navigating to Home.

#### Scenario: Google flow wiring — success
- **WHEN** user taps the "Continue with Google" button
- **THEN** the screen SHALL call `authProvider.notifier.loginWithGoogle()`
- **AND** on success it SHALL navigate to `/home`

#### Scenario: Google flow wiring — parallel login restriction
- **WHEN** user taps the "Continue with Google" button
- **AND** a `ParallelLoginException` is thrown
- **THEN** the screen SHALL navigate to `LoginActivityScreen`
- **AND** SHALL display the message "Parallel login is restricted. Logout of other devices to continue."

#### Scenario: Google flow error behavior
- **WHEN** Google auth action fails
- **THEN** the screen SHALL display the error message using the existing `_errorMessage` surface.

### Requirement: Mobile login phone number hint and autofill
`MobileLoginScreen` SHALL automatically offer device phone number selection on Android via `PhoneNumberHintService` and configure `autofillHints` on the phone number input field for OS keyboard suggestions.

#### Scenario: Pre-filling mobile login fields from phone hint
- **WHEN** the user opens `MobileLoginScreen` on Android and selects a phone number from the system hint dialog
- **THEN** the country code and phone number controllers SHALL be updated before the user taps Continue
- **AND** tapping Continue SHALL proceed with the pre-filled values

### Requirement: Initial OTP channel selection
The mobile login screen SHALL expose initial OTP channel selection according to `InstituteSettings.isInitialWhatsappOtpEnabled`, pass the selected delivery channel to OTP generation, and forward the selected channel to the OTP verification screen.

#### Scenario: Display SMS and WhatsApp send actions when initial WhatsApp OTP is enabled
- **WHEN** `InstituteSettings.isInitialWhatsappOtpEnabled` is `true`
- **THEN** the mobile login screen SHALL display separate localized actions to send the OTP via SMS and via WhatsApp instead of the single continue button

#### Scenario: Send initial OTP via selected channel
- **WHEN** `InstituteSettings.isInitialWhatsappOtpEnabled` is `true`
- **AND** the user taps "Send via SMS" or "Send via WhatsApp" with a valid phone number and country code
- **THEN** the mobile login screen SHALL invoke OTP generation with `OtpDeliveryChannel.sms` or `OtpDeliveryChannel.whatsapp` respectively
- **AND** upon success SHALL navigate to `/otp` passing the selected initial channel

#### Scenario: Keep single SMS-default action when initial WhatsApp OTP is disabled
- **WHEN** `InstituteSettings.isInitialWhatsappOtpEnabled` is `false` (or settings are unavailable)
- **THEN** the mobile login screen SHALL display the single primary continue action
- **AND** submitting SHALL invoke OTP generation defaulting to SMS (without requiring WhatsApp selection)

### Requirement: Backend-driven OTP resend channel actions
The OTP verification screen SHALL expose resend actions according to `InstituteSettings.isWhatsappOtpEnabled` (with optional test overrides), reflect the active initial delivery channel cleanly, label each delivery channel clearly, and provide accessible interaction targets.

#### Scenario: Display OTP resend channel actions when backend flag is enabled
- **WHEN** `InstituteSettings.isWhatsappOtpEnabled` is `true`
- **AND** the OTP resend countdown has expired
- **THEN** the OTP verification screen SHALL offer separate localized actions to resend the code through SMS and WhatsApp

#### Scenario: Keep SMS-only resend when backend flag is disabled
- **WHEN** `InstituteSettings.isWhatsappOtpEnabled` is `false` (or settings are unavailable)
- **AND** the OTP resend countdown has expired
- **THEN** the OTP verification screen SHALL retain its existing SMS resend action
- **AND** the resend action SHALL have a semantic label and a hit target at least 48dp high and wide

#### Scenario: Keep the existing SMS-only resend layout
- **WHEN** SMS-only resend is shown
- **THEN** the prompt and resend action SHALL remain in the existing inline layout

#### Scenario: Reflect initial WhatsApp delivery channel on verification screen
- **WHEN** the user navigates to the OTP verification screen after sending the initial OTP via WhatsApp
- **THEN** the verification screen SHALL reflect that the code was sent via WhatsApp (such as via a localized WhatsApp verification subtitle)
- **AND** when the initial OTP was sent via SMS or no channel was passed, it SHALL display the standard/SMS verification subtitle

#### Scenario: Resend countdown and busy feedback
- **WHEN** either channel-specific resend action is available
- **THEN** both actions SHALL respect the existing resend countdown and busy state
- **AND** successful resend feedback SHALL identify the selected delivery channel

### Requirement: Automatic OTP detection and autofill on OTP screen
`OtpScreen` SHALL listen for incoming SMS OTPs on initialization (and after resending via SMS), pre-fill the OTP input if not already completed manually, clean up the listener on dispose, and configure `AutofillHints.oneTimeCode` on `AppOtpInput`.

#### Scenario: Auto-filling and verifying received OTP
- **WHEN** `OtpScreen` initializes and `OtpAutoReadService.listenForOtp` resolves with `'4321'` while the OTP input is incomplete and not busy
- **THEN** `_otpController.text` SHALL be updated to `'4321'` and trigger verification.

#### Scenario: Preserving manual OTP entry
- **WHEN** the user has already entered 4 digits manually before `listenForOtp` resolves
- **THEN** `OtpScreen` SHALL NOT overwrite `_otpController.text`.

#### Scenario: Silent fallback on dismissal or non-Android
- **WHEN** `listenForOtp` returns `null`
- **THEN** `OtpScreen` SHALL remain editable and display no error message.

#### Scenario: Restarting listener on SMS resend
- **WHEN** the user successfully resends the OTP via SMS
- **THEN** `OtpScreen` SHALL start listening for the new incoming OTP.

### Requirement: Responsive login background image resolution
`AppConfig` SHALL provide generic config-driven properties (`loginBackgroundMobilePath`, `loginBackgroundTabletPortraitPath`, `loginBackgroundTabletLandscapePath`, and `hideLoginBrandingOnBackground`) backed by compile-time environment defines and `loginBackgroundImagePath({required bool isTablet, required bool isLandscape})` to select the matching variant by form factor and orientation, returning `''` when unset so login backgrounds remain strictly opt-in.

#### Scenario: Selecting configured responsive backgrounds by form factor and orientation
- **WHEN** `LOGIN_BACKGROUND_MOBILE_PATH`, `LOGIN_BACKGROUND_TABLET_PORTRAIT_PATH`, and `LOGIN_BACKGROUND_TABLET_LANDSCAPE_PATH` are configured (such as in `config/elearn_brilliantpala.json`)
- **THEN** `loginBackgroundImagePath(isTablet: false, isLandscape: false)` MUST return the configured mobile path
- **AND** `loginBackgroundImagePath(isTablet: true, isLandscape: false)` MUST return the configured tablet portrait path
- **AND** `loginBackgroundImagePath(isTablet: true, isLandscape: true)` MUST return the configured tablet landscape path

#### Scenario: Returning empty path when responsive background paths are unset
- **WHEN** `loginBackgroundMobilePath`, `loginBackgroundTabletPortraitPath`, and `loginBackgroundTabletLandscapePath` are empty
- **THEN** `loginBackgroundImagePath(...)` MUST return `''`

### Requirement: Custom background and readable foreground on login screens
`LoginScreen` and `MobileLoginScreen` SHALL render the resolved login background image when present in the asset bundle, apply readable foreground card contrast and scrim styling, omit duplicate `LoginBranding` when `AppConfig.hideLoginBrandingOnBackground` is `true` and background branding applies, and fall back to the solid `design.colors.surface` background with `LoginBranding` when no background asset is available.

#### Scenario: Rendering branded login screen with background asset
- **WHEN** `AppConfig.hideLoginBrandingOnBackground` is `true` and the responsive background asset loads from the asset bundle
- **THEN** `LoginScreen` and `MobileLoginScreen` MUST display that `Image.asset` behind the scrollable login card
- **AND** MUST omit the duplicate `LoginBranding` widget above the card

#### Scenario: Falling back when no login background asset exists
- **WHEN** the resolved login background asset is not present in the asset bundle
- **THEN** `LoginScreen` and `MobileLoginScreen` MUST render on `design.colors.surface` with `LoginBranding` visible

