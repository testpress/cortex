## MODIFIED Requirements

### Requirement: Javascript Message Channel Support
The `AppHtml` widget SHALL support receiving arbitrary string messages from the WebView javascript execution environment via `MessageChannel` when an `onMessage` callback is configured, without clobbering the browser's native `window.MessageChannel` constructor when `onMessage` is omitted.

#### Scenario: Receiving a message from Javascript
- **WHEN** `AppHtml` is created with a non-null `onMessage` callback and Javascript calls `MessageChannel.postMessage("some data")`
- **THEN** the `AppHtml` widget triggers its `onMessage` callback, providing the message string to its parent widget

#### Scenario: Preserving native MessageChannel when onMessage is null
- **WHEN** `AppHtml` is created without an `onMessage` callback
- **THEN** the `'MessageChannel'` JavaScript channel is not registered on the `WebViewController`, preserving `window.MessageChannel` for embedded players such as YouTube

## ADDED Requirements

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
