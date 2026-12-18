## REMOVED Requirements

### Requirement: OTP generation delivery channel
**Reason**: `POST /api/v2.5/auth/generate-otp/` now ignores `channel` and decides SMS vs SMS+WhatsApp delivery automatically on the backend using `is_resend` (`testpress_python` PR #13475).
**Migration**: Replaced by `Initial and resend OTP generation` below.

## ADDED Requirements

### Requirement: Initial and resend OTP generation
The auth API service SHALL send OTP generation requests without `channel`, omitting `is_resend` on initial login and including `'is_resend': true` on resend.

#### Scenario: Initial OTP generation
- **WHEN** `generateOtp` is called for initial login (`isResend: false`, the default)
- **THEN** the request payload SHALL include only the identity fields (`phone_number`, `country_code`, and optional `email`) without `channel` or `is_resend`

#### Scenario: Resend OTP generation
- **WHEN** `generateOtp` is called for resend (`isResend: true`)
- **THEN** the request payload SHALL include `'is_resend': true` alongside the identity fields without `channel`
