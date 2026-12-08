## Why

Users on the OTP verification screen currently have to switch to their SMS app or notification shade, memorize the 4-digit OTP, and type it manually. Adding automatic SMS OTP reading on Android (via Google's SMS User Consent API) and OS keyboard OTP autofill hints (`AutofillHints.oneTimeCode`) on iOS/Android reduces friction and speeds up login completion.

## What Changes

- Add an `OtpAutoReadService` (wrapping `SmartAuth.instance.getSmsWithUserConsentApi` and `removeUserConsentApiListener`) and its Riverpod provider in `packages/core`, keeping `OtpScreen` decoupled from `smart_auth` and easy to unit/widget test.
- Support optional `autofillHints` on `AppOtpInput` in `packages/core` so `OtpScreen` can configure `AutofillHints.oneTimeCode` for iOS/Android keyboard OTP suggestions.
- Update `OtpScreen` in `packages/profile` to start listening for an incoming SMS OTP on initialization (and when resending OTP via SMS), populate `_otpController` if the user hasn't already completed manual entry, clean up the listener on `dispose()`, and fail silently on dismissal/error/non-Android platforms.
- Add unit and widget tests covering OTP code extraction, Android platform gating, listener cleanup, silent dismissal/error handling, `autofillHints` configuration, and `OtpScreen` auto-fill + auto-verify behavior.

## Capabilities

### New Capabilities
- `auto-read-otp`: Automatic incoming SMS OTP detection on Android via SMS User Consent API and OS keyboard OTP autofill support.

### Modified Capabilities
- `login-ui`: OTP verification screen listens for incoming SMS OTPs on Android, pre-fills the OTP input (which triggers verification on completion), and configures `AutofillHints.oneTimeCode`.

## Impact

- `packages/core/lib/services/otp_auto_read_service.dart`: New service and `otpAutoReadServiceProvider`.
- `packages/core/lib/core.dart`: Exports `otp_auto_read_service.dart`.
- `packages/core/lib/widgets/app_otp_input.dart`: Adds optional `autofillHints` parameter forwarded to the underlying `TextField`.
- `packages/profile/lib/screens/otp_screen.dart`: Integrates `otpAutoReadServiceProvider` lifecycle and `AutofillHints.oneTimeCode`.
- `packages/core/test/` and `packages/profile/test/`: New unit and widget tests.
