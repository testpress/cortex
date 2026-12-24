## MODIFIED Requirements

### Requirement: On-card Solution Detail
The system SHALL display the detailed solution directly on the question card with full width containment for explanation media and mathematical equations.

#### Scenario: Reviewing for explanation
- **WHEN** the user views a question card
- **THEN** the card SHALL show:
  * Full Question Text HTML rendered correctly
  * User's Selected Answer (highlighted in red if wrong, green if right)
  * Correct Answer (highlighted in green)
  * Detailed Explanation (using the standard blue explanation block)
  * Percentage of users who answered correctly

#### Scenario: Reviewing explanation containing video or iframe
- **WHEN** the user views a question card whose explanation HTML contains a `<video>` or `<iframe>`
- **THEN** `.review-container`, `.question-text`, `.explanation-box`, and `.explanation-text` SHALL enforce `box-sizing: border-box` and `max-width: 100%` (with `min-width: 0` on `.option-text`) without introducing nested vertical scroll regions so embedded videos align inside the explanation container cleanly

#### Scenario: Reviewing explanation containing wide mathematical equations on narrow screens
- **WHEN** the user views a question card whose question, options, or explanation contain wide MathJax equations on a narrow phone screen
- **THEN** `.explanation-box` SHALL prevent content from bleeding past its borders (`overflow: hidden`), `.question-text`, `.option-text`, and `.explanation-text` SHALL provide a single horizontal scroll container (`overflow-x: auto; overflow-y: hidden`), and `.review-container mjx-container` SHALL reset `overflow-x: visible; max-width: none !important` so nested horizontal scrollbars are avoided
