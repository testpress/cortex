## 1. OpenSpec & Configuration

- [x] 1.1 Author OpenSpec change artifacts (`proposal.md`, `design.md`, `specs/erp-announcements/spec.md`, `tasks.md`) and ADR `packages/core/docs/decisions/0011-bp-elearn-erp-announcements.md`.
- [x] 1.2 Add `showErpAnnouncements`, `bpErpApiKey` (`BRILLIANT_PALA_ERP_API_KEY`), `bpErpBaseUrl` (`BP_ERP_BASE_URL`), and test overrides to `packages/core/lib/data/config/app_config.dart`, and enable `SHOW_ERP_ANNOUNCEMENTS` in `config/elearn_brilliantpala.json`.

## 2. Data Layer & Codegen

- [x] 2.1 Add DTO models (`BPElearnAnnouncementItemDto`, `BPElearnAnnouncementListResponseDto`, `BPElearnAnnouncementDetailDto`) and HTML-to-plain-text formatter in `packages/core/lib/data/integrations/bp_elearn/models/bp_elearn_announcement_dto.dart`.
- [x] 2.2 Create `BPElearnAnnouncementApiService` in `packages/core/lib/data/integrations/bp_elearn/bp_elearn_announcement_api_service.dart` targeting `AppConfig.bpErpBaseUrl` (`/mobileapi/announcements`, `/mobileapi/announcement`, `/mobileapi/announcementread`) with strict missing-key validation.
- [x] 2.3 Create `BPElearnAnnouncementRepository` in `packages/core/lib/data/integrations/bp_elearn/bp_elearn_announcement_repository.dart`.
- [x] 2.4 Create `@riverpod` DI and state providers (`bPElearnAnnouncementDio`, `bPElearnAnnouncementApiService`, `bPElearnAnnouncementRepository`, `bPElearnAnnouncements`, `bPElearnAnnouncementDetail`) in `packages/core/lib/data/integrations/bp_elearn/bp_elearn_announcement_provider.dart` and regenerate `bp_elearn_announcement_provider.g.dart`.

## 3. UI, Localization & Navigation

- [x] 3.1 Add localized strings (including pagination semantics) to `packages/core/lib/l10n/*.arb` and regenerate `flutter gen-l10n`.
- [x] 3.2 Implement `BPElearnAnnouncementsScreen` and split modular widgets (`announcement_table.dart`, `announcement_pagination.dart`, `announcement_detail_dialog.dart`, `bp_elearn_announcement_icon.dart`) under `packages/core/lib/screens/` with `>= 48x48dp` touch targets and `MotionPreferences`.
- [x] 3.3 Register `/erp-announcements` route in `packages/testpress/lib/navigation/routes/global_routes.dart` and add `Announcement` drawer item with `BPElearnAnnouncementIcon` in `packages/testpress/lib/widgets/dashboard_drawer.dart`.

## 4. Verification & Tests

- [x] 4.1 Add unit tests for `AppConfig.showErpAnnouncements` gating, missing-key failure, `bpErpBaseUrl` handling, DTO parsing, HTML plain-text URL rendering, API service requests/error handling, repository, and providers in `packages/core/test/data/integrations/bp_elearn/`.
- [x] 4.2 Add widget tests for `BPElearnAnnouncementsScreen` (table, empty state, pagination, detail modal with non-clickable URL, `announcementread` trigger, and WCAG `>= 48x48dp` touch targets) in `packages/core/test/screens/bp_elearn_announcements_screen_test.dart`.
- [x] 4.3 Add drawer/navigation tests in `packages/testpress/test/widgets/dashboard_drawer_test.dart`.
- [x] 4.4 Update code per review findings and inspect final formatting, static analysis, and `git diff` (without executing tests where restricted).
