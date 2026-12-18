## ADDED Requirements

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
