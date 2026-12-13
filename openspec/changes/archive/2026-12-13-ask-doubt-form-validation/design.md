## Context

`AskDoubtFormScreen` (`packages/discussions/lib/screens/ask_doubt_form_screen.dart`) currently gates submission by computing `canSubmit` and passing `null` to the primary **Next** `AppButton`'s `onPressed` callback when any required field is empty. As a result, users who tap or look at the disabled button get no inline feedback explaining which fields are required.

`AppTextField` (`packages/core/lib/widgets/app_text_field.dart`) already supports an `errorText` property that renders a `design.colors.error` border and `AppText.labelSmall` error message underneath. `ForumEditorField` (`packages/discussions/lib/widgets/forum_composer.dart`) does not yet have an `errorText` property.

## Goals / Non-Goals

**Goals:**
- Provide clear submit-time inline validation on the Ask Doubt form for Title, Description, and Category.
- Match the existing form validation UX used elsewhere in the app (e.g., `EditProfileScreen`), where tapping the primary action validates all fields and displays inline errors.
- Clear each field's error immediately when the user provides valid input for that field.
- Keep `ForumEditorField` visually consistent with `AppTextField` when displaying an error state.

**Non-Goals:**
- Blur/focus-loss validation when moving between fields (explicitly deferred in favor of submit-time validation, avoiding false positives when tapping rich-text toolbar buttons).
- Changing validation rules for other forum/reply composers that use `ForumEditorField`.

## Decisions

1. **Submit-time validation with always-enabled Next button**:
   - *Decision*: Keep the **Next** button in `_actionBar` enabled (with no visual disabled cue for incomplete fields; disabled only while `_isSubmitting` or `_isProcessingImage` is true) and run `_validateForm()` on tap before proceeding to `_submitDoubt` or opening `_SubmitOptionsSheet`.
   - *Rationale*: Matches `EditProfileScreen` and web form behavior; gives users immediate feedback on why submission cannot proceed instead of a silent disabled button.
   - *Alternative considered*: Validating on `FocusNode` blur. Rejected because tapping `ForumEditorToolbar` buttons shifts focus and would prematurely trigger errors on the rich-text editor.

2. **Add optional `errorText` parameter to `ForumEditorField`**:
   - *Decision*: Add `final String? errorText;` to `ForumEditorField` in `packages/discussions/lib/widgets/forum_composer.dart`, wrapping the existing bordered container in a `Column(crossAxisAlignment: CrossAxisAlignment.start)` and rendering `design.colors.error` border + `AppText.labelSmall(errorText!, color: design.colors.error)` below when non-null.
   - *Rationale*: Reuses the exact visual pattern of `AppTextField` without breaking existing `ForumEditorField` callers.

3. **Clear errors on field change**:
   - *Decision*: In `_titleController` listener, `_quillController` listener, image attachment addition, and `onTopicFinalized`, clear the corresponding error (`_titleError`, `_descriptionError`, `_topicError`) if it is currently non-null and the field now satisfies its requirement.
   - *Rationale*: Prevents stale red borders/messages once the user corrects a field.

4. **Inline topic error below `HierarchicalTopicPicker`**:
   - *Decision*: Display `_topicError` via `AppText.labelSmall` below `HierarchicalTopicPicker` if `_isTopicFinalized` is false on submit.
   - *Rationale*: Since **Next** is now always tappable, tapping it with title and description filled but no topic selected must explain why it cannot proceed.

## Risks / Trade-offs

- **Localization**: Adding new `app_en.arb` keys means non-English `.arb` files will fall back to English until translated. -> Mitigation: Follow standard `flutter gen-l10n` workflow so `AppLocalizations` compiles cleanly across all locales.
- **Scroll visibility**: On smaller screens, tapping **Next** might leave an error above the fold if the user scrolled down. -> Mitigation: Keep error messages concise and directly under each field; scrolling to the first error can be added later if needed.
