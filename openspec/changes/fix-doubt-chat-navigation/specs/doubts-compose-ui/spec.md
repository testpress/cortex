## MODIFIED Requirements

### Requirement: Doubt Composition Form
The system SHALL provide a screen for users to compose and submit new academic doubts.
- **Fields**: Title (Plain Text), Category (Hierarchical Topic selection), and Question Content (Rich Text).
- **Validation**: The primary submit action SHALL remain tappable without a visual disabled cue when fields are incomplete (it SHALL be disabled only while submitting or processing an image). Tapping it SHALL validate that Title, Question Content (text or at least one attachment), and Category are all provided. When any required field is missing, the system SHALL NOT submit and SHALL display an inline error message (and error border on text/editor fields) for each missing field. Each field's inline error SHALL clear as soon as the user provides valid input for that field.
- **Navigation (Success)**: Upon successful submission, the system SHALL display a success toast and replace the doubt composition route with the newly created doubt's detail route (`/home/discussions/doubts/<id>`).
- **Navigation (Failure)**: Upon a submission error, the system SHALL keep the doubt composition form open, reset submission state so the user can retry without losing input, and display an error toast message.
- **Submission Routing**: When AI doubts are enabled (`enableAiDoubt` is true), tapping submit SHALL present the user with a choice between AI and Mentor routing. When AI doubts are disabled (`enableAiDoubt` is false), the system SHALL bypass the options sheet and immediately submit the query as a Mentor doubt.

#### Scenario: Submitting a valid doubt successfully
- **GIVEN** the user has entered a title, selected a category, and provided content
- **WHEN** the user submits the doubt and the API responds successfully
- **THEN** the system SHALL replace `/home/discussions/doubts/ask` with `/home/discussions/doubts/<newDoubtId>` without pushing from a popped `BuildContext`
- **AND** pressing back from the detail screen SHALL return to the screen prior to the form

#### Scenario: Submitting a doubt fails
- **GIVEN** the user submits the doubt
- **WHEN** the API responds with an error
- **THEN** the system SHALL keep the form open with the user's input intact, clear the submitting state, and show an error toast message
