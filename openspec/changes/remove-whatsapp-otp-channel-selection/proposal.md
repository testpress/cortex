# Proposal

## Why

The backend (`testpress_python` PR #13475) now ignores `channel` on `POST /api/v2.5/auth/generate-otp/` and decides SMS vs SMS+WhatsApp delivery entirely server-side for both initial login and resend, and `GET /api/v2.3/settings/` no longer returns `is_whatsapp_otp_enabled` or `is_initial_whatsapp_otp_enabled`. Cortex should remove all client-side WhatsApp/SMS OTP channel selection UI, settings flags, and unused `channel` parameters.

## What Changes

- Remove `isWhatsappOtpEnabled` and `isInitialWhatsappOtpEnabled` from `InstituteSettings` (`packages/core/lib/data/config/institute_settings.dart`).
- Remove `OtpDeliveryChannel` (`packages/core/lib/data/auth/types/otp_delivery_channel.dart`) and the `channel` parameter from `AuthApiService.generateOtp`, `AuthRepository.generateOtp`, and `Auth.generateOtp`.
- Update `MobileLoginScreen` (`packages/profile/lib/screens/mobile_login_screen.dart`) to always show the single **Continue** button calling `generateOtp(...)` without `channel` and navigating to `/otp` without `'channel'` in `extra`.
- Update `OtpScreen` (`packages/profile/lib/screens/otp_screen.dart`) and `/otp` route (`packages/testpress/lib/navigation/routes/auth_routes.dart`) to remove `initialChannel`, `_activeChannel` subtitle switching, and the two-button `Resend via SMS` / `Resend via WhatsApp` branch — always rendering the single `Resend` action with SMS auto-listen enabled.
- Remove unused OTP channel localization strings from `app_{en,ar,ml,ta}.arb` and regenerate `app_localizations*.dart`.
- Update unit, mock, and widget tests (`institute_settings_test.dart`, `auth_api_service_test.dart`, `*.mocks.dart`, `mobile_login_screen_test.dart`, `otp_screen_test.dart`).

## Capabilities

### New Capabilities
<!-- None; this removes client-side channel selection from existing capabilities. -->

### Modified Capabilities
- `institute-settings`: Remove `is_whatsapp_otp_enabled` and `is_initial_whatsapp_otp_enabled` from `InstituteSettings`.
- `auth-api-session`: Remove the `channel` parameter and `OtpDeliveryChannel` from `generateOtp` across auth API, repository, and provider layers.
- `login-ui`: Remove initial and resend WhatsApp/SMS OTP channel selection UI from `MobileLoginScreen` and `OtpScreen`, keeping single-button initial login and single-button resend.

## Impact

- **Core**: `packages/core/lib/data/config/institute_settings.dart`, `packages/core/lib/data/auth/types/otp_delivery_channel.dart`, `packages/core/lib/data/auth/auth_api_service.dart`, `packages/core/lib/data/auth/auth_repository.dart`, `packages/core/lib/data/auth/auth_provider.dart`, `packages/core/lib/data/data.dart`, `packages/core/lib/l10n/app_*.arb`, `packages/core/lib/generated/l10n/app_localizations*.dart`
- **Profile & Routing**: `packages/profile/lib/screens/mobile_login_screen.dart`, `packages/profile/lib/screens/otp_screen.dart`, `packages/testpress/lib/navigation/routes/auth_routes.dart`
- **Tests**: `packages/core/test/data/config/institute_settings_test.dart`, `packages/core/test/data/auth/auth_api_service_test.dart`, `packages/core/test/**/*.mocks.dart`, `packages/profile/test/screens/mobile_login_screen_test.dart`, `packages/profile/test/screens/otp_screen_test.dart`
