## REMOVED Requirements

### Requirement: Initial OTP channel selection
**Reason**: Backend PR #13475 handles SMS vs SMS+WhatsApp delivery automatically without client-side channel selection.
**Migration**: Replaced by `Single-action mobile OTP login and resend` below.

### Requirement: Backend-driven OTP resend channel actions
**Reason**: Backend PR #13475 handles SMS vs SMS+WhatsApp delivery automatically on resend as well, so separate SMS/WhatsApp resend buttons are no longer needed.
**Migration**: Replaced by `Single-action mobile OTP login and resend` below.

## ADDED Requirements

### Requirement: Single-action mobile OTP login and resend
`MobileLoginScreen` SHALL render a single primary **Continue** action and `OtpScreen` SHALL render a single **Resend** action, both invoking `generateOtp` without a delivery channel.

#### Scenario: Mobile login submits with single Continue button
- **WHEN** the user views `MobileLoginScreen`
- **THEN** only the single primary **Continue** button SHALL be displayed
- **AND** submitting SHALL call `generateOtp` without a `channel` and navigate to `/otp` without `'channel'` in route extras

#### Scenario: OTP screen renders single Resend button and keeps SMS auto-listen
- **WHEN** the resend countdown expires on `OtpScreen`
- **THEN** only the single inline **Resend** action SHALL be displayed (no **Resend via SMS** or **Resend via WhatsApp** buttons)
- **AND** tapping **Resend** SHALL call `generateOtp` without a `channel`, show resend success feedback, and keep SMS auto-listen active
