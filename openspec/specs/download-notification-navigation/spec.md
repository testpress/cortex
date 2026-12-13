# download-notification-navigation Specification

## Purpose
TBD - created by archiving change fix-download-notification-tap. Update Purpose after archive.
## Requirements
### Requirement: Download Notification Tap Navigates to Downloads Screen
The system SHALL route all taps on background attachment download notifications (running, paused, completed, and error) to the in-app Downloads screen instead of attempting to open the sandboxed file directly from the OS notification.

#### Scenario: Tapping a completed download notification
- **WHEN** a user taps a "Download complete" notification for an attachment or watermarked PDF
- **THEN** the OS notification SHALL NOT launch an external file viewer directly (`tapOpensFile` disabled)
- **AND** the app SHALL come to the foreground and navigate to `/downloads` with the Attachments tab selected.

#### Scenario: Tapping an in-progress, paused, or failed download notification
- **WHEN** a user taps a "Downloading", "Download paused", or "Download failed" notification
- **THEN** the app SHALL come to the foreground and navigate to `/downloads` with the Attachments tab selected so the user can view progress, pause, resume, or retry.

#### Scenario: Cold-start or unauthenticated notification tap
- **WHEN** a user taps a download notification while the app is terminated
- **THEN** once the app finishes authenticating (`BootstrapState.authenticated`), it SHALL navigate to `/downloads` with the Attachments tab selected
- **AND** if the user is not authenticated, the app SHALL NOT bypass the login flow to show `/downloads`.

