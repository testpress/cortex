# lesson-pdf-playback Specification Delta

## ADDED Requirements

### Requirement: PDF AI Chat and AI Quiz Access
The system SHALL expose AI Chat (`Ask AI`) and AI Quiz (`MCQ`) tabs in the PDF lesson viewer when the PDF lesson has AI enabled and its LearnLens asset processing is completed (`isAiEnabled == true`, `canEnableLearnlensAi == true`, and `learnlensAssetStatus` is `"Completed"`).

#### Scenario: AI disabled or PDF asset not processed
- **WHEN** a PDF lesson is opened with `isAiEnabled: false`, `canEnableLearnlensAi: false`, or `learnlensAssetStatus` not `"Completed"`
- **THEN** the PDF viewer SHALL render only the PDF document without AI Chat or AI Quiz tabs.

#### Scenario: AI enabled and PDF asset processed
- **WHEN** a PDF lesson is opened with `isAiEnabled: true`, `canEnableLearnlensAi: true`, and `learnlensAssetStatus: "Completed"`
- **THEN** the PDF viewer SHALL display tabs for `PDF`, `Ask AI`, and `MCQ`
- **AND** switching to `Ask AI` SHALL display `AITab` with a PDF-appropriate greeting
- **AND** switching to `MCQ` SHALL display `VideoMcqTab` with PDF-appropriate subtitle and empty-state copy, wired to the MCQ filter options sheet.

#### Scenario: Ask Doubt FAB suppression on AI tabs
- **WHEN** helpdesk is enabled on an AI-available PDF lesson
- **THEN** the `AskDoubtFab` SHALL be visible on the `PDF` tab and hidden when `Ask AI` or `MCQ` is active.
