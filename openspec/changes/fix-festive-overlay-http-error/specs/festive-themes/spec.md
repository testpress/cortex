## MODIFIED Requirements

### Requirement: Video Player Backend Overlay
When `festiveCampaignProvider` resolves a valid HTTPS `videoPlayerOverlayUrl`, `CustomVideoPlayer` SHALL display a non-interactive transparent `WebViewWidget` overlay (`IgnorePointer` + `ExcludeSemantics`) loading that URL without blocking player controls or failing playback on overlay errors.

#### Scenario: Video player renders transparent overlay URL when active
- **WHEN** `CustomVideoPlayer` renders with a valid HTTPS `videoPlayerOverlayUrl` and `WebViewPlatform` is available
- **THEN** `FestiveVideoOverlay` loads the URL with a transparent background inside an `IgnorePointer` + `ExcludeSemantics` container over the player and reveals itself only when `[data-festive-video]` is present

#### Scenario: Video player keeps overlay visible on secondary resource HTTP errors
- **WHEN** `FestiveVideoOverlay` loads the overlay page successfully and a secondary resource request (such as `/favicon.ico`) fails with an HTTP error
- **THEN** `FestiveVideoOverlay` ignores the secondary HTTP error and remains visible

#### Scenario: Video player hides overlay on null, non-HTTPS URL, or overlay-page load error
- **WHEN** `videoPlayerOverlayUrl` is `null`, non-HTTPS, or the overlay page itself fails with a main-frame resource error or matching HTTP error
- **THEN** `FestiveVideoOverlay` remains hidden and `TestpressPlayer` continues playing uninterrupted
