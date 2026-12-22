## Context

`smart_auth: ^4.0.1` is already added to `packages/core/pubspec.yaml` for `PhoneNumberHintService`. `OtpScreen` in `packages/profile` uses `AppOtpInput` (length 4) with a `TextEditingController` (`_otpController`) whose `onCompleted` callback triggers `_handleVerifyOtp()`.

## Goals / Non-Goals

**Goals:**
- Read incoming SMS OTPs on Android without requiring backend SMS template changes (app signature hashes), using Google's SMS User Consent API (`getSmsWithUserConsentApi`).
- Enable native iOS/Android keyboard OTP autofill via `AutofillHints.oneTimeCode` on `AppOtpInput`.
- Keep `OtpScreen` testable via Riverpod provider overrides and service constructor overrides.
- Fail silently when dismissed, timed out, errored, or running on non-Android platforms.

**Non-Goals:**
- Requiring backend SMS templates to include an app signature hash for SMS Retriever API.
- Adding `READ_SMS` or `RECEIVE_SMS` manifest permissions (SMS User Consent API requires no runtime SMS permissions).

## Decisions

1. **Use SMS User Consent API (`getSmsWithUserConsentApi`) over SMS Retriever API**:
   - SMS Retriever API requires the backend SMS to append an 11-character app signature hash; SMS User Consent API works with existing SMS templates out of the box and prompts the user with a single-tap system consent dialog.
2. **Wrap `SmartAuth` in `OtpAutoReadService` in `packages/core`**:
   - Follows the same pattern as `PhoneNumberHintService` (`requestOtpOverride`, `removeListenerOverride`, `isAndroidOverride`) so tests never touch platform channels.
   - Uses `defaultTargetPlatform == TargetPlatform.android` (`!kIsWeb`) for platform gating.
   - Extracts a 4-digit OTP (`RegExp(r'\b\d{4}\b')` or `smart_auth` `matcher: r'\d{4}'`) and returns `null` on cancel/failure/empty.
   - Exposes `disposeListener()` calling `SmartAuth.instance.removeUserConsentApiListener()` so `OtpScreen.dispose()` cancels any pending listener cleanly.
3. **Add optional `autofillHints` to `AppOtpInput`**:
   - `AppOtpInput` accepts `final Iterable<String>? autofillHints;` and passes it to its internal `TextField`. `OtpScreen` passes `const [AutofillHints.oneTimeCode]`.
4. **Resend & manual-input safety in `OtpScreen`**:
   - Start listening in `initState` (via post-frame callback or async method) and restart listening after a successful SMS resend.
   - Only apply the received code if `mounted`, `_otpController.text.length < 4` (doesn't overwrite a completed manual entry), and `!_isBusy`.
   - Setting `_otpController.text = code` triggers `AppOtpInput`'s existing listener, which calls `onCompleted` → `_handleVerifyOtp()`.

## Risks / Trade-offs

- **Consent dialog on Android**: SMS User Consent API displays a one-tap system bottom sheet rather than silent auto-read; this is the intentional trade-off to avoid backend SMS template changes and runtime SMS permissions.
