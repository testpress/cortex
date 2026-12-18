## REMOVED Requirements

### Requirement: WhatsApp OTP Settings
**Reason**: `GET /api/v2.3/settings/` no longer returns `is_whatsapp_otp_enabled` or `is_initial_whatsapp_otp_enabled` (`testpress_python` PR #13475); OTP delivery channels are decided server-side.
**Migration**: No client-side WhatsApp OTP settings flags are needed on `InstituteSettings`.
