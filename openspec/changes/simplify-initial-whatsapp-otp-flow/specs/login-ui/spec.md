## REMOVED Requirements

### Requirement: Initial OTP channel selection
**Reason**: Backend PR #13416 handles initial SMS vs SMS+WhatsApp delivery automatically when `channel` is omitted, so `MobileLoginScreen` no longer shows channel selection buttons.
**Migration**: `MobileLoginScreen` keeps a single primary submit action calling `generateOtp(...)` without `channel`.

## ADDED Requirements

### Requirement: Single-action mobile OTP request
The mobile login screen SHALL display a single primary submit action to request an OTP and SHALL invoke `generateOtp(...)` without passing a `channel`.

#### Scenario: Submit mobile number without channel picker
- **WHEN** the user views `MobileLoginScreen` regardless of `InstituteSettings.isWhatsappOtpEnabled`
- **THEN** the screen SHALL display only the single primary continue button (no "Send via SMS" or "Send via WhatsApp" buttons)
- **AND** submitting a valid phone number and country code SHALL call `generateOtp` with `channel == null` and navigate to `/otp`
