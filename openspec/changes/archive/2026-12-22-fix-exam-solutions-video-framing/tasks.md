## 1. Responsive Video & Iframe Framing in AppHtml and ReviewQuestionHtmlBuilder

- [x] 1.1 Update CSS and JS (`setupMediaSizing()`) in `packages/core/lib/widgets/app_html.dart` so `<video>` and `<iframe>` fill 100% width with proper aspect ratios and `loadedmetadata` / `resize` height sync.
- [x] 1.2 Update `AppHtml._setupController` in `packages/core/lib/widgets/app_html.dart` to configure platform creation params, register Android `setCustomWidgetCallbacks` with a pure-Flutter fullscreen route, and register `'MessageChannel'` only when `widget.onMessage != null`.
- [x] 1.3 Update container containment CSS in `packages/exams/lib/screens/review_answer/widgets/review_question_html_builder.dart` for `.review-container`, `.question-text`, `.explanation-box`, `.explanation-text`, and `.option-text`.

## 2. Tests & Verification

- [x] 2.1 Add regression tests in `packages/core/test/widgets/app_html_test.dart` covering `<video>` / `<iframe>` CSS, `setupMediaSizing()`, and conditional `'MessageChannel'` registration.
- [x] 2.2 Add regression test in `packages/exams/test/screens/review_answer/widgets/review_question_html_builder_test.dart` covering explanation container CSS bounds.
- [x] 2.3 Run `dart format`, `flutter analyze`, and `flutter test` on the affected packages/tests.
