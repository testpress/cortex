## 1. Core Festive Campaign API & Caching (`packages/core`)

- [x] 1.1 Add `ApiEndpoints.festivesApp` (`/api/v3/festives/app/`) and `FestiveCampaignDto` in `packages/core/lib/data/models/festive_campaign_dto.dart` with fail-closed host allowlist validation.
- [x] 1.2 Add `DataSource.getFestiveCampaign()` (`HttpDataSource` + `MockDataSource`), `FestiveCampaignLocalDataSource`, `FestiveCampaignRepository`, and `@riverpod FestiveCampaign` (`festiveCampaignProvider`) in `packages/core/lib/data/`, exported via `packages/core/lib/core.dart`.

## 2. Video Player Festive Overlay (`packages/courses`)

- [x] 2.1 Implement `FestiveVideoOverlay` in `packages/courses/lib/widgets/lesson_detail/festive_video_overlay.dart` and wire it inside `CustomVideoPlayer` (`custom_video_player.dart`).

## 3. App Integration & Christmas Parity Gate (`packages/testpress`)

- [x] 3.1 Wire `festiveCampaignProvider` loading/refresh in `packages/testpress/lib/providers/initialization_provider.dart` and clear it on logout (`Auth` cleanup / initialization lifecycle).
- [x] 3.2 Update `packages/testpress/lib/widgets/christmas_decorations.dart`, `app_router.dart`, and `dashboard_drawer.dart` so `activeFestiveOccasionProvider` gates existing Christmas UI (`occasion == 'christmas'`) and refreshes on app resume without adding new sidebar/ambient widgets.

## 4. Tests & Verification

- [x] 4.1 Add unit tests for `FestiveCampaignDto`, `FestiveCampaignRepository`, and `festiveCampaignProvider` in `packages/core/test/data/providers/festive_campaign_provider_test.dart`.
- [x] 4.2 Add widget tests for `FestiveVideoOverlay` in `packages/courses/test/widgets/lesson_detail/festive_video_overlay_test.dart` and occasion switching in `packages/testpress/test/widgets/festive_themes_test.dart`.
- [x] 4.3 Run `dart format`, `flutter analyze`, and targeted `flutter test` across `packages/core`, `packages/courses`, and `packages/testpress`.
