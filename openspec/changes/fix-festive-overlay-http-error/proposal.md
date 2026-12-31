# Change: Ignore Subresource HTTP Errors in FestiveVideoOverlay

## Why
When `FestiveVideoOverlay` loads `/festives/app/video-player/?v=1.3` inside Android `WebView`, the WebView automatically requests secondary resources such as `/favicon.ico`. Staging returns `403 Forbidden` for `/favicon.ico`, and `FestiveVideoOverlay.onHttpError` currently hides the entire overlay on any HTTP error, even when the overlay page itself succeeded and `[data-festive-video]` is visible.

## What Changes
- **Overlay HTTP Error Filtering (`packages/courses`)**:
  - Update `FestiveVideoOverlay` so `onHttpError` hides the overlay only when the failed request URI matches the overlay page (or when no request/response URI is provided by the platform), leaving the overlay visible when secondary resource requests (e.g., `/favicon.ico`) fail.
- **Tests (`packages/courses`)**:
  - Add widget tests in `packages/courses/test/widgets/lesson_detail/festive_video_overlay_test.dart` covering subresource HTTP errors (403 on `/favicon.ico` keeps overlay visible) and overlay-page HTTP errors (hides overlay).

## Impact
- Affected package: `packages/courses`.
- Affected spec: `festive-themes`.
