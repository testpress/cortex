## 1. Dependencies & Core Service

- [x] 1.1 Add `smart_auth` dependency to `packages/core/pubspec.yaml` and run `flutter pub get`
- [x] 1.2 Create `PhoneNumberHintService` (with `SmartAuth` wrapper, Android platform guard, silent error handling, and E.164 country code + national number parser) and its Riverpod provider in `packages/core`
- [x] 1.3 Export `PhoneNumberHintService` and its provider from `packages/core`

## 2. Mobile Login UI Integration

- [x] 2.1 Update `MobileLoginScreen` to request the phone number hint once on initialization, safely pre-filling `_countryCodeController` and `_phoneController` when `_phoneController.text` is empty
- [x] 2.2 Add `autofillHints: const [AutofillHints.telephoneNumberNational]` to the phone number `AppTextField` in `MobileLoginScreen`

## 3. Verification & Tests

- [x] 3.1 Add unit tests for `PhoneNumberHintService` and E.164 phone number parsing (with country code, without `+`, invalid/empty, and non-Android platforms)
- [x] 3.2 Add widget tests for `MobileLoginScreen` covering hint selection pre-fill, silent dismissal, and `autofillHints` configuration
- [x] 3.3 Run `flutter analyze` and `flutter test` on `packages/core` and `packages/profile`
