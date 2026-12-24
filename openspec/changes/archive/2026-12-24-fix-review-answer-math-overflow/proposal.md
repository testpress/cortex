## Why

On narrow phone viewports, long MathJax equations in the Review Answers explanation block (and question/option HTML) render wider than `.explanation-box`, paint past its right border, and get clipped by `AppHtml`'s `body { overflow: hidden; }`, cutting off solution steps above the video player.

## What Changes

- Update `AppHtml.buildHtmlDocument` (`packages/core/lib/widgets/app_html.dart`) so `#content` uses `display: block; width: 100%; max-width: 100%; box-sizing: border-box;` (preventing inline-block expansion), `mjx-container` is constrained with `max-width: 100% !important; overflow-x: auto; overflow-y: hidden;`, and `fitEquationsToWidth()` runs on MathJax `pageReady`, `cleanAll()`, and `sendHeight()` to proportionally scale overflowing `<mjx-container>` formulas down to at least `50%` so they fit cleanly on narrow screens while keeping horizontal scroll fallback for ultra-wide formulas.
- Update `ReviewQuestionHtmlBuilder._css` (`packages/exams/lib/screens/review_answer/widgets/review_question_html_builder.dart`) so `.explanation-box` clips border bleed (`overflow: hidden`) and `.explanation-text`, `.question-text`, and `.option-text` contain wide content cleanly (`overflow-x: auto; overflow-y: hidden`).
- Add unit tests in `packages/core/test/widgets/app_html_test.dart` and `packages/exams/test/screens/review_answer/widgets/review_question_html_builder_test.dart`.

## Capabilities

### Modified Capabilities
- `core-app-html-widget`: Responsive MathJax equation scaling (`fitEquationsToWidth`) and container-bounded horizontal overflow handling in `AppHtml`.
- `lms-exam-review`: Bounded explanation/question/option containers in `ReviewQuestionHtmlBuilder` preventing wide math formulas from bleeding past card borders or clipping on phones.

## Impact

- `packages/core/lib/widgets/app_html.dart`
- `packages/core/test/widgets/app_html_test.dart`
- `packages/exams/lib/screens/review_answer/widgets/review_question_html_builder.dart`
- `packages/exams/test/screens/review_answer/widgets/review_question_html_builder_test.dart`
