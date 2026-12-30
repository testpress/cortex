# Change: Backend-Driven Festive Video Overlay via Existing API

## Why
Cortex needs to display seasonal festive animations controlled by the backend (`GET /api/v3/festives/app/`) so festivals (such as New Year) can be enabled, disabled, or switched without an app update.

## What Changes
- **Backend Campaign API Integration (`packages/core`)**:
  - Add `ApiEndpoints.festivesApp` (`/api/v3/festives/app/`), `FestiveCampaignDto` (`occasion`, `videoPlayerOverlayUrl` with HTTPS URL validation), `DataSource.getFestiveCampaign()` (`HttpDataSource` + `MockDataSource`), `FestiveCampaignRepository`, and `@riverpod festiveCampaignProvider`.
  - Skip fetching for unauthenticated or offline sessions and fall back silently on errors so offline video playback is unaffected.
- **Video Player Overlay (`packages/courses`)**:
  - Add non-interactive transparent `FestiveVideoOverlay` (`WebViewWidget` with `IgnorePointer` and `ExcludeSemantics`) inside `CustomVideoPlayer` to load `video_player_overlay_url` from `/api/v3/festives/app/` for online video playback.

## Impact
- Affected packages: `packages/core`, `packages/courses`.
- Affected specs: `festive-themes` (new capability spec).
