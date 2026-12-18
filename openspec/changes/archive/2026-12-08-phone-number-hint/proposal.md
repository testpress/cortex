## Why

Users logging in via mobile number currently have to type their phone number manually on the mobile login screen. Adding automatic phone number selection on Android (via Google's Phone Number Hint API) and OS keyboard autofill hints on iOS/Android reduces login friction and typing errors.

## What Changes

- Add `smart_auth` dependency to `packages/core` (or `packages/profile`) and expose a clean phone-number-hint service/helper so UI code remains testable without direct plugin coupling.
- On `MobileLoginScreen`, automatically request the Android Phone Number Hint popup once when the screen initializes, parse the selected number (country code + national number) into `_countryCodeController` and `_phoneController`, and fail silently if dismissed or unavailable.
- Add `AutofillHints.telephoneNumberNational` (or `AutofillHints.telephoneNumber`) to the phone number `AppTextField` in `MobileLoginScreen` so iOS (and Android fallback) surfaces saved/My Card phone number suggestions in the keyboard bar.
- Add unit and widget tests covering hint selection, number parsing, dismissal/error fallback, and non-Android behavior.

## Capabilities

### New Capabilities
- `phone-number-hint`: Automatic device phone number hint prompt on Android and keyboard autofill hint support on mobile login.

### Modified Capabilities
- `login-ui`: Mobile login screen pre-fills country code and phone number when a phone number hint is selected and provides autofill hints on the phone input field.

## Impact

- `packages/core/pubspec.yaml` / `packages/profile/pubspec.yaml`: Adds `smart_auth` dependency.
- `packages/profile/lib/screens/mobile_login_screen.dart`: Integrates phone number hint request and `autofillHints` on the phone input field.
- `packages/profile/test/screens/`: Adds/updates widget and unit tests for `MobileLoginScreen` phone number hint behavior.
