# lms-notifications Specification

## Purpose
TBD - created by archiving change lms-notifications. Update Purpose after archive.
## Requirements
### Requirement: Notifications Preferences Screen
The system SHALL provide a dedicated Notifications preferences screen that allows users to configure notification categories from the profile settings flow.

#### Scenario: Opening the notifications preferences screen
- **WHEN** a user selects "Notifications" from profile settings
- **THEN** the system MUST open the Notifications preferences screen.
- **AND** the screen MUST show a back affordance, a "Notifications" title, and a supporting subtitle.

### Requirement: Notification Preference Categories
The system SHALL expose exactly four notification preference categories with independent toggle controls.

#### Scenario: Rendering categories and toggles
- **WHEN** the Notifications preferences screen is displayed
- **THEN** the system MUST render a "Live class reminders" row.
- **AND** the system MUST render a "Test and assessment alerts" row.
- **AND** the system MUST render an "Announcements and updates" row.
- **AND** the system MUST render an "Achievements and badges" row.
- **AND** each row MUST include an icon container, primary label, description text, and a toggle control.

#### Scenario: Toggling a single category
- **WHEN** a user toggles any category row
- **THEN** the system MUST update only that category's enabled state.
- **AND** other category states MUST remain unchanged.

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

### Requirement: Tokenized Visual and Accessibility Compliance
The screen SHALL use design-system tokens and accessibility semantics instead of hardcoded styling behavior.

#### Scenario: Rendering in light and dark themes
- **WHEN** the app theme changes between light and dark modes
- **THEN** the Notifications preferences screen MUST adapt colors, borders, and icon emphasis using runtime design tokens.
- **AND** the layout hierarchy MUST remain consistent with the Figma reference.

#### Scenario: Accessible interaction
- **WHEN** a screen reader user navigates notification rows and toggles
- **THEN** each interactive control MUST expose semantic label and state information.
- **AND** each toggle target MUST satisfy minimum touch target sizing requirements.

### Requirement: Standardized Header Back Button
The back button in the Notifications screen header SHALL use identical alignment constraints as the other profile sub-screens (Edit Profile, Certificates).

#### Scenario: Displaying the back button
- **WHEN** the Notifications screen header is rendered
- **THEN** the back arrow icon and accompanying text MUST be vertically centered with respect to each other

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

