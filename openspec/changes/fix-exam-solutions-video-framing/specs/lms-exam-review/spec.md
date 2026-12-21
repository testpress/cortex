## MODIFIED Requirements

### Requirement: On-card Solution Detail
The system SHALL display the detailed solution directly on the question card with full width containment for explanation media.

#### Scenario: Reviewing explanation containing video or iframe
- **WHEN** the user views a question card whose explanation HTML contains a `<video>` or `<iframe>`
- **THEN** `.review-container`, `.question-text`, `.explanation-box`, and `.explanation-text` SHALL enforce `box-sizing: border-box` and `max-width: 100%` (with `min-width: 0` on `.option-text` and `overflow-x: auto` on `.explanation-text`) so embedded videos align inside the explanation container without clipping wide equations
