## Why

On the Ask Doubt form, the Next button is currently disabled until all required fields are filled, so users receive no inline validation feedback explaining why they cannot proceed. Adding submit-time inline validation for the title, description, and category fields brings parity with the web experience and other forms in the app.

## What Changes

- Keep the Ask Doubt form's Next button tappable instead of disabling it when fields are incomplete.
- Validate required fields when the user taps Next:
  - **Title** (`What is your doubt about?`): show a red border and inline error message when empty.
  - **Description** (`Explain in detail about your doubt`): show a red border and inline error message when both plain-text content and image attachments are empty.
  - **Category** (`HierarchicalTopicPicker`): show an inline error message when no topic is finalized.
- Clear each field's inline error immediately when the user provides input (typing into the title, editing the description or attaching an image, or finalizing a topic).
- Add `errorText` display support to `ForumEditorField` so the rich-text editor can render an error border and error message matching `AppTextField`.
- Add localized validation error strings to `app_en.arb` (and generated localizations).

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `doubts-compose-ui`: Replace passive disabled-button gating on the doubt composition form with submit-time inline validation errors for empty title, empty description/attachments, and unfinalized topic selection.

## Impact

- `packages/discussions/lib/screens/ask_doubt_form_screen.dart`: Form validation state, submit tap handling, and error clearing on input.
- `packages/discussions/lib/widgets/forum_composer.dart`: Optional `errorText` prop on `ForumEditorField`.
- `packages/core/lib/l10n/app_en.arb` and generated localization files in `packages/core/lib/generated/l10n/`.
- Widget tests in `packages/discussions/test/`.
