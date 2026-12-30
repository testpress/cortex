# Design: Backend-Driven Festive Video Overlay

## Architecture & Data Flow
1. **Standard Data Layer (`packages/core`)**:
   - Follows the existing `DataSource` -> `Repository` -> `@riverpod` provider convention (`ApiEndpoints.festivesApp` -> `DataSource.getFestiveCampaign()` -> `FestiveCampaignRepository` -> `@riverpod Future<FestiveCampaignDto?> festiveCampaign`).
   - `FestiveCampaignDto` validates `video_player_overlay_url` with a simple HTTPS check (`uri.scheme == 'https' && uri.hasAuthority`), supporting institute domains, custom CNAMEs, and CDN URLs cleanly.
   - `festiveCampaignProvider` watches `isAuthenticatedProvider` and skips fetching when unauthenticated or offline (`hasInternetConnection() == false`), keeping auth code untouched and avoiding offline cache storage overhead.

2. **Video Player Overlay (`packages/courses`)**:
   - `FestiveVideoOverlay` inside `CustomVideoPlayer` watches `festiveCampaignProvider` and mounts a transparent `WebViewWidget` (`Color(0x00000000)`, `IgnorePointer`, `ExcludeSemantics`) loading `validVideoOverlayUri`.
   - Reveals only when `[data-festive-video]` is present in the loaded DOM and stays hidden on errors or missing `WebViewPlatform`.
   - Existing Christmas code remains untouched in this PR (any cleanup can be handled separately).
