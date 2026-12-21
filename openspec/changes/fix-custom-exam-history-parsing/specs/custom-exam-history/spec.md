## MODIFIED Requirements

### Requirement: Resilient Custom Exam History Payload Parsing and Error Visibility
The system SHALL parse custom exam history attempt payloads defensively across all institutes regardless of legacy object or list variations, and SHALL log error details in debug builds via `dart:developer` `dev.log` when history loading fails or unexpected `questionnaires` payload shapes are ignored.

#### Scenario: Backend returns empty map or unknown-key map for questionnaires on an attempt
- **WHEN** `CustomExamAttemptDto.fromJson` receives `'questionnaires': {}` (or `null`) on an attempt item
- **THEN** parsing succeeds without throwing a `TypeError` and sets `questionnaires` to an empty list `[]`
- **WHEN** `CustomExamAttemptDto.fromJson` receives a non-empty `Map` without known questionnaire keys
- **THEN** it logs a diagnostic via `dev.log` in `kDebugMode` and defaults `questionnaires` to `[]`

#### Scenario: Backend returns serialized subject objects or bare-string fields inside a questionnaire
- **WHEN** `CustomExamQuestionnaireDto.fromJson` receives `subjects` entries as maps containing `'pk'` or `'id'` (for example `{'model': 'subjects.subject', 'pk': 814}`)
- **THEN** parsing extracts the integer subject ID (`814`) so Retake preserves subject selection
- **WHEN** `question_types` or `difficulty_levels` (or singular aliases) is a non-empty bare `String` (for example `'MCQ'`)
- **THEN** parsing wraps it into a single-element list (`['MCQ']`)

#### Scenario: Custom exam history screen receives a loading error in debug mode
- **WHEN** `customExamHistoryProvider` fails and `CustomExamHistoryScreen` renders its error state in debug mode (`kDebugMode`)
- **THEN** the error and stack trace are logged via `dev.log` alongside rendering the retry error view
