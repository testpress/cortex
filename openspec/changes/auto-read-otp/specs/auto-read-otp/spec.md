# auto-read-otp

## Purpose
Define requirements for automatic SMS OTP detection on Android and OS keyboard OTP autofill hints.

## Requirements

### Requirement: Android SMS OTP auto-read service
The `core` package SHALL provide `OtpAutoReadService` and `otpAutoReadServiceProvider` to listen for an incoming SMS OTP on Android via `smart_auth`'s SMS User Consent API (`getSmsWithUserConsentApi`) and extract a matching numeric OTP code.

#### Scenario: Successful OTP extraction on Android
- **WHEN** `listenForOtp(length: 4)` is called on Android and the SMS User Consent API returns a 4-digit code
- **THEN** the service SHALL return that 4-digit code string.

#### Scenario: User dismisses consent or timeout/error occurs
- **WHEN** the user denies/dismisses the SMS consent prompt, the listener times out, or an exception is thrown
- **THEN** `listenForOtp` SHALL catch the failure and return `null` without throwing.

#### Scenario: Non-Android platform guard
- **WHEN** `listenForOtp` is called on a non-Android platform (iOS, web, desktop)
- **THEN** it SHALL return `null` immediately without invoking `SmartAuth`.

#### Scenario: Listener cleanup
- **WHEN** `disposeListener()` is called on Android
- **THEN** the service SHALL invoke `removeUserConsentApiListener()` and swallow any platform errors silently.

### Requirement: AppOtpInput autofill hints support
`AppOtpInput` SHALL accept an optional `autofillHints` parameter and forward it to its underlying `TextField`.

#### Scenario: Forwarding oneTimeCode autofill hint
- **WHEN** `AppOtpInput` is constructed with `autofillHints: const [AutofillHints.oneTimeCode]`
- **THEN** its internal `TextField` SHALL be configured with `AutofillHints.oneTimeCode`.
