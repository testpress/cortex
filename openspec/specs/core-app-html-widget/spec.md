# core-app-html-widget Specification

## Purpose
TBD - created by archiving change core-app-html-widget. Update Purpose after archive.
## Requirements
### Requirement: Premium HTML Rendering via WebView
The core package SHALL provide an `AppHtml` widget that leverages `webview_flutter` to render complex HTML, MathJax equations, tables, and custom CSS styles with fully clean static analysis and zero unreferenced internal members.

#### Scenario: Renders HTML in WebView
- **WHEN** the `AppHtml` widget is rendered with HTML data
- **THEN** it initializes a `WebViewController`, loads the HTML content, and displays it in a WebView widget with support for JavaScript execution

### Requirement: Dynamic Height Scaling
The `AppHtml` widget SHALL automatically compute and adjust its height dynamically based on the rendered HTML content height.

#### Scenario: Adjusts height on content changes
- **WHEN** the HTML page is finished loading or resizing
- **THEN** a `ResizeObserver` detects the height of the document content and propagates the height update back to the Flutter widget, updating its height constraints dynamically

### Requirement: Javascript Message Channel Support
The `AppHtml` widget SHALL support receiving arbitrary string messages from the WebView javascript execution environment via `MessageChannel` when an `onMessage` callback is configured, without clobbering the browser's native `window.MessageChannel` constructor when `onMessage` is omitted.

#### Scenario: Receiving a message from Javascript
- **WHEN** `AppHtml` is created with a non-null `onMessage` callback and Javascript calls `MessageChannel.postMessage("some data")`
- **THEN** the `AppHtml` widget triggers its `onMessage` callback, providing the message string to its parent widget

#### Scenario: Preserving native MessageChannel when onMessage is null
- **WHEN** `AppHtml` is created without an `onMessage` callback
- **THEN** the `'MessageChannel'` JavaScript channel is not registered on the `WebViewController`, preserving `window.MessageChannel` for embedded players such as YouTube

### Requirement: Responsive Embedded Video and Iframe Framing
`AppHtml` SHALL constrain `<video>` and `<iframe>` elements to 100% of the `#content` width while preserving aspect ratio and syncing container height via `HeightChannel` on metadata load and resize.

#### Scenario: Uploaded HTML5 video renders without horizontal clipping
- **WHEN** `AppHtml` renders HTML containing a `<video>` element (before play, after metadata loads, and during playback)
- **THEN** the `<video>` element uses `width: 100% !important`, `max-width: 100% !important`, `height: auto !important`, and `object-fit: contain`
- **AND** `setupMediaSizing()` sets `preload = 'metadata'` when unset/none and calls `sendHeight()` on `loadedmetadata` and `resize`

#### Scenario: Embedded YouTube iframe renders at full container width with 16:9 framing
- **WHEN** `AppHtml` renders HTML containing an `<iframe>` element
- **THEN** the `<iframe>` uses `width: 100% !important`, `max-width: 100% !important`, and `aspect-ratio: 16 / 9` (or its explicit positive numeric `width`/`height` attribute ratio) instead of collapsing to 300x150

### Requirement: Fullscreen Media Playback Support
`AppHtml` SHALL configure platform media parameters and Android custom widget fullscreen callbacks so entering and exiting fullscreen on embedded players does not freeze or get stuck.

#### Scenario: Entering and exiting fullscreen on Android WebView
- **WHEN** an embedded `<video>` or `<iframe>` player enters fullscreen on Android WebView (`AndroidWebViewController.setCustomWidgetCallbacks`)
- **THEN** `AppHtml` presents the custom fullscreen widget in a dedicated pure-Flutter route and dismisses cleanly when either the player calls `onHideCustomWidget` or the user navigates back

### Requirement: Responsive MathJax Equation Sizing and Containment
`AppHtml` SHALL constrain `#content` as a `display: block` container capped at `100%` width, proportionally scale overflowing MathJax `<mjx-container>` elements to fit their enclosing block container down to a readable `50%` minimum scale via two-pass `fitEquationsToWidth()` measurement on MathJax ready, clean-up, and resize events, and apply `max-width: 100% !important` with `overflow-x: auto` and `overflow-y: hidden` on `mjx-container` so equations never clip silently on narrow viewports.

#### Scenario: Wide MathJax equation renders on a narrow phone viewport
- **WHEN** `AppHtml` renders HTML containing MathJax equations wider than the enclosing block container
- **THEN** `fitEquationsToWidth()` scales `<mjx-container>` `font-size` proportionally (clamped at `50%` minimum, compensating via a second width pass for WebView minimum font rounding on superscripts) and re-emits document height via `sendHeight()` without triggering a resize loop
- **AND** CSS constrains `mjx-container` to `max-width: 100% !important` with `overflow-x: auto` and `overflow-y: hidden` so ultra-wide expressions remain scrollable instead of truncated

