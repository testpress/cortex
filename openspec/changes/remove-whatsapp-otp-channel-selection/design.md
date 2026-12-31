# Design

## Context

`testpress_python` PR #13475 removes `is_whatsapp_otp_enabled` / `is_initial_whatsapp_otp_enabled` from `/api/v2.3/settings/` and makes `POST /api/v2.5/auth/generate-otp/` decide SMS vs SMS+WhatsApp delivery purely on the backend for both initial send and resend. See `proposal.md` and `specs/` for motivation and behavioral contracts.

## Goals / Non-Goals

**Goals:**
- Remove all WhatsApp/SMS channel picker UI from `MobileLoginScreen` and `OtpScreen`.
- Remove `isWhatsappOtpEnabled` and `isInitialWhatsappOtpEnabled` from `InstituteSettings`.
- Remove `OtpDeliveryChannel` and the `channel` parameter from `AuthApiService.generateOtp`, `AuthRepository.generateOtp`, `Auth.generateOtp`, and `/otp` route extras.
- Remove now-unused OTP channel ARB strings and regenerate `app_localizations*.dart`.

**Non-Goals:**
- Removing `loginOtpVerifySubtitle` or `loginResendSuccess` (used by the single-button OTP verification and resend flow).
- Changing `OtpAutoReadService` behavior on `OtpScreen` (SMS auto-listen stays active on init and resend).

## Decisions

### 1. Remove `OtpDeliveryChannel` and `channel` parameter end-to-end
`OtpDeliveryChannel` in `packages/core/lib/data/auth/types/otp_delivery_channel.dart` is only used for the `channel` parameter of `generateOtp` and UI channel selection. Removing the enum, its export in `data.dart`, and the `channel` parameter from `AuthApiService`, `AuthRepository`, and `Auth` keeps the API surface clean and matches the backend contract.

### 2. Single `Resend` feedback message on `OtpScreen`
Use the existing `l10n.loginResendSuccess` (`"Code Resent Successfully!"`) on `OtpScreen` resend success instead of channel-specific `loginResendSmsSuccess` / `loginResendWhatsAppSuccess`, and always trigger `unawaited(_listenForOtp())` after resend.

### 3. Clean up unused ARB keys
Remove `loginSendViaSms`, `loginSendViaWhatsApp`, `loginResendViaSms`, `loginResendViaWhatsApp`, `loginResendSmsSuccess`, `loginResendWhatsAppSuccess`, and `loginOtpVerifyWhatsAppSubtitle` from `app_{en,ar,ml,ta}.arb` (after verifying no other callers exist) and run `flutter gen-l10n`.

## Risks / Trade-offs

- **Mockito generated mocks**: Removing `channel` from `AuthApiService.generateOtp`, `AuthRepository.generateOtp`, and `Auth.generateOtp` requires updating `auth_provider_test.mocks.dart`, `auth_repository_test.mocks.dart`, and `user_provider_test.mocks.dart` so all core tests/analyzers compile cleanly.
