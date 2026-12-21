## MODIFIED Requirements

### Requirement: Resilient Custom Exam History Payload Parsing and Error Visibility
The system SHALL parse custom exam history attempt payloads defensively across all institutes regardless of legacy object or list variations, and SHALL log error details in debug builds when history loading fails.

#### Scenario: Backend returns empty map for questionnaires on an attempt
- **WHEN** `CustomExamAttemptDto.fromJson` receives `'questionnaires': {}` (or `null`) on an attempt item
- **THEN** parsing succeeds without throwing a `TypeError` and sets `questionnaires` to an empty list `[]`

#### Scenario: Backend returns serialized subject objects inside a questionnaire
- **WHEN** `CustomExamQuestionnaireDto.fromJson` receives `subjects` entries as maps containing `'pk'` or `'id'` (for example `{'model': 'subjects.subject', 'pk': 814}`)
- **THEN** parsing extracts the integer subject ID (`814`) so Retake preserves subject selection

#### Scenario: Custom exam history screen receives a loading error in debug mode
- **WHEN** `customExamHistoryProvider` fails and `CustomExamHistoryScreen` renders its error state in debug mode (`kDebugMode`)
- **THEN** the error and stack trace are logged via `debugPrint` alongside rendering the retry error view
