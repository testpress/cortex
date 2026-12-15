# Tasks

## 1. Core Settings (`packages/core`)

- [x] 1.1 Remove unused `isInitialWhatsappOtpEnabled` (`is_initial_whatsapp_otp_enabled`) from `InstituteSettings` in `packages/core/lib/data/config/institute_settings.dart` while keeping `isWhatsappOtpEnabled` (`is_whatsapp_otp_enabled`, default `false`), and verify `packages/core/test/data/config/institute_settings_test.dart` passes.

## 2. Mobile Login & OTP Verification UI (`packages/profile` & `packages/testpress`)

- [x] 2.1 Update `MobileLoginScreen` (`packages/profile/lib/screens/mobile_login_screen.dart`) to remove the SMS/WhatsApp channel buttons and `isInitialWhatsappOtpEnabled` check, show only the single primary `Continue` button, and call `generateOtp(phoneNumber: ..., countryCode: ...)` without passing `channel` (`channel: null`).
- [x] 2.2 Update `OtpScreen` (`packages/profile/lib/screens/otp_screen.dart`) and `/otp` route (`packages/testpress/lib/navigation/routes/auth_routes.dart`) to remove `initialChannel` forwarding, keep `Resend via SMS` / `Resend via WhatsApp` gated on `InstituteSettings.isWhatsappOtpEnabled`, and pass `OtpDeliveryChannel.sms` / `OtpDeliveryChannel.whatsapp` on resend.

## 3. Tests & Verification

- [x] 3.1 Update `packages/profile/test/screens/mobile_login_screen_test.dart` and `packages/profile/test/screens/otp_screen_test.dart` to verify `MobileLoginScreen` shows only the single primary button and calls `generateOtp` with `channel == null` regardless of `isWhatsappOtpEnabled`, and `OtpScreen` shows/hides `Resend via SMS` and `Resend via WhatsApp` based on `isWhatsappOtpEnabled`.
- [ ] 3.2 Run `flutter test` on affected tests in `packages/core` and `packages/profile` and `flutter analyze` across `packages/core`, `packages/profile`, and `packages/testpress`, confirming all pass.

## Workflow follow-up

- Archive the change with `openspec-archive-change` after implementation and verification are complete.
