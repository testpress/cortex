# custom-exam Specification

## Purpose
TBD - created by archiving change integrate-custom-exam. Update Purpose after archive.
## Requirements
### Requirement: Course Selection for Custom Exam
The system SHALL display a list of eligible courses (where `allow_custom_test=true`) when the user initiates the custom exam flow.

#### Scenario: User opens custom exam feature
- **WHEN** user taps the Custom Exam FAB in the Exam tab or the App Drawer
- **THEN** system fetches eligible courses and displays them in a selection list

#### Scenario: Fetched courses are not persisted
- **WHEN** the system fetches eligible courses
- **THEN** it SHALL NOT store these courses in the local database

### Requirement: Custom Exam Configuration Retrieval
The system SHALL retrieve the custom exam configuration parameters for a specifically selected course.

#### Scenario: User selects an eligible course
- **WHEN** user selects a course from the eligible courses list
- **THEN** system fetches the configuration from `/api/v3/courses/<course_id>/custom-test-config/` and proceeds to the configuration screen

### Requirement: Custom Exam Parameter Selection
The system SHALL allow the user to build a custom exam by adding one or more subject blocks, configuring the number of questions, difficulty levels, and question types for each block based on the retrieved course configuration.

#### Scenario: User configures a single subject block
- **WHEN** user selects a subject (root or nested) and configures its parameters
- **THEN** system saves this configuration as a discrete block in the exam payload

#### Scenario: User configures multiple subject blocks
- **WHEN** user repeats the subject selection process
- **THEN** system appends the new configuration to the list of blocks

#### Scenario: User leaves parameters unselected
- **WHEN** user leaves difficulty or question types blank for a block
- **THEN** system interprets this as no restriction and sends empty arrays `[]` in the block payload

### Requirement: Question Count Restriction
The system SHALL restrict the user from requesting a total combined number of questions across all blocks that exceeds the `max_questions_per_test` defined in the configuration.

#### Scenario: User sets question count for the first block
- **WHEN** user adjusts the number of questions slider/input for their first block
- **THEN** the maximum value is strictly capped at `max_questions_per_test`

#### Scenario: User sets question count for subsequent blocks
- **WHEN** user adjusts the number of questions slider/input for a subsequent block
- **THEN** the maximum value is strictly capped at the remaining quota (`max_questions_per_test` minus the sum of questions in all previously added blocks)

### Requirement: Attempt Limit Enforcement
The system SHALL display the remaining daily and monthly attempts and prevent generation if either limit is exhausted.

#### Scenario: Limits are exhausted
- **WHEN** user reaches the configuration screen and `daily_attempts_available` or `monthly_attempts_available` is 0
- **THEN** system displays a locked state with a descriptive error message explaining why they cannot generate a test

#### Scenario: Limits are available
- **WHEN** user reaches the configuration screen and has attempts > 0
- **THEN** system allows them to configure and press the Generate button

### Requirement: Custom Exam Generation
The system SHALL submit the user's configured blocks as an array of `questionnaires` to generate the custom exam and handle the backend response appropriately.

#### Scenario: User submits generation request
- **WHEN** user presses the Start button with at least one configured block
- **THEN** system sends the `questionnaires` array payload to the backend and navigates to the resulting exam state based on the response

#### Scenario: Rate limit exceeded
- **WHEN** the backend returns a 403 Forbidden due to daily or monthly limits
- **THEN** system SHALL catch the error and display the detailed error message to the user

### Requirement: Navigation to Custom Exam History
The system SHALL provide an entry point to navigate from the custom exam experience to the custom exam history screen for the selected course.

#### Scenario: User navigates to history from custom exam flow
- **WHEN** user accesses the custom exam options or builder for a course
- **THEN** system provides a navigation action to view the custom exam history for that course

### Requirement: Custom Exam Timed Regular Mode Timer
When taking or resuming a custom exam in Regular (timed) mode (`effectiveQuizMode == false`), the system SHALL display the remaining countdown timer and sync periodic heartbeats when `remaining_time` is positive.

#### Scenario: Starting or resuming Regular mode custom exam with positive remaining_time
- **WHEN** a learner starts or resumes a Regular mode custom exam whose `AttemptDto.remainingTime` is positive (e.g. `"00:10:00"`)
- **THEN** `OnlineExamRepository` emits `inProgress` state with `isQuizMode: false`, positive `remainingSeconds`, and starts countdown and heartbeat updates

#### Scenario: Resuming Regular mode custom exam with zero or null remaining_time
- **WHEN** a Regular mode custom exam is opened with `remainingTime` null or `"00:00:00"` and `sendHeartbeat` returns a positive `remaining_time`
- **THEN** `OnlineExamRepository` updates `remainingSeconds` and `exam.duration` from the heartbeat response and starts the countdown timer

#### Scenario: Starting or resuming Quiz mode custom exam
- **WHEN** a learner starts or resumes a Quiz mode custom exam (`effectiveQuizMode == true`)
- **THEN** countdown timer and heartbeat updates remain disabled

