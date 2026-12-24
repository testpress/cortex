## ADDED Requirements

### Requirement: Responsive MathJax Equation Sizing and Containment
`AppHtml` SHALL constrain `#content` as a `display: block` container capped at `100%` width, proportionally scale overflowing MathJax `<mjx-container>` elements to fit their enclosing block container down to a readable `50%` minimum scale via two-pass `fitEquationsToWidth()` measurement on MathJax ready, clean-up, and resize events, and apply `max-width: 100% !important` with `overflow-x: auto` and `overflow-y: hidden` on `mjx-container` so equations never clip silently on narrow viewports.

#### Scenario: Wide MathJax equation renders on a narrow phone viewport
- **WHEN** `AppHtml` renders HTML containing MathJax equations wider than the enclosing block container
- **THEN** `fitEquationsToWidth()` scales `<mjx-container>` `font-size` proportionally (clamped at `50%` minimum, compensating via a second width pass for WebView minimum font rounding on superscripts) and re-emits document height via `sendHeight()` without triggering a resize loop
- **AND** CSS constrains `mjx-container` to `max-width: 100% !important` with `overflow-x: auto` and `overflow-y: hidden` so ultra-wide expressions remain scrollable instead of truncated
