# Tasks

## 1. Core Settings, Auth API, and Localization Cleanup (`packages/core`)

- [x] 1.1 Remove `isWhatsappOtpEnabled` and `isInitialWhatsappOtpEnabled` from `InstituteSettings` (`packages/core/lib/data/config/institute_settings.dart`) and update `packages/core/test/data/config/institute_settings_test.dart`.
- [x] 1.2 Remove `OtpDeliveryChannel` (`packages/core/lib/data/auth/types/otp_delivery_channel.dart`, `packages/core/lib/data/data.dart`) and the `channel` parameter from `AuthApiService.generateOtp`, `AuthRepository.generateOtp`, and `Auth.generateOtp`, add `bool isResend = false` (`'is_resend': true` when `true`), and update `auth_api_service_test.dart` and `*.mocks.dart`.
- [x] 1.3 Remove unused OTP channel ARB keys (`loginSendViaSms`, `loginSendViaWhatsApp`, `loginResendViaSms`, `loginResendViaWhatsApp`, `loginResendSmsSuccess`, `loginResendWhatsAppSuccess`, `loginOtpVerifyWhatsAppSubtitle`) from `app_{en,ar,ml,ta}.arb` and run `flutter gen-l10n` in `packages/core`.

## 2. Mobile Login, OTP Screen, and Routing (`packages/profile` & `packages/testpress`)

- [x] 2.1 Update `MobileLoginScreen` (`packages/profile/lib/screens/mobile_login_screen.dart`) to always show the single `Continue` button, call `generateOtp` without `channel`, and navigate to `/otp` without `'channel'`.
- [x] 2.2 Update `OtpScreen` (`packages/profile/lib/screens/otp_screen.dart`) and `/otp` route (`packages/testpress/lib/navigation/routes/auth_routes.dart`) to remove `initialChannel`, `_activeChannel`, and the two-button resend branch, always rendering the single `Resend` button calling `generateOtp(..., isResend: true)` with `loginResendSuccess` and SMS auto-listen.

## 3. Tests & Verification

- [x] 3.1 Update `packages/profile/test/screens/mobile_login_screen_test.dart` and `packages/profile/test/screens/otp_screen_test.dart` to verify single-button initial login (`isResend == false`) and single-button resend (`isResend: true`) without channel selection.
- [ ] 3.2 Run `flutter analyze` across `packages/core`, `packages/profile`, and `packages/testpress` (and `flutter test` where supported on host), confirming all checks pass.

## Workflow follow-up

- Archive the change with `openspec-archive-change` after implementation and verification are complete.
