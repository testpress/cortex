## MODIFIED Requirements

### Requirement: Default Preference State
The system SHALL load saved notification preferences for the current app installation and fall back to the predefined default for each category without a saved choice.

#### Scenario: Initial default values
- **WHEN** no notification preferences have been saved
- **THEN** Live class reminders MUST default to enabled.
- **AND** Test and assessment alerts MUST default to enabled.
- **AND** Announcements and updates MUST default to disabled.
- **AND** Achievements and badges MUST default to enabled.

#### Scenario: Restoring a saved choice
- **WHEN** a user reopens the app after changing a category
- **THEN** the switch MUST reflect the saved choice on first render.

### Requirement: Preference-based Notification Suppression
The system SHALL honor the saved setting for each recognized category when Cortex displays an incoming push.

#### Scenario: Suppressing a category
- **WHEN** a foreground push or background data-only push belongs to a disabled category
- **THEN** Cortex MUST suppress the local alert.

#### Scenario: Suppressing test alerts
- **WHEN** "Test and assessment alerts" is disabled
- **AND** an incoming push targeting an exam or chapter URL is classified as a test or assessment alert
- **THEN** Cortex MUST suppress the local alert.

#### Scenario: Determining a notification category
- **WHEN** an incoming push contains a recognized `notification_category`
- **THEN** Cortex MUST use that category, regardless of the tap destination.
- **AND** the supported values MUST be `live_class_reminders`, `test_assessment_alerts`, `announcements_updates`, and `achievements_badges`.

#### Scenario: Receiving a legacy push
- **WHEN** an incoming push lacks recognized category metadata
- **THEN** Cortex MUST use the established Testpress payload and URL mappings where possible.
- **AND** a push that cannot be classified MUST remain eligible for display.
