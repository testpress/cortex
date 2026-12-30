# Change: Backend-Driven Festive Themes and Web-Matched New Year Experience

## Why
Currently, Cortex hardcodes Christmas UI to a fixed local calendar window (`Dec 20–27`) via `isChristmasSeason()` and bundles local Christmas assets without reading the backend festive campaign API (`GET /api/v3/festives/app/`). As a result, Cortex cannot enable, disable, or switch festive themes (such as Rays' New Year theme request) from the backend without releasing an app update.

## What Changes
- **Backend Campaign Integration & Caching (`packages/core`)**:
  - Add `ApiEndpoints.festivesApp` (`/api/v3/festives/app/`), `FestiveCampaignDto` (`occasion`, `videoPlayerOverlayUrl`), `FestiveCampaignRemoteDataSource`, `FestiveCampaignLocalDataSource` (`SharedPreferences` cache), `FestiveCampaignRepository`, and `festiveCampaignProvider`.
  - Load cached campaign immediately for offline support, refresh on startup/login/app resume so backend toggles take effect without app updates, and clear state on logout or `null` backend responses.
- **Video Player Overlay (`packages/courses`)**:
  - Add non-interactive transparent `FestiveVideoOverlay` (`WebViewWidget` with `IgnorePointer` and `ExcludeSemantics`) inside `CustomVideoPlayer` to load `video_player_overlay_url` directly from backend (`/festives/app/video-player/`) whenever active, failing silently offline/on error without disrupting `TestpressPlayer` or player controls.
- **Backend-Controlled Festive UI & Web-Matched New Year Theme (`packages/testpress`, `packages/core`)**:
  - Gate existing Christmas decorations on backend `occasion == 'christmas'` (keeping `christmasDecorationsOverride` and `CHRISTMAS_DECORATIONS` define override for tests/local dev, while removing the hardcoded Dec 20–27 runtime gate).
  - Add zero-asset vector `FestiveAmbientOverlay` on Home (`PaidActiveHomeScreen`) matching web's `festives.js` effects per `occasion` (including `new_year` gold/silver/rose metallic confetti, `christmas` snow, `diwali` embers, `holi` colour, `republic_day`/`independence_day` petals, and `halloween` bats).
  - Add `AppDrawer.footer` and an asset-free `FestiveSidebarCard` in `DashboardDrawer` matching web's `festives/_sidebar.html` greeting card (`Happy New Year!` / `New goals. A fresh start.`, night-sky gradient, twinkling skyline, and upcoming-year champagne/firework vector art) when a non-Christmas occasion is active.
- **Backend Campaign Config (`testpress_python`)**:
  - Update `testpress/app/domain/festives/config.py` (no web UI or API contract changes) to enable `NEW_YEAR` for `rays` and target dates.

## Impact
- Affected packages: `packages/core`, `packages/courses`, `packages/testpress` (plus backend `testpress_python/testpress/app/domain/festives/config.py`).
- Affected specs: `festive-themes` (new capability spec).
