## REMOVED Requirements

### Requirement: OTP generation delivery channel
**Reason**: Initial OTP requests no longer pass an explicit `channel`; the backend determines SMS vs SMS+WhatsApp delivery when `channel` is omitted.
**Migration**: Replaced by `OTP generation and resend delivery channel` below.

## ADDED Requirements

### Requirement: OTP generation and resend delivery channel
The auth API service SHALL omit `channel` on initial OTP generation requests and SHALL support explicit delivery channels (`sms` or `whatsapp`) for OTP resend requests.

#### Scenario: Initial OTP generation
- **WHEN** a user submits a phone number to begin OTP login
- **THEN** the app SHALL send the OTP generation request without a `channel` field (`channel == null`)
- **AND** the backend SHALL determine SMS vs SMS+WhatsApp delivery from its institute settings

#### Scenario: Resend OTP through SMS
- **WHEN** a user requests another OTP through SMS
- **THEN** the OTP generation request SHALL include `channel: sms`
- **AND** the phone number and country code identity SHALL remain unchanged

#### Scenario: Resend OTP through WhatsApp
- **WHEN** a user requests another OTP through WhatsApp
- **THEN** the OTP generation request SHALL include `channel: whatsapp`
- **AND** the phone number and country code identity SHALL remain unchanged
