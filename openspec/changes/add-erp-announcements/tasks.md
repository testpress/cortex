## 1. OpenSpec & Configuration

- [x] 1.1 Author OpenSpec change artifacts (`proposal.md`, `design.md`, `specs/erp-announcements/spec.md`, `tasks.md`).
- [x] 1.2 Add `showErpAnnouncements` flag and test override to `packages/core/lib/data/config/app_config.dart`, and enable `SHOW_ERP_ANNOUNCEMENTS` in `config/elearn_brilliantpala.json`.

## 2. Data Layer & Codegen

- [x] 2.1 Add DTO models (`BPElearnAnnouncementItemDto`, `BPElearnAnnouncementListResponseDto`, `BPElearnAnnouncementDetailDto`) and HTML-to-plain-text formatter in `packages/core/lib/data/integrations/bp_elearn/models/bp_elearn_announcement_dto.dart`.
- [x] 2.2 Create `BPElearnAnnouncementApiService` in `packages/core/lib/data/integrations/bp_elearn/bp_elearn_announcement_api_service.dart` targeting `https://admissions.brilliantpala.org/mobileapi/` endpoints (`announcements`, `announcement`, `announcementread`).
- [x] 2.3 Create `BPElearnAnnouncementRepository` in `packages/core/lib/data/integrations/bp_elearn/bp_elearn_announcement_repository.dart`.
- [x] 2.4 Create Riverpod providers in `packages/core/lib/data/integrations/bp_elearn/bp_elearn_announcement_provider.dart` and run targeted `build_runner` to generate `bp_elearn_announcement_provider.g.dart`.

## 3. UI, Localization & Navigation

- [x] 3.1 Add localized strings to `packages/core/lib/l10n/app_en.arb` (and locale ARBs) and regenerate `flutter gen-l10n`.
- [x] 3.2 Implement `BPElearnAnnouncementsScreen` and neutral detail dialog in `packages/core/lib/screens/bp_elearn_announcements_screen.dart` and export via `packages/core/lib/core.dart`.
- [x] 3.3 Register `/erp-announcements` route in `packages/testpress/lib/navigation/routes/global_routes.dart` and add `Announcement` drawer item with `LucideIcons.bell` in `packages/testpress/lib/widgets/dashboard_drawer.dart`.

## 4. Verification & Tests

- [x] 4.1 Add unit tests for DTO parsing, HTML plain-text URL rendering, API service requests/error handling, repository, and providers in `packages/core/test/data/integrations/bp_elearn/`.
- [x] 4.2 Add widget tests for `BPElearnAnnouncementsScreen` (table, empty state, pagination, detail modal with non-clickable URL, `announcementread` trigger) in `packages/core/test/screens/bp_elearn_announcements_screen_test.dart`.
- [x] 4.3 Add drawer/navigation tests in `packages/testpress/test/` verifying `AppConfig.showErpAnnouncements` visibility and `/erp-announcements` navigation.
- [x] 4.4 Run `dart format`, `flutter analyze`, and `flutter test` across `packages/core` and `packages/testpress`.
