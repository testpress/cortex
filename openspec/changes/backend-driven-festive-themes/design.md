# Design: Backend-Driven Festive Themes

## Architecture & Data Flow
1. **Backend Endpoint Reuse (`/api/v3/festives/app/`)**:
   - Cortex consumes the existing authenticated `GET /api/v3/festives/app/` endpoint through `DataSource.getFestiveCampaign()` (`HttpDataSource` + `MockDataSource`) -> `FestiveCampaignRepository` -> `@Riverpod(keepAlive: true) FestiveCampaign`:
     `{"occasion": "<key>|null", "video_player_overlay_url": "<url>|null"}`.
   - `FestiveCampaignDto` parses and serializes `occasion` (trimmed lowercase/nullable) and validates `video_player_overlay_url` against `http`/`https` schemes and the configured app hosts (`AppConfig.apiBaseUrl`, `AppConfig.whiteLabeledHost`, `AppConfig.deepLinkHost`), failing closed when the host allowlist is empty.
   - **Deliberate `SharedPreferences` cache choice (instead of Drift SQLite):** `FestiveCampaignLocalDataSource` stores a single compact JSON blob in `SharedPreferences` (`festive_campaign_cache`) because the payload is a transient two-field configuration that must be read synchronously via `loadCached()` at app bootstrap without a SQLite table migration. Any fresh online response with `occasion: null` clears the cached state immediately.
   - `FestiveCampaign` (`festiveCampaignProvider`) exposes synchronous state to widgets, reads cache on startup/auth, refreshes asynchronously without blocking startup, refreshes on app resume (`AppLifecycleListener.onResume`, throttled by 30 seconds on both success and failure), and clears both memory and local cache when logged out.

2. **Video Player Backend Overlay (`packages/courses`)**:
   - `FestiveVideoOverlay` inside `CustomVideoPlayer` mounts a transparent `WebViewWidget` (`Color(0x00000000)`, `IgnorePointer`, `ExcludeSemantics`) loading `video_player_overlay_url`. It checks `[data-festive-video]` on `onPageFinished` before becoming visible and hides cleanly on errors or missing `WebViewPlatform` (e.g. unit tests).
   - **Backend overlay host invariant:** `AppFestiveCampaignView` in `testpress_python` constructs `video_player_overlay_url` via `request.build_absolute_uri(...)` (using the same host as `AppConfig.apiBaseUrl`, with `/festives/app` exempt from canonical redirect), keeping it within the allowlist.
   - Because `/api/v3/festives/app/` supports `VIDEO_PLAYER` only for `APP`, any festival enabled on backend (such as `NEW_YEAR`) renders via this backend-served overlay without new sidebar/ambient widgets in Cortex.

3. **Existing Christmas Decorations Gate (`packages/testpress`)**:
   - Existing `christmas_decorations.dart` widgets remain intact and activate whenever `activeFestiveOccasionProvider == 'christmas'` (or `christmasDecorationsOverride == true` / `CHRISTMAS_DECORATIONS=true`).
   - Hardcoded Dec 20–27 calendar gating is no longer used at runtime (`app/scripts/` build-time launcher icon generation keeps using `isChristmasSeason` unchanged).
