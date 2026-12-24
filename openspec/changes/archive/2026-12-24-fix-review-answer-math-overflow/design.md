## Context

`ReviewAnswerDetailScreen` displays each question card via `ReviewQuestionCard` and `AppHtml` (WebView + MathJax v3 CHTML). On tablets, wide screens leave plenty of horizontal room inside `.explanation-box`, whereas on narrow phones (`~248px` inner box width after card and explanation padding), MathJax CHTML equations wider than the box paint past `.explanation-box`'s right border and are sliced by `body { overflow: hidden; }`.

## Goals / Non-Goals

**Goals:**
- Fit wide MathJax equations cleanly inside narrow phone screen widths (`AppHtml`) so students can read the full equation without truncation.
- Guarantee content never paints outside `.explanation-box` or clips silently (`ReviewQuestionHtmlBuilder` + `AppHtml`), providing smooth horizontal scroll fallback if an ultra-wide equation stays wider than the `60%` minimum scale.
- Run equation fitting idempotently even if MathJax resolves after the 1000ms `signalReady` timeout, without triggering `ResizeObserver` loops or nested vertical scrollbars.

**Non-Goals:**
- Changing native-rendered `AppHtmlV2` (which already wraps/scrolls equations natively in Flutter).
- Changing Review Answers card padding or video player layout from PR `#490`.

## Decisions

1. **Proportional MathJax font-size scaling in `AppHtml` (`fitEquationsToWidth()`):**
   - MathJax v3 CHTML lays out all `<mjx-container>` dimensions in `em` units relative to `<mjx-container>`'s `font-size`. Scaling `mjx.style.fontSize` down proportionally (`max(0.50, (availableWidth - 6) / naturalWidth) * 100%`, with a second pass checking rendered width for WebView superscript minimum-font rounding) shrinks both visual width and layout box dimensions cleanly while recalculating WebView height accurately via `sendHeight()`.
   - Record `mjx.dataset.fittedWidth` for the parent container width so repeated `ResizeObserver` callbacks are strictly idempotent and never cause feedback loops.
   - Invoke `fitEquationsToWidth()` inside `MathJax.startup.pageReady` (followed by `sendHeight()`) as well as `cleanAll()` / `sendHeight()`, ensuring slow-loading MathJax CDN responses still scale properly after the 1000ms fallback timeout.
2. **Containment CSS in `AppHtml` & `ReviewQuestionHtmlBuilder`:**
   - Change `#content` in `AppHtml` from `display: inline-block` to `display: block; max-width: 100%; box-sizing: border-box;` and constrain `mjx-container` (`max-width: 100% !important; overflow-x: auto; overflow-y: hidden`).
   - Add `overflow: hidden` on `.explanation-box` and `overflow-x: auto; overflow-y: hidden` on `.question-text`, `.option-text`, and `.explanation-text` in `ReviewQuestionHtmlBuilder._css`.
