## MODIFIED Requirements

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
