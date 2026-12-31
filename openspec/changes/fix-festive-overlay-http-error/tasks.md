## 1. Fix FestiveVideoOverlay HTTP Error Filtering (`packages/courses`)

- [x] 1.1 Update `FestiveVideoOverlay` in `packages/courses/lib/widgets/lesson_detail/festive_video_overlay.dart` so `onHttpError` only hides the overlay when the failed request matches the overlay page URI (or has no request/response URI).

## 2. Tests & Verification

- [x] 2.1 Add widget tests in `packages/courses/test/widgets/lesson_detail/festive_video_overlay_test.dart` for subresource 403 (`/favicon.ico`) and overlay-page HTTP error.
- [x] 2.2 Run `dart format`, `flutter analyze`, and targeted `flutter test` on `packages/courses`.
