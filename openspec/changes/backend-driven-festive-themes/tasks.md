## 1. Core Festive Campaign API (`packages/core`)

- [x] 1.1 Add `ApiEndpoints.festivesApp` (`/api/v3/festives/app/`) and `FestiveCampaignDto` in `packages/core/lib/data/models/festive_campaign_dto.dart` with HTTPS URL validation.
- [x] 1.2 Add `DataSource.getFestiveCampaign()` (`HttpDataSource` + `MockDataSource`), `FestiveCampaignRepository`, and `@riverpod festiveCampaignProvider` (`packages/core/lib/data/providers/festive_campaign_provider.dart`), exported via `packages/core/lib/core.dart` and `packages/core/lib/data/data.dart`.

## 2. Video Player Festive Overlay (`packages/courses`)

- [x] 2.1 Implement `FestiveVideoOverlay` in `packages/courses/lib/widgets/lesson_detail/festive_video_overlay.dart` and wire it inside `CustomVideoPlayer` (`custom_video_player.dart`).

## 3. Tests & Verification

- [x] 3.1 Add unit tests for `FestiveCampaignDto` and `festiveCampaignProvider` in `packages/core/test/data/providers/festive_campaign_provider_test.dart`.
- [x] 3.2 Add widget tests for `FestiveVideoOverlay` in `packages/courses/test/widgets/lesson_detail/festive_video_overlay_test.dart`.
- [x] 3.3 Run `build_runner`, `dart format`, `flutter analyze`, and targeted `flutter test` across `packages/core` and `packages/courses`.
