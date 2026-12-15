# Design

## Context

In `testpress_python` PR #13416, `POST /api/v2.5/auth/generate-otp/` automatically sends the initial OTP via both SMS and WhatsApp when `channel` is omitted and the institute's `whatsapp_otp_delivery_mode` is `INITIAL_AND_RESEND` (or via SMS only otherwise). Explicit `channel` (`sms` or `whatsapp`) is only needed when the user chooses a specific resend channel on `OtpScreen`. See `proposal.md` for motivation and `specs/` for behavioral contracts.

## Goals / Non-Goals

**Goals:**
- Simplify `MobileLoginScreen` back to a single primary submit button (`l10n.loginContinue`) that calls `generateOtp(phoneNumber: ..., countryCode: ...)` with `channel: null`.
- Keep `OtpScreen` resend gating driven by `InstituteSettings.isWhatsappOtpEnabled` (`is_whatsapp_otp_enabled`, default `false`) and passing `OtpDeliveryChannel.sms` / `OtpDeliveryChannel.whatsapp` on resend.
- Remove unused `isInitialWhatsappOtpEnabled` from `InstituteSettings` and unused initial-channel forwarding from `/otp`.

**Non-Goals:**
- Changing `AuthApiService.generateOtp` (it already omits `channel` when `channel == null` and includes `'channel': channel.name` when non-null).
- Keeping unused `AppConfig` host allowlists.

## Decisions

### 1. Remove `isInitialWhatsappOtpEnabled` from `InstituteSettings`
Only `isWhatsappOtpEnabled` (`is_whatsapp_otp_enabled`, default `false`) is needed in `InstituteSettings` (`fromJson` and `toJson`). Older cached JSON or backend payloads containing `is_initial_whatsapp_otp_enabled` are safely ignored by `fromJson`.

### 2. Single-Button `MobileLoginScreen`
Remove `isInitialWhatsappOtpEnabled` watch, `Send via SMS` / `Send via WhatsApp` buttons, and `channel` parameter from `_handleContinueToOtp()`. Call `generateOtp(phoneNumber: phoneNumber, countryCode: countryCode)` (`channel` omitted / `null`) and navigate to `/otp` with `{'phoneNumber': phoneNumber, 'countryCode': countryCode.trim()}`.

### 3. `OtpScreen` and `/otp` Route
`OtpScreen` gates `Resend via SMS` / `Resend via WhatsApp` on `ref.watch(instituteSettingsProvider)?.isWhatsappOtpEnabled ?? false`. Removing `initialChannel` from `OtpScreen` / `/otp` route extras (since the initial send may deliver to SMS or both SMS+WhatsApp server-side) ensures `OtpScreen` always starts with the neutral `loginOtpVerifySubtitle` and updates `_activeChannel` when a specific resend channel succeeds.

## Risks / Trade-offs

- **Unused ARB keys (`loginSendViaSms`, `loginSendViaWhatsApp`)**: Leaving or removing unused ARB keys — keeping `loginOtpVerifyWhatsAppSubtitle` is still useful for WhatsApp resend on `OtpScreen`; `loginSendViaSms` / `loginSendViaWhatsApp` can be left or cleaned up cleanly in `app_*.arb` if unused. We'll leave `loginResendVia*` and `loginOtpVerifyWhatsAppSubtitle` intact and remove `loginSendViaSms` / `loginSendViaWhatsApp` only if no other caller references them.
