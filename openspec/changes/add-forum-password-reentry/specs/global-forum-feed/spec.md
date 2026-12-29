## ADDED Requirements

### Requirement: Forum Access Password Re-Entry
When `AppConfig.requireForumPasswordReentry` is `true`, the system SHALL verify the authenticated user's password via `POST /api/v3/auth/verify-password/` before opening the Discussion Forum or displaying any Discussion Forum route (`/home/discussions/forum`, `/home/discussions/forum/create`, `/home/discussions/forum/posts/:slug`), and SHALL cache verification for the server-returned window (`120` seconds by default), clearing that window on logout.

#### Scenario: Disabled by default for other institutes
- **WHEN** `AppConfig.requireForumPasswordReentry` is `false`
- **THEN** opening the Discussion Forum SHALL proceed directly without prompting for password re-entry

#### Scenario: Prompt before opening Discussion Forum when enabled and unverified
- **WHEN** `AppConfig.requireForumPasswordReentry` is `true` and the user has no active verification window
- **AND** the user taps Forum in `DashboardDrawer` or opens a Discussion Forum route directly
- **THEN** the system SHALL display the `"Verify it's really you"` password prompt without rendering Discussion Forum content behind it
- **AND** the prompt SHALL show a `design.colors.card` dialog with a header divider, a shaded `design.colors.surface` footer strip, a plain obscured password input (without a visibility eye toggle) styled with `design.colors.primary` on focus, and a `design.colors.primary` Confirm button paired with a borderless Cancel button
- **AND WHEN** the user cancels the prompt
- **THEN** Discussion Forum SHALL NOT open and the user SHALL remain on or return to the previous screen

#### Scenario: Valid password unlocks Discussion Forum for the verification window
- **WHEN** the user enters their correct password and taps Confirm
- **THEN** the system SHALL call `POST /api/v3/auth/verify-password/`
- **AND** open the Discussion Forum upon `200 OK`
- **AND** allow subsequent Discussion Forum navigation within the returned `window_seconds` (`120` seconds) without prompting again
- **AND** check verification at route entry or build time so a Discussion Forum screen already open remains accessible if the window expires while reading (next entry re-prompts)

#### Scenario: Incorrect password or rate limit keeps prompt open
- **WHEN** `POST /api/v3/auth/verify-password/` returns `403` (`invalid_password`)
- **THEN** the prompt SHALL stay open and display `"Incorrect password"`
- **WHEN** `POST /api/v3/auth/verify-password/` returns `429` with `retry_after_seconds`
- **THEN** the prompt SHALL stay open, disable Confirm, and count down the cooldown period

#### Scenario: Logout clears step-up verification window
- **WHEN** the user logs out
- **THEN** any active step-up verification window SHALL be cleared immediately
