## Why

Exam Solutions renders question directions, options, and explanation HTML (including uploaded HTML5 `<video>` explanations and embedded YouTube `<iframe>` videos) through `AppHtml` and `ReviewQuestionHtmlBuilder`. Currently:
- `AppHtml` applies `max-width: 100% !important; height: auto !important;` only to `img, iframe, table`, omitting `<video>`. Uploaded HTML5 `<video>` explanations render squished (~300x150) before playback and expand to their raw resolution (e.g. 1280px+) on play, overflowing `.explanation-box` and cropping off the right edge.
- `height: auto !important` without `width: 100%` or `aspect-ratio` collapses YouTube/embed `<iframe>` elements to a small 300x150 frame instead of filling the card width at 16:9.
- `AppHtml` unconditionally registers a `'MessageChannel'` JavaScript channel, overwriting `window.MessageChannel` inside embedded YouTube players (`TypeError: MessageChannel is not a constructor`).
- `AppHtml` does not configure Android WebView custom widget callbacks (`setCustomWidgetCallbacks`) or iOS inline playback settings, causing fullscreen video toggles to freeze/get stuck.

## What Changes

- Update `AppHtml` (`packages/core/lib/widgets/app_html.dart`) CSS and JavaScript (`setupMediaSizing()`) so both `<video>` and `<iframe>` fit 100% of container width cleanly without cropping, maintain aspect ratio (`height: auto` for `<video>` with `preload="metadata"`, `16 / 9` or explicit `width`/`height` ratio for `<iframe>`), and trigger `sendHeight()` on metadata load and resize.
- Update `AppHtml._setupController` to configure platform creation params (iOS inline media playback), wire Android fullscreen custom widget callbacks (`setCustomWidgetCallbacks` with a pure-Flutter `PageRouteBuilder` overlay and safe back/exit cleanup), and register the `'MessageChannel'` JS channel only when `widget.onMessage != null`.
- Update `ReviewQuestionHtmlBuilder` (`packages/exams/lib/screens/review_answer/widgets/review_question_html_builder.dart`) container CSS (`box-sizing: border-box`, `max-width: 100%`, `min-width: 0` on `.option-text`) to keep embedded media aligned inside `.explanation-box` and option containers.
- Add unit and widget tests in `packages/core/test/widgets/app_html_test.dart` and `packages/exams/test/screens/review_answer/widgets/review_question_html_builder_test.dart`.

## Capabilities

### Modified Capabilities
- `core-app-html-widget`: Responsive `<video>` and `<iframe>` sizing, metadata-driven height sync, conditional `MessageChannel` registration, and Android fullscreen custom view handling.
- `lms-exam-review`: Ensure `.explanation-box`, `.explanation-text`, `.question-text`, and `.option-text` enforce `box-sizing: border-box` and `max-width: 100%` containment for embedded solution videos.

## Impact

- `packages/core/lib/widgets/app_html.dart`: Responsive `<video>` / `<iframe>` CSS, `setupMediaSizing()` JS, conditional `MessageChannel`, platform creation params, and fullscreen overlay support.
- `packages/exams/lib/screens/review_answer/widgets/review_question_html_builder.dart`: Container width/box-sizing containment rules.
- `packages/core/test/widgets/app_html_test.dart` & `packages/exams/test/screens/review_answer/widgets/review_question_html_builder_test.dart`: Regression coverage.
