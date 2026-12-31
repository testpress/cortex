# festive-themes Specification

## Purpose
Display backend-driven seasonal video player overlays via the existing `GET /api/v3/festives/app/` endpoint for online video playback without requiring app updates to toggle or switch festivals.

## Requirements

### Requirement: Backend Festive Campaign Lookup
Cortex SHALL fetch the active festive campaign from `GET /api/v3/festives/app/` for authenticated online video sessions using `DataSource`, `FestiveCampaignRepository`, and `@riverpod festiveCampaignProvider`, and return `null` when unauthenticated, offline, inactive, or on fetch failure.

#### Scenario: Online authenticated fetch returns active campaign with HTTPS URL
- **WHEN** `GET /api/v3/festives/app/` returns `{"occasion": "new_year", "video_player_overlay_url": "https://cdn.example.com/festives/app/video-player/?v=1.3"}`
- **THEN** `FestiveCampaignDto` validates the HTTPS URL (`validVideoOverlayUri`) across CDN, CNAME, or institute domains and `festiveCampaignProvider` exposes it

#### Scenario: Offline or unauthenticated session skips API fetch
- **WHEN** the user is offline (`hasInternetConnection() == false`) or unauthenticated
- **THEN** `festiveCampaignProvider` returns `null` without making a network request or storing local cache

### Requirement: Video Player Backend Overlay
When `festiveCampaignProvider` resolves a valid HTTPS `videoPlayerOverlayUrl`, `CustomVideoPlayer` SHALL display a non-interactive transparent `WebViewWidget` overlay (`IgnorePointer` + `ExcludeSemantics`) loading that URL without blocking player controls or failing playback on overlay errors.

#### Scenario: Video player renders transparent overlay URL when active
- **WHEN** `CustomVideoPlayer` renders with a valid HTTPS `videoPlayerOverlayUrl` and `WebViewPlatform` is available
- **THEN** `FestiveVideoOverlay` loads the URL with a transparent background inside an `IgnorePointer` + `ExcludeSemantics` container over the player and reveals itself only when `[data-festive-video]` is present

#### Scenario: Video player hides overlay on null, non-HTTPS URL, or load error
- **WHEN** `videoPlayerOverlayUrl` is `null`, non-HTTPS, or fails to load
- **THEN** `FestiveVideoOverlay` remains hidden and `TestpressPlayer` continues playing uninterrupted
