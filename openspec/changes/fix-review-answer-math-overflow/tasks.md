## 1. Core AppHtml Equation Scaling & Containment

- [x] 1.1 Update `#content` and `mjx-container` CSS and add idempotent `fitEquationsToWidth()` scaling (wired into `cleanAll()`, `MathJax.startup.pageReady`, and `sendHeight()`) in `packages/core/lib/widgets/app_html.dart`.

## 2. Review Answers HTML Containment

- [x] 2.1 Update `.question-text`, `.option-text`, `.explanation-box`, and `.explanation-text` CSS in `packages/exams/lib/screens/review_answer/widgets/review_question_html_builder.dart` to contain wide equations within borders without clipping or vertical nested scrolling.

## 3. Verification

- [x] 3.1 Add tests in `packages/core/test/widgets/app_html_test.dart` and `packages/exams/test/screens/review_answer/widgets/review_question_html_builder_test.dart`.
- [x] 3.2 Run `dart format`, `flutter analyze`, and unit/widget tests across `packages/core` and `packages/exams`, then verify questions 9 and 15 on the testing phone.
