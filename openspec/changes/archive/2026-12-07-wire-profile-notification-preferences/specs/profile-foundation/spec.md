## MODIFIED Requirements

### Requirement: Account Settings Management
The `profile` package SHALL host and manage all non-course-specific application settings.

#### Scenario: Toggling notification preferences
- **WHEN** the user changes a notification switch in Profile
- **THEN** the system SHALL update the corresponding preference hosted within the `profile` package.
- **AND** the preference MUST be saved on the current installation across app restarts.
