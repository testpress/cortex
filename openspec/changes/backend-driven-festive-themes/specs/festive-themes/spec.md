# festive-themes Specification

## Purpose
Control seasonal festive themes dynamically from the backend (`GET /api/v3/festives/app/`) with local caching for offline support, transparent video player overlay support, and web-matching occasion themes (including New Year and backend-gated Christmas) without requiring app updates to toggle or switch festivals.

## Requirements

### Requirement: Backend-Driven Festive Campaign State and Caching
Cortex SHALL fetch active festive campaign configuration from `GET /api/v3/festives/app/` when authenticated, cache the response locally in `SharedPreferences`, and refresh it on app initialization and resume so backend changes take effect without app updates.

#### Scenario: Fetching and caching an active festival campaign
- **WHEN** `GET /api/v3/festives/app/` returns `{"occasion": "new_year", "video_player_overlay_url": "https://rays.testpress.in/festives/app/video-player/?v=1.3"}`
- **THEN** `FestiveCampaignDto` parses `occasion: "new_year"` and `videoPlayerOverlayUrl`, updates `festiveCampaignProvider`, and persists the payload in `SharedPreferences` for offline startup

#### Scenario: Disabling campaign from backend clears cached state
- **WHEN** `GET /api/v3/festives/app/` returns `{"occasion": null, "video_player_overlay_url": null}`
- **THEN** `festiveCampaignProvider` clears the active occasion and cached value immediately and all festive UI stops rendering

#### Scenario: Offline launch preserves cached campaign and logout clears it
- **WHEN** the network request fails offline after a campaign was previously cached
- **THEN** `festiveCampaignProvider` retains the cached campaign state
- **AND** when the user logs out, cached campaign data is cleared and state resets to `null`

### Requirement: Video Player Backend Overlay
When `festiveCampaignProvider` provides a valid `http`/`https` `videoPlayerOverlayUrl`, `CustomVideoPlayer` SHALL display a non-interactive transparent `WebViewWidget` overlay (`IgnorePointer` + `ExcludeSemantics`) loading that URL without blocking player controls or failing playback on overlay errors.

#### Scenario: Video player renders transparent overlay URL when active
- **WHEN** `CustomVideoPlayer` renders with a valid `videoPlayerOverlayUrl` and `WebViewPlatform` is available
- **THEN** `FestiveVideoOverlay` loads the URL with a transparent background inside an `IgnorePointer` + `ExcludeSemantics` container over the player and reveals itself only when `[data-festive-video]` is present

#### Scenario: Video player hides overlay on null URL or load error
- **WHEN** `videoPlayerOverlayUrl` is `null` or the overlay page fails to load
- **THEN** `FestiveVideoOverlay` remains hidden (`SizedBox.shrink()` / invisible) and `TestpressPlayer` continues playing uninterrupted

### Requirement: Occasion-Based Home Ambient and Drawer Theme with Christmas Parity
Cortex SHALL switch UI decorations based on the active backend `occasion` (preserving existing Christmas decorations when `occasion == "christmas"`, rendering web-matched New Year confetti ambient and drawer card when `occasion == "new_year"`, and showing nothing when `occasion == null`), without bundling new festival image or Lottie assets.

#### Scenario: New Year active on backend renders web-matched Home confetti and Drawer card only
- **WHEN** `activeFestiveOccasionProvider` resolves to `"new_year"`
- **THEN** `PaidActiveHomeScreen` renders the gold/silver/rose metallic confetti ambient overlay (when motion is allowed), `DashboardDrawer` renders the New Year greeting footer card (`Happy New Year!` / `New goals. A fresh start.`), and Christmas-specific decorations (tab holly, search bar ornaments, sleigh splash, snowman, card snow, drawer Santa) are NOT shown

#### Scenario: Christmas active on backend enables existing Christmas decorations
- **WHEN** `activeFestiveOccasionProvider` resolves to `"christmas"` (or `christmasDecorationsOverride` is `true`)
- **THEN** existing Christmas decorations remain active across tabs, Home, search bars, and drawer

#### Scenario: Reduced motion disables ambient particles cleanly
- **WHEN** `MediaQuery.disableAnimationsOf(context)` is `true` or `MotionPreferences.shouldAnimate(context)` is `false`
- **THEN** `FestiveAmbientOverlay` renders `SizedBox.shrink()` with no active animation timers while `FestiveSidebarCard` renders statically without running tickers
