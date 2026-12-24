## REMOVED Requirements

### Requirement: OTP generation delivery channel
**Reason**: `POST /api/v2.5/auth/generate-otp/` now ignores `channel` and decides SMS vs SMS+WhatsApp delivery automatically on the backend for both initial login and resend (`testpress_python` PR #13475).
**Migration**: Replaced by `Single-payload OTP generation` below.

## ADDED Requirements

### Requirement: Single-payload OTP generation
The auth API service SHALL send OTP generation requests without a `channel` field for both initial login and resend.

#### Scenario: Initial and resend OTP generation
- **WHEN** `generateOtp` is called for initial login or resend
- **THEN** the request payload SHALL include only the identity fields (`phone_number`, `country_code`, and optional `email`) without a `channel` field
