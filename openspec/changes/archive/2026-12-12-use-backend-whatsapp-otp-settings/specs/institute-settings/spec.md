## ADDED Requirements

### Requirement: WhatsApp OTP Settings
The system SHALL parse `is_whatsapp_otp_enabled` and `is_initial_whatsapp_otp_enabled` from the institute settings payload and expose them on `InstituteSettings`.

#### Scenario: WhatsApp OTP flags enabled in settings
- **WHEN** the `/api/v2.3/settings/` response contains `'is_whatsapp_otp_enabled': true` and `'is_initial_whatsapp_otp_enabled': true`
- **THEN** `InstituteSettings.isWhatsappOtpEnabled` evaluates to `true`
- **AND** `InstituteSettings.isInitialWhatsappOtpEnabled` evaluates to `true`

#### Scenario: Resend-only WhatsApp OTP enabled in settings
- **WHEN** the `/api/v2.3/settings/` response contains `'is_whatsapp_otp_enabled': true` and `'is_initial_whatsapp_otp_enabled': false` (or omits `is_initial_whatsapp_otp_enabled`)
- **THEN** `InstituteSettings.isWhatsappOtpEnabled` evaluates to `true`
- **AND** `InstituteSettings.isInitialWhatsappOtpEnabled` evaluates to `false`

#### Scenario: WhatsApp OTP flags absent in settings
- **WHEN** the `/api/v2.3/settings/` response omits `is_whatsapp_otp_enabled` and `is_initial_whatsapp_otp_enabled`
- **THEN** `InstituteSettings.isWhatsappOtpEnabled` defaults to `false`
- **AND** `InstituteSettings.isInitialWhatsappOtpEnabled` defaults to `false`
