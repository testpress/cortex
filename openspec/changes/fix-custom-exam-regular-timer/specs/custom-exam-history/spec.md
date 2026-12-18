## MODIFIED Requirements

### Requirement: Custom Exam History Mode and Action Payloads
The system SHALL parse `exam_mode` and questionnaire `subjects` on history items and forward accurate attempt payloads on Resume, Retake, and Review.

#### Scenario: Resuming an in-progress attempt from History
- **WHEN** a learner selects "Resume" on an in-progress custom exam attempt
- **THEN** navigation passes `AttemptDto` (`toAttemptDto()`) via `extra` and sets `isQuizMode=${item.isQuizMode}` (defaulting missing `exam_mode` to `'quiz'`)

#### Scenario: Retaking a completed attempt from History
- **WHEN** a learner confirms "Retake" on a completed custom exam attempt
- **THEN** the generation request preserves `testMode` (`item.effectiveExamMode`, defaulting missing `exam_mode` to `'quiz'`) and each questionnaire's `subjects`, and navigates using `attempt.activeId` and `isQuizMode`

#### Scenario: Reviewing a completed attempt from History
- **WHEN** a learner opens "Review" for a completed custom exam attempt
- **THEN** navigation passes `ReviewRoutePayload` with `item.toAttemptDto()` and localized title
