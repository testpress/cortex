# webview-lesson-viewer Specification

## Purpose
TBD - created by archiving change integrate-lesson-detail-ui. Update Purpose after archive.
## Requirements
### Requirement: Single-Root HTML Rendering
All rich-text and embed contents MUST be rendered through a unified `WebView` to ensure layout fidelity for iframes and complex HTML.

#### Scenario: Rendering HTML Notes
- **WHEN** A lesson has type `notes`
- **THEN** The content is rendered inside a WebView with CSS injected to match the app's primary typography.

#### Scenario: Rendering Video Embeds
- **WHEN** A lesson has type `embedContent`
- **THEN** The WebView player is used instead of the native DRM player.

### Requirement: External Hyperlink Delegation
The `LessonWebView` SHALL intercept top-level (`isMainFrame == true`) HTTP and HTTPS navigation requests and delegate them via `url_launcher` in in-app browser mode (`LaunchMode.inAppBrowserView`), while preventing internal WebView navigation. Subframe navigations (`isMainFrame == false`) for HTTP/HTTPS iframe embeds SHALL be permitted to load internally.

#### Scenario: Tapping external hyperlink in notes
- **WHEN** the user taps an `http` or `https` link in lesson notes (`isMainFrame == true`)
- **THEN** navigation is intercepted with `NavigationDecision.prevent`
- **AND** the URL is launched via `LaunchMode.inAppBrowserView`

#### Scenario: Loading embedded iframe content in notes
- **WHEN** an embedded `<iframe>` with an `http` or `https` URL is loaded (`isMainFrame == false`)
- **THEN** navigation is permitted with `NavigationDecision.navigate` without delegating to `url_launcher`

#### Scenario: Direct URL lesson loading
- **WHEN** `LessonWebView` is configured with an initial `url` parameter
- **THEN** navigation to URLs on the same host as `initialUrl` is permitted with `NavigationDecision.navigate` to support server redirects and normalized paths

#### Scenario: HTML string content with default base URL
- **WHEN** `LessonWebView` renders HTML content using `defaultBaseUrl` as origin
- **THEN** navigation requests matching the `defaultBaseUrl` host are permitted with `NavigationDecision.navigate` without delegating to `url_launcher`

### Requirement: Responsive Table Layout
The `LessonWebView` SHALL apply responsive CSS to HTML tables so wide data tables do not overflow the viewport or cause horizontal clipping of page margins.

#### Scenario: Rendering wide tables in lesson notes
- **WHEN** HTML content containing a `<table>` is rendered in `LessonWebView`
- **THEN** the table is styled with `max-width: 100%`, `display: block`, and `overflow-x: auto`
- **AND** the table permits horizontal scrolling without breaking the surrounding screen padding

### Requirement: YouTube Iframe Embed Sanitization in HTML Content
The `LessonWebView` SHALL intercept YouTube iframe `src` URLs in HTML lesson content (e.g., notes and `embedContent`) during HTML styling and ensure the `rel=0` query parameter is present to restrict end-screen suggestions to the same channel. Sanitization targets quoted `src` attributes (`src="..."` or `src='...'`) on `<iframe>` elements; unquoted `src` attributes or lazy-loaded `data-src` attributes are not modified.

#### Scenario: Injecting rel=0 into YouTube embed iframe in lesson HTML
- **WHEN** lesson HTML containing `<iframe src="https://www.youtube.com/embed/xyz"></iframe>` is rendered
- **THEN** the iframe source URL is modified to `https://www.youtube.com/embed/xyz?rel=0`

#### Scenario: Preserving existing parameters with HTML entities in lesson HTML
- **WHEN** lesson HTML contains an iframe source with query parameters and HTML entities (e.g. `src="https://www.youtube.com/embed/xyz?start=15&amp;autoplay=1"`)
- **THEN** `rel=0` is appended while preserving all other query parameters properly decoded/encoded

#### Scenario: Idempotent rel=0 injection in lesson HTML
- **WHEN** lesson HTML contains an iframe source that already has `rel=0` or `rel=1`
- **THEN** `rel=0` is preserved or updated without duplicate query keys

#### Scenario: Symmetrical attribute quote handling in lesson HTML
- **WHEN** lesson HTML contains an iframe source wrapped in single quotes (e.g. `<iframe src='https://www.youtube.com/embed/xyz'></iframe>`)
- **THEN** `rel=0` is appended and the single-quote attribute delimiters are preserved symmetrically

### Requirement: Outbound YouTube Navigation Suppression
The `LessonWebView` SHALL intercept top-level navigation requests targeting YouTube hosts (`youtube.com`, `youtube-nocookie.com`, `youtu.be`) as well as third-party sharing intents containing YouTube payloads (such as sharing to WhatsApp, Facebook, Reddit, or Twitter from the embed share dialog) and prevent them without delegating to `url_launcher`, ensuring learners cannot navigate out of the lesson embed. Because suppression is host-based, direct anchor links (`<a href="...">`) to `youtube.com` or `youtu.be` in lesson HTML are also silently suppressed rather than opening externally. Non-YouTube external links (e.g., Google Meet, Zoom, Drive) SHALL continue to be delegated to `url_launcher`.

#### Scenario: Blocking outbound YouTube navigation in lesson webview
- **WHEN** a navigation request targeting a YouTube host (e.g. `https://www.youtube.com/watch?v=123` or `https://youtu.be/123`) occurs with `isMainFrame == true`
- **THEN** navigation is intercepted with `NavigationDecision.prevent`
- **AND** `url_launcher` is NOT invoked

#### Scenario: Blocking player share intents to third-party apps
- **WHEN** a navigation request targets a third-party share endpoint embedding a YouTube link (e.g. `api.whatsapp.com/send?text=https://youtu.be/...` or `facebook.com/dialog/share?...`)
- **THEN** navigation is intercepted with `NavigationDecision.prevent`
- **AND** `url_launcher` is NOT invoked

#### Scenario: Preserving external link delegation for non-YouTube URLs
- **WHEN** a navigation request targeting a non-YouTube external host (e.g. `https://meet.google.com/abc-xyz` or an article like `https://example.com/article?source=youtube.com`) occurs with `isMainFrame == true`
- **THEN** navigation is intercepted with `NavigationDecision.prevent`
- **AND** `url_launcher` is invoked in `LaunchMode.inAppBrowserView`

### Requirement: Subframe YouTube Navigation Filtering
The `LessonWebView` SHALL allow YouTube `/embed/` iframe subframes (`isMainFrame == false` with a YouTube host and path starting with `/embed/`) to load inline, while intercepting and preventing subframe navigation requests targeting third-party social share endpoints containing YouTube payloads or non-`/embed/` YouTube URLs without delegating to `url_launcher`.

#### Scenario: Allowing YouTube /embed/ iframe subframes
- **WHEN** a subframe navigation request (`isMainFrame == false`) targets a YouTube `/embed/` URL
- **THEN** navigation is allowed with `NavigationDecision.navigate`
- **AND** `url_launcher` is NOT invoked

#### Scenario: Blocking social share intents in subframes
- **WHEN** a subframe navigation request (`isMainFrame == false`) targets a social share host embedding a YouTube link
- **THEN** navigation is intercepted with `NavigationDecision.prevent`
- **AND** `url_launcher` is NOT invoked

#### Scenario: Blocking non-embed YouTube targets in subframes
- **WHEN** a subframe navigation request (`isMainFrame == false`) targets a non-`/embed/` YouTube URL
- **THEN** navigation is intercepted with `NavigationDecision.prevent`
- **AND** `url_launcher` is NOT invoked

