# exam-explicit-skip Specification

## Purpose
Let Learners deliberately skip eligible exam questions and recover that choice during an attempt or in review.
## Requirements
### Requirement: Offer explicit skip when the exam enables it

The app SHALL show a localized **Skip This Question** option alongside choices for single-select and multiple-select questions when `enable_explicit_skip_option` is true. The option SHALL be available in eligible normal, quiz, and offline flows and follow the question's existing editability rules. Missing settings SHALL default to disabled.

#### Scenario: Feature enabled on a choice question

- **WHEN** a learner opens an editable single-select or multiple-select question in an enabled exam
- **THEN** they can select **Skip This Question** and its selected state is visible and accessible.

#### Scenario: Feature unavailable on a question

- **WHEN** the setting is false or missing, or the question uses a text, essay, or file response
- **THEN** the skip option is hidden.

### Requirement: Keep explicit skip and answer choices mutually exclusive

The app SHALL treat explicit skip as its own response state. Selecting skip SHALL clear existing choices. Selecting a regular choice or using Clear Response SHALL clear the skip while the response is editable. Marking the question for review SHALL preserve the current skip state.

#### Scenario: Change an existing response

- **WHEN** a learner selects skip after selecting one or more regular choices
- **THEN** the response contains `explicitly_skipped: true` with an empty answer list.
- **WHEN** the learner then selects a regular choice or clears the response
- **THEN** the app saves `explicitly_skipped: false` with the new answer list.

#### Scenario: Check a skipped quiz question

- **WHEN** a learner commits a quiz response with skip selected
- **THEN** the app saves the skip through the quiz answer flow and shows its checked state using the quiz's existing feedback rules.

### Requirement: Preserve explicit skips through resume and sync

The app SHALL send the selected skip state through the existing v3 answer PATCH or, for offline attempts, persist it locally and include it on the corresponding `offline_answers` item. The app SHALL restore saved skips when reopening online or offline attempts, including questions from another section. Missing or null answer flags SHALL be read as no explicit skip.

#### Scenario: Resume an online attempt

- **WHEN** the v3 answer list returns `explicitly_skipped: true` for a question with an empty answer list
- **THEN** the app restores the selected skip when displaying the question.

#### Scenario: Resume and sync an offline attempt

- **WHEN** a learner skips a question offline, closes and reopens the attempt, and later syncs it
- **THEN** the app restores the selected state and sends the latest skip and answer state for that question in the offline submission.

### Requirement: Identify explicitly skipped answers in review

The app SHALL identify explicitly skipped questions in attempt review using the stored flag. Review correctness, marks, and filters SHALL continue using their existing result rules.

#### Scenario: Review skipped and unanswered questions

- **WHEN** review includes an explicitly skipped question and an ordinary unanswered question
- **THEN** only the explicitly skipped question shows the localized skip label.

