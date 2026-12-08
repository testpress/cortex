## Context

`MobileLoginScreen` in `packages/profile/lib/screens/mobile_login_screen.dart` currently requires manual entry of the mobile number. On Android, users expect the system bottom-sheet phone number picker (Google Play Services Phone Number Hint API). On iOS, Apple does not expose SIM/device phone numbers to apps, so keyboard autofill hints (`AutofillHints.telephoneNumberNational`) are used instead.

## Goals / Non-Goals

**Goals:**
- Automatically trigger Google's Phone Number Hint sheet once when `MobileLoginScreen` mounts on Android.
- Parse returned E.164 phone numbers into separate country code and national number values for `_countryCodeController` and `_phoneController`.
- Add `autofillHints` to the phone `AppTextField` for iOS and Android keyboard suggestions.
- Keep the plugin wrapped behind a testable Riverpod-provided service in `packages/core` (or `packages/profile`) so widget tests can mock hint responses cleanly.

**Non-Goals:**
- SMS OTP auto-read on `OtpScreen` (deferred to a separate OpenSpec change).
- Truecaller SDK integration (not needed for simple number pre-fill; requires separate backend verification).
- Changing backend OTP endpoints.

## Decisions

1. **Use `smart_auth` for Android Phone Number Hint**
   - *Rationale:* `smart_auth` wraps Google's modern `Identity.getSignInClient(...).getPhoneNumberHintIntent(...)` API and handles Android `ActivityResultLauncher` / `PendingIntent` lifecycle internally, avoiding fragile `MainActivity` boilerplate and avoiding the deprecated Smart Lock `CredentialsClient` used by older packages like `sms_autofill`.
   - *Alternatives considered:* Custom Kotlin `MethodChannel` in `app/android` (more native maintenance, no benefit when `smart_auth` also supports future SMS OTP auto-read).

2. **Wrap `SmartAuth` in a `PhoneNumberHintService` abstraction**
   - *Rationale:* Allows `MobileLoginScreen` widget tests to override the provider with a fake/mock service without platform channels, and isolates platform checks (`defaultTargetPlatform == TargetPlatform.android && !kIsWeb`).

3. **Country code + national number parsing**
   - *Rationale:* `MobileLoginScreen` has separate `_countryCodeController` (default `+91`) and `_phoneController` fields, whereas Google's Phone Number Hint API returns a full E.164 string (e.g., `+919876543210`). A pure helper function will match common calling codes (or extract a `+1..3` digit prefix when the remaining national number is valid, defaulting `+91` / existing country code if no `+` prefix is present) and strip non-digit characters from the national number.

4. **iOS handling via `AutofillHints.telephoneNumberNational`**
   - *Rationale:* iOS does not allow programmatic reading of device phone numbers. Setting `autofillHints: const [AutofillHints.telephoneNumberNational]` on the phone `AppTextField` inside the existing `AutofillGroup` enables iOS keyboard bar suggestions from the user's "My Card".

## Risks / Trade-offs

- **[Risk] User already started typing before the async hint resolves** → Mitigation: Only apply the hint result if `_phoneController.text.isEmpty` and the widget is still `mounted`.
- **[Risk] Google Play Services unavailable on some Android devices (e.g., emulators without Play Store, Huawei)** → Mitigation: Catch any `PlatformException` / error in `PhoneNumberHintService` and return `null` silently.
- **[Risk] Ambiguous country code lengths in E.164 strings without a dedicated libphonenumber dependency** → Mitigation: Use a well-tested calling-code prefix table (covering 1-, 2-, and 3-digit ITU calling codes, with `+91`, `+1`, `+44`, `+971`, etc. prioritized) so `+919876543210` always splits cleanly into `+91` and `9876543210`.
