## ADDED Requirements

### Requirement: Pending Offline Sync Availability When Attempts Blocked
The exam prescreen bottom bar SHALL display the offline Sync button whenever an offline download for the exam is in `PENDING_SYNC` or `SYNCING` status, even when new attempts are blocked (such as reaching the maximum attempt limit). Non-sync offline actions (Download, Start Offline, Resume Offline) SHALL remain hidden while attempts are blocked.

#### Scenario: Maximum attempts reached with pending offline sync
- **WHEN** the user views the exam prescreen after reaching the maximum attempt limit
- **AND** the local offline download for that exam has status `PENDING_SYNC` or `SYNCING`
- **THEN** the bottom bar displays the offline Sync button alongside the maximum attempts reached message
- **AND** Download, Start Offline, Resume Offline, and online Start/Retake buttons are not shown

#### Scenario: Maximum attempts reached without pending sync
- **WHEN** the user views the exam prescreen after reaching the maximum attempt limit
- **AND** the local offline download is absent or has status `DOWNLOADED`, `IN_PROGRESS`, or `SYNCED`
- **THEN** the bottom bar displays only the maximum attempts reached message
- **AND** no offline action button is shown
