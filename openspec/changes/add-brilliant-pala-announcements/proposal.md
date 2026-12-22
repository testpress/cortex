## Why

Students using the Brilliant Pala app need to view official student announcements in Cortex directly using the existing Brilliant Pala ERP integration pattern (`BPElearnExamApiService` and `BPElearnExamRepository` from PR `#245`, ref Basecamp todo `10625182825`).

## What Changes

- Reuse existing `AppConfig.isBrilliantPala` (matching `brilliantpalalms.testpress.in` and `elearn.brilliantpala.org`) for both `showExamResults` and `showBrilliantPalaAnnouncements` with no separate JSON flag.
- Extend `BPElearnExamApiService` and `BPElearnExamRepository` with Brilliant Pala Mobile Announcements API methods (`/mobileapi/announcements`, `/mobileapi/announcement`, `/mobileapi/announcementread`) via `https://admissions.brilliantpala.org` authenticated with `--dart-define=BRILLIANT_PALA_ERP_API_KEY`.
- Rename `bp_elearn_exam_provider.dart` to `bp_elearn_provider.dart` and add `bPElearnAnnouncements`, `bPElearnAnnouncementDetail`, and `BPElearnAnnouncementReadAction` providers alongside the existing exam results providers.
- Add `AnnouncementSummary`, `AnnouncementPage`, and `AnnouncementDetail` DTOs and shared `HtmlToPlainText` utility in `packages/core/lib/utils/html_to_plain_text.dart` (exported via `core.dart`).
- Add `AnnouncementsScreen` (`S.No.`, `Date`, `Subject`, `Action`, numbered pagination, pull-to-refresh, centered `No Announcement` empty state, and compact plain-text detail modal triggering mark-read).
- Register gated `/brilliant-pala/announcements` route in `global_routes.dart` and add `Brilliant Pala Announcements` drawer item (`LucideIcons.bell`) in `dashboard_drawer.dart`.

## Capabilities

### New Capabilities
- `brilliant-pala-announcements`: Tenant-gated paginated student announcements screen, plain-text detail modal, read-status sync, and navigation integrated into `bp_elearn`.

## Impact

- **Config & Build**: `packages/core/lib/data/config/app_config.dart` (`isBrilliantPala`, `brilliantPalaApiKey`), `.github/workflows/`, `app/scripts/client_utils.dart`, and `app/scripts/prepare_release.dart`.
- **Integration Layer**: `packages/core/lib/data/integrations/bp_elearn/` (`BPElearnExamApiService`, `BPElearnExamRepository`, `bp_elearn_provider.dart`, and `models/bp_elearn_announcement_dto.dart`).
- **Utils**: `packages/core/lib/utils/html_to_plain_text.dart`.
- **UI & Navigation**: `AnnouncementsScreen`, modal/table/pagination widgets, `dashboard_drawer.dart`, and `global_routes.dart`.
