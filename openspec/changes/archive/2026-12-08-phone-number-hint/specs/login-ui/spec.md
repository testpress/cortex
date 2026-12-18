## ADDED Requirements

### Requirement: Mobile login phone number hint and autofill
`MobileLoginScreen` SHALL automatically offer device phone number selection on Android via `PhoneNumberHintService` and configure `autofillHints` on the phone number input field for OS keyboard suggestions.

#### Scenario: Pre-filling mobile login fields from phone hint
- **WHEN** the user opens `MobileLoginScreen` on Android and selects a phone number from the system hint dialog
- **THEN** the country code and phone number controllers SHALL be updated before the user taps Continue
- **AND** tapping Continue SHALL proceed with the pre-filled values
