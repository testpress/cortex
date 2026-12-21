## ADDED Requirements

### Requirement: Time Analytics visibility
The exam review SHALL offer Time Analytics only when the attempt is completed, an attempt identifier is available, and the exam explicitly enables analytics.

#### Scenario: Analytics is enabled for a completed attempt
- **WHEN** the learner opens the review of a completed attempt with an identifier and `show_analytics` is `true`
- **THEN** the review SHALL offer the Time Analytics action

#### Scenario: The attempt is ineligible
- **WHEN** the attempt is incomplete, its identifier is missing, or `show_analytics` is false or absent
- **THEN** the review SHALL omit the Time Analytics action
- **AND** opening the time report directly SHALL show an unavailable state without fetching the report

#### Scenario: Restore a report from its URL
- **WHEN** the report route is restored with a content identifier and attempt identifier but its navigation payload is absent
- **THEN** the report SHALL check the exam's current analytics setting and look for the completed attempt in that content's learner history before fetching timing results
- **AND** it SHALL show the unavailable state if eligibility cannot be confirmed

### Requirement: Per-question Time Analytics
The report SHALL display all questions returned by the attempt review in review order. Each question SHALL show the learner's time, average time, best time, and the percentage who answered correctly when available. The report SHALL display a placeholder for unavailable values and preserve recorded zeroes.

#### Scenario: Open the report
- **WHEN** the learner opens Time Analytics
- **THEN** the report SHALL load the attempt's review questions and show the timing summaries with details initially collapsed
- **AND** the report header SHALL be titled **Time Analytics**
- **AND** it SHALL highlight Correct and Incorrect results and leave unanswered questions without a status badge
- **AND** durations of at least one minute SHALL display as minutes and seconds

#### Scenario: The report is loading
- **WHEN** the report is waiting for its initial review data
- **THEN** it SHALL show placeholders that resemble collapsed question cards
- **AND** assistive technology SHALL announce loading without exposing the placeholder cards

#### Scenario: Expand the question details
- **WHEN** the learner expands a question
- **THEN** the report SHALL show the question, available answers, and any explanation from the loaded review data
- **AND** it SHALL mark correct answers with a tick and any incorrect selection with an X
- **AND** it SHALL close any other expanded question

### Requirement: Accessible Time Analytics navigation
The report SHALL expose the total question count to assistive technology and group each question's summary and details under its question label.

#### Scenario: Navigate the report with a screen reader
- **WHEN** the report displays review questions
- **THEN** the list SHALL have an accessible name and item count
- **AND** each question SHALL have a labeled semantic group and an operable control that exposes its expanded or collapsed state
