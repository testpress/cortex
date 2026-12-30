## 1. Core Festive Campaign API & Caching (`packages/core`)

- [x] 1.1 Add `ApiEndpoints.festivesApp` (`/api/v3/festives/app/`) and `FestiveCampaignDto` in `packages/core/lib/data/models/festive_campaign_dto.dart` with host allowlist validation.
- [x] 1.2 Add `DataSource.getFestiveCampaign()` (`HttpDataSource` + `MockDataSource`), `FestiveCampaignLocalDataSource`, `FestiveCampaignRepository`, and `@riverpod FestiveCampaign` (`festiveCampaignProvider`) in `packages/core/lib/data/`, exported via `packages/core/lib/core.dart`.
- [x] 1.3 Add optional `Widget? footer` support to `AppDrawer` in `packages/core/lib/widgets/app_drawer.dart`.

## 2. Video Player Festive Overlay (`packages/courses`)

- [x] 2.1 Implement `FestiveVideoOverlay` in `packages/courses/lib/widgets/lesson_detail/festive_video_overlay.dart` and wire it inside `CustomVideoPlayer` (`custom_video_player.dart`).

## 3. App Integration & Web-Matched New Year UI (`packages/testpress`)

- [x] 3.1 Wire `festiveCampaignProvider` loading/refresh in `packages/testpress/lib/providers/initialization_provider.dart` and clear it on logout (`AuthNotifier` / initialization lifecycle).
- [x] 3.2 Update `packages/testpress/lib/widgets/christmas_decorations.dart`, `app_router.dart`, `paid_active_home_screen.dart`, and `dashboard_drawer.dart` so `activeFestiveOccasionProvider` drives Christmas parity (`occasion == 'christmas'`) and zero-asset web-matched ambient + drawer greeting cards (`new_year` and other web occasions), refreshing on app resume.

## 4. Backend Campaign Config (`testpress_python`)

- [x] 4.1 Update `testpress/app/domain/festives/config.py` to activate `NEW_YEAR` for `rays` and target New Year dates without altering existing web artwork or API contracts.

## 5. Tests & Verification

- [x] 5.1 Add unit tests for `FestiveCampaignDto`, `FestiveCampaignRepository`, and `festiveCampaignProvider` in `packages/core/test/data/providers/festive_campaign_provider_test.dart`.
- [x] 5.2 Add widget tests for `FestiveVideoOverlay` in `packages/courses/test/widgets/lesson_detail/festive_video_overlay_test.dart` and for New Year Home confetti, Drawer card, and backend occasion switching in `packages/testpress/test/widgets/festive_themes_test.dart`.
- [x] 5.3 Run `dart format`, `flutter analyze`, and targeted `flutter test` across `packages/core`, `packages/courses`, and `packages/testpress`, plus backend festive tests in `testpress_python`.
