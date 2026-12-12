## REMOVED Requirements

### Requirement: OTP resend channel actions
**Reason**: Hardcoded host allowlist (`AppConfig.isWhatsAppOtpHost`) and compile-time `SHOW_WHATSAPP_OTP_OPTION` gating are replaced by dynamic backend institute settings (`InstituteSettings.isWhatsappOtpEnabled`).
**Migration**: Replaced by `Backend-driven OTP resend channel actions` below.

## ADDED Requirements

### Requirement: Initial OTP channel selection
The mobile login screen SHALL expose initial OTP channel selection according to `InstituteSettings.isInitialWhatsappOtpEnabled`, pass the selected delivery channel to OTP generation, and forward the selected channel to the OTP verification screen.

#### Scenario: Display SMS and WhatsApp send actions when initial WhatsApp OTP is enabled
- **WHEN** `InstituteSettings.isInitialWhatsappOtpEnabled` is `true`
- **THEN** the mobile login screen SHALL display separate localized actions to send the OTP via SMS and via WhatsApp instead of the single continue button

#### Scenario: Send initial OTP via selected channel
- **WHEN** `InstituteSettings.isInitialWhatsappOtpEnabled` is `true`
- **AND** the user taps "Send via SMS" or "Send via WhatsApp" with a valid phone number and country code
- **THEN** the mobile login screen SHALL invoke OTP generation with `OtpDeliveryChannel.sms` or `OtpDeliveryChannel.whatsapp` respectively
- **AND** upon success SHALL navigate to `/otp` passing the selected initial channel

#### Scenario: Keep single SMS-default action when initial WhatsApp OTP is disabled
- **WHEN** `InstituteSettings.isInitialWhatsappOtpEnabled` is `false` (or settings are unavailable)
- **THEN** the mobile login screen SHALL display the single primary continue action
- **AND** submitting SHALL invoke OTP generation defaulting to SMS (without requiring WhatsApp selection)

### Requirement: Backend-driven OTP resend channel actions
The OTP verification screen SHALL expose resend actions according to `InstituteSettings.isWhatsappOtpEnabled` (with optional test overrides), reflect the active initial delivery channel cleanly, label each delivery channel clearly, and provide accessible interaction targets.

#### Scenario: Display OTP resend channel actions when backend flag is enabled
- **WHEN** `InstituteSettings.isWhatsappOtpEnabled` is `true`
- **AND** the OTP resend countdown has expired
- **THEN** the OTP verification screen SHALL offer separate localized actions to resend the code through SMS and WhatsApp

#### Scenario: Keep SMS-only resend when backend flag is disabled
- **WHEN** `InstituteSettings.isWhatsappOtpEnabled` is `false` (or settings are unavailable)
- **AND** the OTP resend countdown has expired
- **THEN** the OTP verification screen SHALL retain its existing SMS resend action
- **AND** the resend action SHALL have a semantic label and a hit target at least 48dp high and wide

#### Scenario: Keep the existing SMS-only resend layout
- **WHEN** SMS-only resend is shown
- **THEN** the prompt and resend action SHALL remain in the existing inline layout

#### Scenario: Reflect initial WhatsApp delivery channel on verification screen
- **WHEN** the user navigates to the OTP verification screen after sending the initial OTP via WhatsApp
- **THEN** the verification screen SHALL reflect that the code was sent via WhatsApp (such as via a localized WhatsApp verification subtitle)
- **AND** when the initial OTP was sent via SMS or no channel was passed, it SHALL display the standard/SMS verification subtitle

#### Scenario: Resend countdown and busy feedback
- **WHEN** either channel-specific resend action is available
- **THEN** both actions SHALL respect the existing resend countdown and busy state
- **AND** successful resend feedback SHALL identify the selected delivery channel
