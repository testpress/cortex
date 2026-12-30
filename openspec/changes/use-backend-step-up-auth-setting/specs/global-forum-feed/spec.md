## MODIFIED Requirements

### Requirement: Forum Access Password Re-Entry
When `InstituteSettings.isStepUpAuthenticationEnabled` is `true`, the system SHALL verify the authenticated user's password via `POST /api/v3/auth/verify-password/` before opening the Discussion Forum or displaying any Discussion Forum route (`/home/discussions/forum`, `/home/discussions/forum/create`, `/home/discussions/forum/posts/:slug`), and SHALL cache verification for the server-returned window (`120` seconds by default), clearing that window on logout.

#### Scenario: Disabled by default for other institutes
- **WHEN** `InstituteSettings.isStepUpAuthenticationEnabled` is `false` (or settings are not loaded)
- **THEN** opening the Discussion Forum SHALL proceed directly without prompting for password re-entry

#### Scenario: Prompt before opening Discussion Forum when enabled and unverified
- **WHEN** `InstituteSettings.isStepUpAuthenticationEnabled` is `true` and the user has no active verification window
- **AND** the user taps Forum in `DashboardDrawer` or opens a Discussion Forum route directly
- **THEN** the system SHALL display the `"Verify it's really you"` password prompt without rendering Discussion Forum content behind it
- **AND WHEN** the user cancels the prompt
- **THEN** Discussion Forum SHALL NOT open and the user SHALL remain on or return to the previous screen
