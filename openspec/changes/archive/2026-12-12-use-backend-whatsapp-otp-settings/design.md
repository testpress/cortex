# Design

## Context

Currently, WhatsApp OTP availability is gated by `AppConfig.showWhatsAppOtpOption`, which checks a compile-time `SHOW_WHATSAPP_OTP_OPTION` environment variable or a hardcoded host allowlist (`AppConfig.isWhatsAppOtpHost`). Only the OTP resend flow in `OtpScreen` checks this flag; `MobileLoginScreen` always shows a single continue button and omits `channel` when calling `generateOtp(...)`.

The backend `InstitutePublicSerializer` (`/api/v2.3/settings/`) now provides:
- `is_whatsapp_otp_enabled` (`bool`, default `false`)
- `is_initial_whatsapp_otp_enabled` (`bool`, default `false`)

Meanwhile, `AuthApiService.generateOtp`, `AuthRepository.generateOtp`, and `AuthNotifier.generateOtp` already accept an optional `OtpDeliveryChannel? channel` (`sms` or `whatsapp`). See `proposal.md` for motivation and `specs/` for behavioral requirements.

## Goals / Non-Goals

**Goals:**
- Drive both initial and resend WhatsApp OTP UI exclusively from `InstituteSettings` (via `instituteSettingsProvider`) instead of hardcoded hosts or compile-time flags in `AppConfig`.
- Keep all UI compliant with `packages/core/docs/ai_context.md` (use `AppButton.primary` / `AppButton.secondary`, `AppText`, `AppSemantics`, `Design.of(context)`, and 48dp minimum touch targets).
- Ensure backward-compatible defaults (`false`) when backend fields are omitted or cached settings predate the new fields.
- Preserve testability on `MobileLoginScreen` and `OtpScreen` via Riverpod overrides and explicit widget test overrides where helpful.

**Non-Goals:**
- Changing the `generate-otp` or `verify-otp` API payload format (already supports `channel`).
- Introducing any new hardcoded host list or compile-time fallback for WhatsApp OTP.
- Redesigning the overall layout of `MobileLoginScreen` or `OtpScreen` beyond channel selection buttons and channel-aware verification copy.

## Decisions

### 1. Settings Model Fields and Serialization
Add `final bool isWhatsappOtpEnabled;` and `final bool isInitialWhatsappOtpEnabled;` to `InstituteSettings` with constructor defaults `= false`, parsed in `fromJson` via `json['is_whatsapp_otp_enabled'] as bool? ?? false` and `json['is_initial_whatsapp_otp_enabled'] as bool? ?? false`, and persisted in `toJson()`.
- **Why**: Keeps cached settings in `InstituteSettingsLocalDataSource` backward compatible and requires no migration when older JSON lacks the keys.
- **Alternatives considered**: Representing delivery mode as an enum parsed from backend strings; rejected because the backend contract already exposes two explicit booleans (`is_whatsapp_otp_enabled` and `is_initial_whatsapp_otp_enabled`).

### 2. Removing `AppConfig` Hardcoded Gating
Remove `showWhatsAppOtpOption`, `isWhatsAppOtpHost`, and `_showWhatsAppOtpOptionFromEnvironment` from `AppConfig`, and replace `AppConfig.showWhatsAppOtpOption` in `OtpScreen` with `ref.watch(instituteSettingsProvider)?.isWhatsappOtpEnabled ?? false` (keeping `widget.showWhatsAppOtpOptionOverride` for direct widget tests if desired, alongside `instituteSettingsProvider` overrides).
- **Why**: Removes stale host coupling and compile-time flag drift.

### 3. Initial OTP Channel Selection in `MobileLoginScreen`
Read `ref.watch(instituteSettingsProvider)?.isInitialWhatsappOtpEnabled ?? false` (with optional `@visibleForTesting bool? showInitialWhatsAppOtpOverride` or `instituteSettingsProvider` override in tests).
- When `false`: render the existing single `AppButton.primary` (`l10n.loginContinue`) and call `generateOtp(phoneNumber: phoneNumber, countryCode: countryCode)` (omitting `channel` / defaulting to SMS), and pass `'channel': OtpDeliveryChannel.sms.name` (or omit) to `/otp`.
- When `true`: render `AppButton.primary` ("Send via SMS") and `AppButton.secondary` ("Send via WhatsApp") stacked vertically with `design.spacing.sm` gap, calling `_handleContinueToOtp(channel: OtpDeliveryChannel.sms)` or `_handleContinueToOtp(channel: OtpDeliveryChannel.whatsapp)` and passing `channel` to `generateOtp(...)` and `/otp` route `extra`.
- **Keyboard submit behavior**: When `isInitialWhatsappOtpEnabled` is `true`, pressing keyboard `done` on the phone field should either trigger SMS (safe default) or not unexpectedly send WhatsApp; defaulting `onSubmitted` to `OtpDeliveryChannel.sms` (or omitting when two buttons exist—choosing `OtpDeliveryChannel.sms` keeps keyboard flow smooth while still passing explicit `sms` channel).

### 4. Verification Screen Channel Context & Resend Gating in `OtpScreen`
Add an optional `OtpDeliveryChannel initialChannel = OtpDeliveryChannel.sms` (or `OtpDeliveryChannel?`) parameter to `OtpScreen` and parse `extra['channel']` in `packages/testpress/lib/navigation/routes/auth_routes.dart` (accepting `OtpDeliveryChannel` or its string name `'sms'` / `'whatsapp'`, defaulting to `OtpDeliveryChannel.sms`).
- Track the active delivery channel in `_OtpScreenState` (`_activeChannel`), initialized from `widget.initialChannel` and updated whenever a resend succeeds on a channel, so the subtitle (`Enter the 4 digit code sent to your {phone} via WhatsApp` vs standard SMS subtitle) always accurately reflects where the latest OTP was sent.
- Gate the `Resend via SMS` / `Resend via WhatsApp` buttons on `widget.showWhatsAppOtpOptionOverride ?? (ref.watch(instituteSettingsProvider)?.isWhatsappOtpEnabled ?? false)`.

### 5. Localization
Add new ARB strings in `packages/core/lib/l10n/app_en.arb` (and matching translations in `app_ar.arb`, `app_ml.arb`, `app_ta.arb`):
- `loginSendViaSms`: `"Send via SMS"`
- `loginSendViaWhatsApp`: `"Send via WhatsApp"`
- `loginOtpVerifyWhatsAppSubtitle`: `"Enter the 4 digit code sent to your {phone} on WhatsApp"` (with `phone` placeholder)
Then run `flutter gen-l10n` in `packages/core` to regenerate `app_localizations*.dart`.

## Risks / Trade-offs

- **Cached settings staleness**: Existing installs with cached `InstituteSettings` in secure storage will read `false` for the new flags until background refresh completes (`InstituteSettingsRepository`). → Mitigation: Safe default (`false`) falls back to SMS-only until the fresh settings response is cached.
- **`MobileLoginScreen` / `OtpScreen` Material `Scaffold`/`AppBar`**: Existing screens in `packages/profile` already use `Scaffold` + `AppBar` with core `AppButton`/`AppText` primitives; our additions will strictly use core primitives (`AppButton.primary`, `AppButton.secondary`, `AppText`, `Design.of(context)`) without introducing new Material button/card widgets.
