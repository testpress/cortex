# logout-ui-design Specification

## Purpose
TBD - created by archiving change lms-logout. Update Purpose after archive.
## Requirements
### Requirement: Logout Confirmation
The system SHALL display an `AppBottomSheet` confirmation prompt before proceeding with the logout action.

#### Scenario: User triggers logout
- **WHEN** the user taps the Logout item in the Account Preferences section
- **THEN** a bottom sheet appears with:
  - An `alertTriangle` icon (error color)
  - Title: "Log out?"
  - Message: "You'll need to log in again to access your account"
  - Primary button: "Log out" (error theme with `logOut` icon)
  - Secondary button: "Cancel" (standard theme)

### Requirement: Logout UI Aesthetics
The confirmation prompt SHALL align with the application's design system, utilizing standard design tokens for typography, spacing, and colors. The layout SHALL be centered.

#### Scenario: Logout prompt visuals
- **WHEN** the logout confirmation prompt is displayed
- **THEN** it features a centered alignment for all text and icons, with buttons stacked vertically.

### Requirement: Post-Logout Navigation
The system SHALL redirect the user to the login screen (`/login`) immediately after logout completes.

#### Scenario: Successful logout navigation from Home or guest-browsable route
- **WHEN** an authenticated user confirms logout (for example from the Home Drawer or Profile)
- **THEN** the confirmation prompt closes and the user is redirected to `/login` instead of remaining on `/home`

#### Scenario: Session-expired or enforced-data logout navigation
- **WHEN** the user triggers logout from `SessionExpiredDialog` ("Login Again") or `EnforceStudentDataScreen`
- **THEN** the user is redirected to `/login`

#### Scenario: Cold launch while unauthenticated remains unaffected
- **WHEN** the app cold-launches without an active session (`loading` -> `unauthenticated` with no logout in progress)
- **THEN** guest browsing behavior on `/home` is preserved

