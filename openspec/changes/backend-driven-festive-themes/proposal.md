# Change: Backend-Driven Festive Themes via Existing Festive API

## Why
Currently, Cortex hardcodes Christmas UI to a fixed local calendar window (`Dec 20–27`) via `isChristmasSeason()` without reading the backend festive campaign API (`GET /api/v3/festives/app/`). As a result, Cortex cannot enable, disable, or switch festive animations from the backend without releasing an app update.

## What Changes
- **Backend Campaign Integration & Caching (`packages/core`)**:
  - Add `ApiEndpoints.festivesApp` (`/api/v3/festives/app/`), `FestiveCampaignDto` (`occasion`, `videoPlayerOverlayUrl`), `DataSource.getFestiveCampaign()` (`HttpDataSource` + `MockDataSource`), `FestiveCampaignLocalDataSource` (`SharedPreferences` cache), `FestiveCampaignRepository`, and `festiveCampaignProvider`.
  - Load cached campaign immediately for offline support, refresh on startup/login/app resume so backend toggles take effect without app updates, and clear state on logout or `null` backend responses.
- **Video Player Overlay (`packages/courses`)**:
  - Add non-interactive transparent `FestiveVideoOverlay` (`WebViewWidget` with `IgnorePointer` and `ExcludeSemantics`) inside `CustomVideoPlayer` to load `video_player_overlay_url` directly from backend (`/festives/app/video-player/`) whenever active (supporting New Year and future festivals directly from backend), failing silently offline/on error without disrupting playback.
- **Backend-Controlled Existing Christmas Gate (`packages/testpress`)**:
  - Gate existing Christmas decorations on backend `occasion == 'christmas'` (keeping `christmasDecorationsOverride` and `CHRISTMAS_DECORATIONS` define override for tests/local dev, while removing the hardcoded Dec 20–27 runtime gate).
  - Do not add new Flutter sidebar cards or custom ambient overlays in Cortex; rely on the existing backend API (`/api/v3/festives/app/`) which targets `VIDEO_PLAYER` for `APP`.

## Impact
- Affected packages: `packages/core`, `packages/courses`, `packages/testpress`.
- Affected specs: `festive-themes` (new capability spec).
