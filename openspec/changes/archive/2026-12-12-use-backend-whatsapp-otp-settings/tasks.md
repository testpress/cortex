# Tasks

## 1. Settings Model & Config Cleanup (`packages/core`)

- [x] 1.1 Add `isWhatsappOtpEnabled` and `isInitialWhatsappOtpEnabled` (both `bool`, defaulting to `false`) to `InstituteSettings` in `packages/core/lib/data/config/institute_settings.dart` (`fromJson` and `toJson`), and verify unit tests in `packages/core/test/data/config/institute_settings_test.dart` pass for `true`, `false`, and omitted keys.
- [x] 1.2 Remove `showWhatsAppOtpOption`, `isWhatsAppOtpHost`, and `_showWhatsAppOtpOptionFromEnvironment` from `packages/core/lib/data/config/app_config.dart`, update or clean up `packages/core/test/data/config/app_config_test.dart`, and verify `packages/core` tests and `flutter analyze` pass with zero references to the removed `AppConfig` members.

## 2. Localization (`packages/core`)

- [x] 2.1 Add `loginSendViaSms`, `loginSendViaWhatsApp`, and `loginOtpVerifyWhatsAppSubtitle` to `packages/core/lib/l10n/app_en.arb`, `app_ar.arb`, `app_ml.arb`, and `app_ta.arb`, run `flutter gen-l10n` in `packages/core`, and verify `app_localizations*.dart` compiles cleanly.

## 3. Mobile Login & OTP Verification UI (`packages/profile` & `packages/testpress`)

- [x] 3.1 Update `MobileLoginScreen` (`packages/profile/lib/screens/mobile_login_screen.dart`) to read `instituteSettingsProvider` for `isInitialWhatsappOtpEnabled`, show `Send via SMS` (`OtpDeliveryChannel.sms`) and `Send via WhatsApp` (`OtpDeliveryChannel.whatsapp`) buttons when `true`, preserve the single primary SMS-default button when `false`, pass the selected channel to `generateOtp(...)` and `/otp` route extras, and verify widget tests in `packages/profile/test/screens/mobile_login_screen_test.dart` pass.
- [x] 3.2 Update `/otp` route (`packages/testpress/lib/navigation/routes/auth_routes.dart`) and `OtpScreen` (`packages/profile/lib/screens/otp_screen.dart`) to accept the initial `OtpDeliveryChannel`, gate `Resend via SMS` / `Resend via WhatsApp` on `instituteSettingsProvider?.isWhatsappOtpEnabled ?? false` (keeping `showWhatsAppOtpOptionOverride` for tests), reflect the active channel cleanly in the verification subtitle, and verify widget tests in `packages/profile/test/screens/otp_screen_test.dart` pass across all three flag combinations (`false/false`, `true/false`, `true/true`).

## 4. Verification

- [x] 4.1 Run `flutter test` on affected tests in `packages/core`, `packages/profile`, and `packages/testpress`, plus `flutter analyze` across modified packages, and confirm all checks pass.

## Workflow follow-up

- Archive the change with `openspec-archive-change` after implementation and verification are complete.
