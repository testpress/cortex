# html-iframe-embed Specification

## Purpose
TBD - created by archiving change support-iframe-video-in-app-html-v2. Update Purpose after archive.
## Requirements
### Requirement: Inline Iframe Video Rendering
The `AppHtmlV2` widget SHALL detect `<iframe>` elements in HTML content and render them as inline, responsive embedded views without dropping the iframe or breaking the surrounding native text layout.

#### Scenario: Renders iframe as embedded responsive view
- **WHEN** HTML containing an `<iframe>` tag (such as a YouTube embed) is passed to `AppHtmlV2`
- **THEN** the iframe is rendered inline within a 16:9 aspect ratio container with rounded corners matching the design system
- **AND** the surrounding paragraphs, headings, and images continue to be rendered natively by Flutter

### Requirement: Secure and Error-Resistant Origin Handling
The embedded iframe viewer SHALL load iframe URLs using an authorized HTTPS base URL (configured via constructor `baseUrl`, `AppConfig.apiBaseUrl`, or defaulting to `https://www.testpress.in`) and unrestricted JavaScript mode to prevent origin mismatch errors (such as YouTube Error 153). Navigation guards SHALL validate `uri.host` matching against the base origin rather than prefix matching to prevent domain spoofing.

#### Scenario: Playing embedded YouTube video
- **WHEN** an iframe with `src="https://www.youtube.com/embed/..."` is rendered
- **THEN** the WebView initializes with a valid HTTPS origin
- **AND** the video player loads and plays inline without blocking or crashing

### Requirement: Scroll Interaction Stability
The inline iframe view SHALL support touch interactions for playback controls without seizing or locking the vertical scrolling gestures of the parent scroll view.

#### Scenario: Scrolling past an embedded video
- **WHEN** the user drags vertically outside or across the video embed in a scrollable view (e.g. `ProductDetailScreen`)
- **THEN** the parent scroll view scrolls smoothly without pointer deadlock

### Requirement: Navigation and Scheme Guardrails
The embedded iframe viewer SHALL intercept navigation requests to prevent unsupported OS schemes from crashing the WebView and prevent users from navigating away from the embedded lesson content.

#### Scenario: Unsupported scheme navigation (such as Android Intent)
- **WHEN** the user or embed triggers an external scheme navigation (e.g., `intent://`, `market://`, `vnd.youtube:`)
- **THEN** the navigation request is prevented
- **AND** the WebView does not display an `ERR_UNKNOWN_URL_SCHEME` error page

#### Scenario: Navigation away from the video embed
- **WHEN** the user clicks external links, channel links, or non-embed video links inside the player
- **THEN** navigation is permitted only if the request host matches the verified `baseUrl` host or YouTube with an allowed `/embed/` path
- **AND** navigation to arbitrary third-party hosts is prevented

### Requirement: Iframe Source Sanitization and Attribute Injection Defense
The embedded iframe viewer SHALL sanitize the iframe `src` URL before interpolating it into HTML to prevent attribute injection, script execution, or unexpected protocol execution.

#### Scenario: Normalizing protocol and validating URL
- **WHEN** a raw URL is normalized
- **THEN** only `http` or `https` schemes (or protocol-relative URLs converted to `https:`) are permitted
- **AND** invalid schemes (e.g. `javascript:`, `data:`) or malformed strings are rejected with an empty string or null

#### Scenario: Preventing attribute breakout in HTML template
- **WHEN** the sanitized URL is placed inside the HTML `<iframe src="...">` template
- **THEN** attribute delimiter characters (such as double quotes `"`, single quotes `'`, or HTML special characters `<`, `>`, `&`) are escaped or properly encoded via URI re-serialization so that markup or attribute injection is prevented

### Requirement: Immediate Inline Appearance
The embedded iframe viewer SHALL mount the player directly without blocking overlays or artificial delays so that video thumbnails and play controls appear immediately.

#### Scenario: Loading the video container
- **WHEN** the embedded iframe view is initialized
- **THEN** the webview is immediately visible without an artificial spinner overlay covering the player

### Requirement: YouTube Embed Related Video Restriction
The embedded iframe viewer SHALL enforce the `rel=0` query parameter on any YouTube embed URL before rendering to restrict end-screen recommendations to videos from the same channel. Existing query parameters SHALL be preserved, and duplicate `rel` parameters SHALL be avoided.

#### Scenario: Enforcing rel=0 on plain YouTube embed URL
- **WHEN** an iframe with `src="https://www.youtube.com/embed/dQw4w9WgXcQ"` is loaded
- **THEN** the URL is transformed to include `rel=0` (e.g. `https://www.youtube.com/embed/dQw4w9WgXcQ?rel=0`) before the iframe HTML is generated

#### Scenario: Preserving existing query parameters when appending rel=0
- **WHEN** an iframe with `src="https://www.youtube.com/embed/dQw4w9WgXcQ?start=30&autoplay=1"` is loaded
- **THEN** existing query parameters are preserved and `rel=0` is merged (e.g. `https://www.youtube.com/embed/dQw4w9WgXcQ?start=30&autoplay=1&rel=0`)

#### Scenario: Overriding existing rel parameter or idempotent handling
- **WHEN** an iframe with `src="https://www.youtube.com/embed/dQw4w9WgXcQ?rel=1"` or already containing `rel=0` is loaded
- **THEN** the `rel` parameter is set to `0` without duplicating parameters

#### Scenario: Non-YouTube URLs remain untouched
- **WHEN** an iframe with a non-YouTube URL (e.g. `https://player.vimeo.com/video/12345`) is loaded
- **THEN** the URL is not modified by YouTube embed parameter rules

