# enforce-student-data-profile-refresh Specification

## Purpose
TBD - created by archiving change fix-enforce-data-profile-refresh. Update Purpose after archive.
## Requirements
### Requirement: Refresh user profile after student data collection completes
The system SHALL refresh the cached user profile from the backend once student data collection is verified as complete, and SHALL await that refresh before clearing the enforcement state and navigating to Home.

#### Scenario: Profile is refreshed before completing navigation
- **WHEN** student data collection is verified as complete on `EnforceStudentDataScreen`
- **THEN** the user profile is refreshed in the local cache before the enforcement state is cleared and navigation to Home proceeds

#### Scenario: Profile refresh failure does not block completion
- **WHEN** student data collection is verified as complete and refreshing the user profile fails
- **THEN** the error is reported to Sentry, the enforcement state is still cleared, and navigation to Home proceeds

#### Scenario: Profile is not refreshed when student data is incomplete
- **WHEN** student data collection verification returns incomplete
- **THEN** the user profile is not refreshed and the incomplete-data feedback is shown

### Requirement: Refresh user profile after clearing parallel login restriction
The system SHALL refresh the cached user profile after clearing other logged-in devices and re-verifying the session, before clearing the parallel-login restriction and entering the authenticated state.

#### Scenario: Profile is refreshed after logging out other devices
- **WHEN** logging out other devices succeeds and session verification completes
- **THEN** the user profile is refreshed in the local cache before the parallel-login restriction is cleared and the auth state becomes authenticated

#### Scenario: Profile refresh failure does not block parallel login recovery
- **WHEN** logging out other devices and session verification succeed and refreshing the user profile fails
- **THEN** the error is reported to Sentry, the parallel-login restriction is still cleared, and the auth state becomes authenticated

### Requirement: Clear the WebView session during manual logout
The system SHALL clear persisted WebView cookies during logout cleanup before transitioning to the unauthenticated state, so a subsequent user cannot reuse the previous user's portal session.

#### Scenario: Logout clears the WebView session before routing to login
- **WHEN** an authenticated user logs out
- **THEN** persisted WebView cookies are cleared during cleanup before the auth state becomes unauthenticated

#### Scenario: WebView session cleanup failure does not block logout
- **WHEN** clearing persisted WebView cookies fails during logout
- **THEN** the error is reported to Sentry and local-data purge, backend logout, and transition to the unauthenticated state still complete

