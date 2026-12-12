# Proposal

## Why

WhatsApp OTP visibility in the mobile login flow is currently controlled by a hardcoded API host allowlist and a compile-time `SHOW_WHATSAPP_OTP_OPTION` flag in `AppConfig`, and only supports WhatsApp on OTP resend. The backend `InstitutePublicSerializer` now exposes `is_whatsapp_otp_enabled` and `is_initial_whatsapp_otp_enabled` in institute settings, allowing each institute to dynamically control WhatsApp OTP availability for both initial send and resend without app rebuilds.

## What Changes

- Parse `is_whatsapp_otp_enabled` (`bool`, default `false`) and `is_initial_whatsapp_otp_enabled` (`bool`, default `false`) in `InstituteSettings` (`fromJson` and `toJson`).
- Remove the hardcoded host allowlist (`isWhatsAppOtpHost`) and `showWhatsAppOtpOption` gating from `AppConfig` and replace all usages with the backend flags from `InstituteSettings`.
- Update `MobileLoginScreen` so that when `isInitialWhatsappOtpEnabled` is `true`, users see separate **Send via SMS** and **Send via WhatsApp** actions and pass the selected `OtpDeliveryChannel` (`sms` or `whatsapp`) to `generateOtp(...)`; when `false`, preserve the single primary action defaulting to SMS.
- Update `OtpScreen` and `/otp` routing to gate **Resend via SMS** / **Resend via WhatsApp** actions on `isWhatsappOtpEnabled` from `InstituteSettings` (retaining test override support), and reflect the initial delivery channel cleanly on the verification screen.
- Add localized ARB strings (`app_en.arb`, `app_ar.arb`, `app_ml.arb`, `app_ta.arb`) for initial SMS/WhatsApp send actions and channel-specific verification subtitles, regenerate `app_localizations*.dart`, and update/add unit and widget tests for `InstituteSettings`, `AppConfig`, `MobileLoginScreen`, and `OtpScreen`.

## Capabilities

### New Capabilities
<!-- None; all changes extend existing authentication, settings, and login UI capabilities. -->

### Modified Capabilities
- `institute-settings`: Parse and expose `is_whatsapp_otp_enabled` and `is_initial_whatsapp_otp_enabled` boolean settings flags (both defaulting to `false` when absent).
- `auth-api-session`: Support explicit `channel` selection (`sms` or `whatsapp`) during initial OTP generation in addition to resend requests while preserving default SMS behavior when omitted.
- `login-ui`: Gate initial OTP channel selection on `InstituteSettings.isInitialWhatsappOtpEnabled`, gate OTP resend channel options on `InstituteSettings.isWhatsappOtpEnabled` instead of `AppConfig` host/env flags, and surface the active initial delivery channel on the OTP verification screen.

## Impact

- **Core config & models**: `packages/core/lib/data/config/institute_settings.dart`, `packages/core/lib/data/config/app_config.dart`
- **Localization**: `packages/core/lib/l10n/app_*.arb` and generated `packages/core/lib/generated/l10n/app_localizations*.dart`
- **Profile auth UI & navigation**: `packages/profile/lib/screens/mobile_login_screen.dart`, `packages/profile/lib/screens/otp_screen.dart`, `packages/testpress/lib/navigation/routes/auth_routes.dart`
- **Tests**: `packages/core/test/data/config/institute_settings_test.dart`, `packages/core/test/data/config/app_config_test.dart`, `packages/profile/test/screens/mobile_login_screen_test.dart`, `packages/profile/test/screens/otp_screen_test.dart`
