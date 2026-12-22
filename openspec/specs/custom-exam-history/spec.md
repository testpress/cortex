# custom-exam-history Specification

## Purpose
TBD - created by archiving change custom-exam-history. Update Purpose after archive.
## Requirements
### Requirement: Custom Exam History List Retrieval
The system SHALL fetch and display the history of custom exam attempts for a given course using `GET /api/v3/courses/<course_id>/custom-test/`.

#### Scenario: User opens custom exam history screen
- **WHEN** user navigates to the custom exam history screen for a course
- **THEN** system fetches attempts from `/api/v3/courses/<course_id>/custom-test/` and displays them chronologically grouped into sections (such as "In progress", "This week", "Earlier in <Month>", and month/year groups)

#### Scenario: History loading state
- **WHEN** the custom exam attempts are being fetched
- **THEN** system SHALL display skeleton placeholder cards

#### Scenario: Empty history state
- **WHEN** the course has no custom exam attempts
- **THEN** system displays an empty state with "No custom exams yet", a description, and a "Create custom exam" button that navigates to the Custom Exam Builder

#### Scenario: History error state
- **WHEN** the API request fails due to network or server error
- **THEN** system displays an error state with "Couldn't load your attempts", a description, and a "Retry" button that re-fetches the history

### Requirement: Custom Exam Attempt Cards
The system SHALL present custom exam attempt cards tailored to their state (`Running` vs `Completed`).

#### Scenario: Running attempt card display
- **WHEN** an attempt has state `Running`
- **THEN** the card displays the attempt title, summary meta (`<total> questions · <difficulties>`), remaining time, start timestamp, a more options button, and a primary "Resume" action button

#### Scenario: Completed attempt card display
- **WHEN** an attempt has state `Completed`
- **THEN** the card displays the attempt title, summary meta (`<total> questions · <difficulties>`), calculated accuracy percentage, correct question count over total, date, and a more options button

#### Scenario: Tapping completed attempt card
- **WHEN** user taps on a completed attempt card
- **THEN** system navigates to the review screen for that attempt

### Requirement: Custom Exam Attempt Options and Actions
The system SHALL provide a context-sensitive options bottom sheet for each attempt.

#### Scenario: Options for running attempt
- **WHEN** user taps the more options button on a running attempt
- **THEN** system presents a bottom sheet displaying the title, date/configuration subtitle, "Resume", and "Rename" actions

#### Scenario: Options for completed attempt
- **WHEN** user taps the more options button on a completed attempt
- **THEN** system presents a bottom sheet displaying the title, date/configuration subtitle, "Review", "Retake", and "Rename" actions

#### Scenario: Resuming an exam
- **WHEN** user selects "Resume" from the card or options sheet
- **THEN** system navigates to the active exam session for that attempt

#### Scenario: Retaking an exam
- **WHEN** user selects "Retake" from the options sheet
- **THEN** system displays a confirmation dialog "Retake this exam?" with Cancel and Retake actions; confirming initiates a new custom exam attempt with the same questionnaire configuration

#### Scenario: Renaming an exam
- **WHEN** user selects "Rename" from the options sheet
- **THEN** system displays a rename dialog containing a text field pre-filled with the current title, along with Cancel and Save actions (disabled if input is blank); saving calls `PATCH /api/v3/courses/<course_id>/custom-test/<id>/` with `{"title": "<new_title>"}`, updates the attempt title, and displays confirmation feedback, or keeps the previous title and shows an error toast if the request fails
