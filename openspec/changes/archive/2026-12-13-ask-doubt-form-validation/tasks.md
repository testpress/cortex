## 1. Localization & Editor Error Support

- [x] 1.1 Add validation error strings for title, description, and category to `packages/core/lib/l10n/app_en.arb` and regenerate localizations (`flutter gen-l10n`).
- [x] 1.2 Add optional `errorText` parameter to `ForumEditorField` in `packages/discussions/lib/widgets/forum_composer.dart` to render an error border (`design.colors.error`) and `AppText.labelSmall` error message underneath.

## 2. Ask Doubt Form Submit-Time Validation

- [x] 2.1 Add `_titleError`, `_descriptionError`, and `_topicError` state fields to `_AskDoubtFormScreenState` in `packages/discussions/lib/screens/ask_doubt_form_screen.dart` and pass them to `AppTextField`, `ForumEditorField`, and below `HierarchicalTopicPicker`.
- [x] 2.2 Keep the Next button in `_actionBar` tappable (except while submitting/processing image) and implement `_validateForm()` on tap to populate inline errors when required fields are missing instead of opening the submit sheet or submitting.
- [x] 2.3 Clear `_titleError`, `_descriptionError`, and `_topicError` immediately when the user enters title text, edits description text or adds an attachment, or finalizes a topic.

## 3. Verification

- [x] 3.1 Add or update widget tests in `packages/discussions/test/` covering empty submit validation errors, error clearing on input, and image-only description validation.
- [x] 3.2 Run `flutter test` for `packages/discussions` and `flutter analyze` on modified files to verify all checks pass.
