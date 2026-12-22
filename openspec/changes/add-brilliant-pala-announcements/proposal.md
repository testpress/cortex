## Why

Students using the Brilliant Pala app need to view official student announcements in Cortex directly through the existing Testpress transport, matching the tenant-gated online-only precedent of My Results (ref Basecamp todo `10625182825`).

## What Changes

- Extract shared `AppConfig.isBrilliantPala` (matching `brilliantpalalms.testpress.in` and `elearn.brilliantpala.org`) and use it for both `AppConfig.showExamResults` and `AppConfig.showBrilliantPalaAnnouncements` with no separate build flag in `config/elearn_brilliantpala.json`.
- Add Testpress student announcement endpoints to `ApiEndpoints`:
  - `GET /api/v3/student-announcements/?page=1`
  - `GET /api/v3/student-announcements/{id}/`
  - `PUT /api/v3/student-announcements/{id}/read/`
- Add `AnnouncementSummary` and `AnnouncementDetail` DTOs in `packages/core/lib/data/models/student_announcement_dto.dart` and reuse `PaginatedResponseDto<AnnouncementSummary>`.
- Add `getStudentAnnouncements`, `getStudentAnnouncement`, and `markStudentAnnouncementRead` to `DataSource`, `HttpDataSource`, and `MockDataSource`.
- Add shared `HtmlToPlainText` utility in `packages/core/lib/utils/html_to_plain_text.dart` (with public entity decoding) so URLs and HTML fragments render safely as non-clickable plain text across announcements and discussions.
- Add `AnnouncementsScreen` (table columns `S.No.`, `Date`, `Subject`, `Action`, numbered pagination, empty state `No Announcement`, pull-to-refresh, and detail modal triggering read status) with feature-local `announcementsProvider` and `announcementDetailProvider`.
- Register `/brilliant-pala/announcements` in `global_routes.dart` (gated by `AppConfig.showBrilliantPalaAnnouncements`) and add the sidebar drawer entry in `dashboard_drawer.dart` with `LucideIcons.bell`.

## Capabilities

### New Capabilities
- `brilliant-pala-announcements`: Tenant-gated paginated student announcements screen, plain-text detail modal, read-status sync, and gated navigation through Testpress LMS `DataSource`.

## Impact

- **Config**: `packages/core/lib/data/config/app_config.dart` adds shared `isBrilliantPala` and `showBrilliantPalaAnnouncements` (reused by `showExamResults`).
- **API & Data Layer**: `ApiEndpoints`, `DataSource`, `HttpDataSource`, `MockDataSource`, and `student_announcement_dto.dart`.
- **Utils**: `packages/core/lib/utils/html_to_plain_text.dart` (`HtmlToPlainText`).
- **UI & Providers**: `packages/core/lib/screens/bp_elearn_announcements_screen.dart` (`AnnouncementsScreen`) and modular subfiles under `packages/core/lib/screens/bp_elearn_announcements/` (including feature-local `announcements_provider.dart`).
- **Navigation**: `packages/testpress/lib/widgets/dashboard_drawer.dart` and `packages/testpress/lib/navigation/routes/global_routes.dart`.
