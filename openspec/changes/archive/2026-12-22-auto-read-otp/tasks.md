## 1. Core Service & Widget

- [x] 1.1 Create `OtpAutoReadService` (wrapping `SmartAuth.instance.getSmsWithUserConsentApi` and `removeUserConsentApiListener` with Android platform guard, silent error handling, and test overrides) and `otpAutoReadServiceProvider` in `packages/core/lib/services/otp_auto_read_service.dart`
- [x] 1.2 Export `otp_auto_read_service.dart` from `packages/core/lib/core.dart`
- [x] 1.3 Add optional `autofillHints` parameter to `AppOtpInput` in `packages/core/lib/widgets/app_otp_input.dart`

## 2. OTP Screen Integration

- [x] 2.1 Update `OtpScreen` in `packages/profile/lib/screens/otp_screen.dart` to listen for incoming OTP on init and SMS resend, apply the code when incomplete and not busy, dispose the listener in `dispose()`, and pass `autofillHints: const [AutofillHints.oneTimeCode]` to `AppOtpInput`

## 3. Verification & Tests

- [x] 3.1 Add unit tests for `OtpAutoReadService` in `packages/core/test/services/otp_auto_read_service_test.dart`
- [x] 3.2 Add widget tests for `OtpScreen` auto-read OTP behavior and `autofillHints` in `packages/profile/test/screens/otp_screen_test.dart`
- [x] 3.3 Run `flutter analyze` and `flutter test` on `packages/core` and `packages/profile`
