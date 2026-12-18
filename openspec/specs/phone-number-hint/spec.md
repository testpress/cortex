# phone-number-hint Specification

## Purpose
TBD - created by archiving change phone-number-hint. Update Purpose after archive.
## Requirements
### Requirement: Android automatic phone number hint prompt
On Android, the system SHALL request Google's Phone Number Hint API once when the mobile login screen initializes, and populate the country code and phone number fields if the user selects a number.

#### Scenario: User selects a phone number from Android hint sheet
- **WHEN** `MobileLoginScreen` opens on Android and the user selects `+919876543210` from the system Phone Number Hint sheet
- **THEN** the country code field SHALL be populated with `+91`
- **AND** the phone number field SHALL be populated with `9876543210`

#### Scenario: User dismisses or has no phone number hint
- **WHEN** `MobileLoginScreen` opens on Android and the user dismisses the hint sheet or no numbers are available
- **THEN** the system SHALL fail silently without displaying an error message
- **AND** the country code and phone number fields SHALL remain editable with their existing values

#### Scenario: Non-Android platforms skip hint popup
- **WHEN** `MobileLoginScreen` opens on iOS, macOS, or web
- **THEN** the system SHALL NOT invoke the Android Phone Number Hint API

### Requirement: OS keyboard autofill hints for phone input
The mobile login phone number input field SHALL expose platform autofill hints so iOS and Android keyboards can suggest the user's saved phone number.

#### Scenario: Phone field exposes telephone autofill hint
- **WHEN** `MobileLoginScreen` renders the phone number `AppTextField`
- **THEN** the field SHALL configure `autofillHints` with `AutofillHints.telephoneNumberNational`

### Requirement: E.164 phone number hint parsing
The phone number hint parser SHALL split a returned E.164 phone number into country dialing code and national number, and fall back safely when no country code prefix is present.

#### Scenario: Parsing E.164 number with known country code
- **WHEN** the hint returns `+919876543210`
- **THEN** the parser SHALL return country code `+91` and national number `9876543210`

#### Scenario: Parsing number without leading plus
- **WHEN** the hint returns `9876543210` without a leading `+`
- **THEN** the parser SHALL preserve the existing/default country code and return `9876543210` as the national number

