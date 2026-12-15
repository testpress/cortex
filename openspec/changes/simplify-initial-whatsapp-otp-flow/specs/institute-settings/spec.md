## REMOVED Requirements

### Requirement: WhatsApp OTP Settings
**Reason**: The backend no longer requires `is_initial_whatsapp_otp_enabled` on the client because initial OTP delivery mode (`INITIAL_AND_RESEND` vs `RESEND_ONLY`) is handled server-side when `channel` is omitted.
**Migration**: Replaced by `WhatsApp OTP Resend Setting` below, which keeps `is_whatsapp_otp_enabled`.

## ADDED Requirements

### Requirement: WhatsApp OTP Resend Setting
The system SHALL parse `is_whatsapp_otp_enabled` from the institute settings payload and expose it on `InstituteSettings`, defaulting to `false` when absent.

#### Scenario: WhatsApp OTP enabled in settings
- **WHEN** the `/api/v2.3/settings/` response contains `'is_whatsapp_otp_enabled': true`
- **THEN** `InstituteSettings.isWhatsappOtpEnabled` evaluates to `true`

#### Scenario: WhatsApp OTP disabled or absent in settings
- **WHEN** the `/api/v2.3/settings/` response contains `'is_whatsapp_otp_enabled': false` or omits `is_whatsapp_otp_enabled`
- **THEN** `InstituteSettings.isWhatsappOtpEnabled` evaluates to `false`
