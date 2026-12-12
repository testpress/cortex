## MODIFIED Requirements

### Requirement: OTP generation delivery channel
The auth API service SHALL support omitting `channel` for default-SMS initial OTP requests and SHALL support explicit delivery channels (`sms` or `whatsapp`) for both initial OTP generation and resend requests.

#### Scenario: Initial OTP generation
- **WHEN** a user submits a phone number to begin OTP login without choosing a channel
- **THEN** the app SHALL send the existing OTP generation request without a `channel` field
- **AND** the backend SHALL use its default SMS delivery channel

#### Scenario: Initial OTP generation through SMS
- **WHEN** initial channel selection is enabled and a user chooses to send the initial OTP via SMS
- **THEN** the OTP generation request SHALL include `channel: sms`
- **AND** the phone number and country code identity SHALL remain unchanged

#### Scenario: Initial OTP generation through WhatsApp
- **WHEN** initial channel selection is enabled and a user chooses to send the initial OTP via WhatsApp
- **THEN** the OTP generation request SHALL include `channel: whatsapp`
- **AND** the phone number and country code identity SHALL remain unchanged

#### Scenario: Resend OTP through SMS
- **WHEN** a user requests another OTP through SMS
- **THEN** the OTP generation request SHALL include `channel: sms`
- **AND** the phone number and country code identity SHALL remain unchanged

#### Scenario: Resend OTP through WhatsApp
- **WHEN** a user requests another OTP through WhatsApp
- **THEN** the OTP generation request SHALL include `channel: whatsapp`
- **AND** the phone number and country code identity SHALL remain unchanged
