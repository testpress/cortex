# Custom Form Primitives

Shared, platform-neutral widgets in `packages/core/lib/widgets/custom_form/` exported from `package:core/core.dart` for dynamic forms (such as product checkout custom forms).

## Primitives

| Widget / Helper | File | Purpose |
|---|---|---|
| `CustomFormToggle` | `custom_form_toggle.dart` | Accessible checkbox toggle (`≥48×48dp` via `kCustomFormMinTouchTarget`) using `AppSemantics.checkbox`, `AppFocusable`, and `LucideIcons.square` / `LucideIcons.squareCheck`. |
| `CustomFormConsentLabel` | `custom_form_consent_label.dart` | Renders sanitized consent markup (`a` and `br` only; ignores `script`/`style`/`iframe`/`object`) as `Text.rich` with external `url_launcher` links and optional required `*`. Uses `package:html` directly because `core` has no lightweight inline HTML allowlist parser (`app_html_v2.dart` wraps full `HtmlWidget` layout). |
| `CustomFormSelectField` | `custom_form_select_field.dart` | Accessible searchable dropdown selector (`AppSemantics.dropdown`, `≥48dp` trigger, options, and clear `x` button) using `Design.of(context)` tokens and `LucideIcons`. |
| `pickCustomFormFile` / `validatePickedCustomFormFile` | `custom_form_file_picker.dart` | Platform file picker constrained to `CustomFormFileConstraints` (allowed extensions + `1 B`–`10 MB` size bounds) returning a sealed `CustomFormFilePickResult`. |
| `CustomFormUpload` / `CustomFormFileConstraints` | `custom_form_upload.dart` | Shared `({String name, Uint8List bytes})` upload typedef (also re-exported from `package:core/data/data.dart`), `kCustomFormMinTouchTarget = 48.0`, and backend-matching file validation constants. |

## Accessibility & Token Rules
- Every interactive control (toggle, dropdown trigger, option rows, clear `x` button) enforces `kCustomFormMinTouchTarget` (`48.0dp`) and wraps semantics with `AppSemantics`.
- Inline `<a>` links inside `CustomFormConsentLabel` use `TapGestureRecognizer` within `Text.rich`; callers MUST keep the surrounding consent row tappable at `≥48dp` height with an explicit checkbox control (`CustomFormToggle`).
- Never import `packages/profile` from `packages/courses` (or vice versa); reuse these shared primitives from `package:core/core.dart`.
