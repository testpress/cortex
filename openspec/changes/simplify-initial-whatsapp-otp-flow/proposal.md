# Proposal

## Why

The backend (`testpress_python` PR #13416) now handles dual-channel delivery automatically when `channel` is omitted from `POST /api/v2.5/auth/generate-otp/`: if the institute's `whatsapp_otp_delivery_mode` is `INITIAL_AND_RESEND`, it sends the initial OTP via both SMS and WhatsApp; otherwise it sends via SMS only. As a result, Cortex no longer needs a client-side SMS/WhatsApp channel picker or `is_initial_whatsapp_otp_enabled` on the initial login screen.

## What Changes

- Remove the SMS/WhatsApp channel picker buttons and `isInitialWhatsappOtpEnabled` gating from `MobileLoginScreen` (`packages/profile/lib/screens/mobile_login_screen.dart`), keeping only the single primary continue action and calling `generateOtp(...)` without `channel` (`channel: null`).
- Simplify `InstituteSettings` (`packages/core/lib/data/config/institute_settings.dart`) to expose `isWhatsappOtpEnabled` (`is_whatsapp_otp_enabled`, default `false`) for resend gating, removing the unused `isInitialWhatsappOtpEnabled` (`is_initial_whatsapp_otp_enabled`) field.
- Keep `OtpScreen` (`packages/profile/lib/screens/otp_screen.dart`) gating `Resend via SMS` / `Resend via WhatsApp` on `InstituteSettings.isWhatsappOtpEnabled` and passing `OtpDeliveryChannel.sms` or `OtpDeliveryChannel.whatsapp` on resend, while removing initial-channel forwarding from `/otp` route extras.
- Update unit and widget tests (`institute_settings_test.dart`, `mobile_login_screen_test.dart`, `otp_screen_test.dart`) to verify the single-button `MobileLoginScreen` (`channel == null`) and `isWhatsappOtpEnabled` resend gating on `OtpScreen`.

## Capabilities

### New Capabilities
<!-- None; this simplifies existing login, auth API, and institute settings capabilities. -->

### Modified Capabilities
- `institute-settings`: Retain `is_whatsapp_otp_enabled` (`bool`, default `false`) and remove `is_initial_whatsapp_otp_enabled`.
- `auth-api-session`: Initial OTP generation always omits `channel` so the backend determines SMS vs SMS+WhatsApp delivery; explicit `channel` (`sms` or `whatsapp`) is used for resend requests.
- `login-ui`: Remove initial OTP channel selection from `MobileLoginScreen` while preserving backend-driven `isWhatsappOtpEnabled` resend channel actions on `OtpScreen`.

## Impact

- **Core**: `packages/core/lib/data/config/institute_settings.dart`, `packages/core/test/data/config/institute_settings_test.dart`
- **Profile & Routing**: `packages/profile/lib/screens/mobile_login_screen.dart`, `packages/profile/lib/screens/otp_screen.dart`, `packages/testpress/lib/navigation/routes/auth_routes.dart`
- **Tests**: `packages/profile/test/screens/mobile_login_screen_test.dart`, `packages/profile/test/screens/otp_screen_test.dart`
