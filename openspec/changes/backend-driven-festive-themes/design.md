# Design: Backend-Driven Festive Themes

## Architecture & Data Flow
1. **Backend Endpoint Reuse (`/api/v3/festives/app/`)**:
   - Cortex consumes the existing authenticated `GET /api/v3/festives/app/` endpoint returning:
     `{"occasion": "<key>|null", "video_player_overlay_url": "<url>|null"}`.
   - `FestiveCampaignDto` parses and serializes `occasion` (trimmed lowercase/nullable) and `video_player_overlay_url` (validated `http`/`https` or nullable).
   - `FestiveCampaignLocalDataSource` stores the JSON string in `SharedPreferences` (`festive_campaign_cache`) so offline sessions keep the last active theme, while any fresh online response with `occasion: null` overwrites/clears the cached state immediately.
   - `FestiveCampaignNotifier` (`festiveCampaignProvider`) exposes synchronous state to widgets, reads cache on startup/auth, refreshes asynchronously without blocking startup, refreshes on app resume (`AppLifecycleListener.onResume`), and clears both memory and local cache when logged out.

2. **Existing Christmas Decorations Preservation**:
   - Existing `christmas_decorations.dart` widgets (`ChristmasSplash`, `ChristmasTabIcon`, `ChristmasTabBarOverlay`, `ChristmasRailItemOverlay`, `DashboardSnow`, `DashboardSnowman`, `DashboardDrawerSanta`, `SearchBarChristmasOverlay`, `ChristmasCardSnow`, `ChristmasSnowTrimCard`) remain intact and active whenever `activeFestiveOccasionProvider == 'christmas'` (or `christmasDecorationsOverride == true` / `CHRISTMAS_DECORATIONS=true`).
   - Hardcoded Dec 20–27 calendar gating is no longer used at runtime (`app/scripts/` build-time launcher icon generation keeps using `isChristmasSeason` unchanged).

3. **Web-Exact New Year Theme (Zero Binary/Lottie Assets Added to Cortex)**:
   - **Video Player Corner Overlay**: `FestiveVideoOverlay` inside `CustomVideoPlayer` mounts a transparent `WebViewWidget` (`Color(0x00000000)`, `IgnorePointer`, `ExcludeSemantics`) loading `video_player_overlay_url`. It checks `[data-festive-video]` on `onPageFinished` before becoming visible and hides cleanly on errors or missing `WebViewPlatform` (e.g. unit tests). Any future festival added on backend works automatically with zero Cortex updates.
   - **Home Ambient Confetti**: `FestiveAmbientOverlay` generalizes `DashboardSnow` using `CustomPainter` + `TweenAnimationBuilder` keyed by `occasion` (`new_year` renders web's `#f2c66d`, `#e9b949`, `#fff1c1`, `#d9dde6`, `#f4b6c2`, `#c9a227` metallic flipping confetti for 10 seconds; `christmas` keeps `DashboardSnow`; `diwali`, `holi`, `halloween`, `republic_day`, `independence_day` map to their matching web particle styles), guarded by `MotionPreferences.shouldAnimate(context)` and `!MediaQuery.disableAnimationsOf(context)`.
   - **Drawer Greeting Card**: `AppDrawer` adds an optional `Widget? footer` rendered at the bottom of the drawer list. For non-Christmas active occasions (starting with `new_year`), `DashboardDrawer` renders `FestiveSidebarCard` (`height: 132`, rounded border, web gradient & scene painter, `"Happy New Year!"` / `"New goals. A fresh start."`, upcoming year calculated dynamically as `today.month == 12 ? today.year + 1 : today.year` matching backend `_upcoming_year`). For `christmas`, `DashboardDrawer` continues using `DashboardDrawerSanta`.
   - No extra navigation tab icons, search bar ornaments, splash screen overlays, or study/profile card badges are added for New Year, matching web parity strictly.
