## 1. OpenSpec & Cleanup

- [x] 1.1 Rename OpenSpec change to `add-brilliant-pala-announcements`, update proposal/design/spec/tasks, and remove deprecated ADR `0011-bp-elearn-erp-announcements.md`.
- [x] 1.2 Revert mobile ERP API key/workflow/build-script wiring, custom `AppDrawer` `iconBuilder` hook, dedicated ERP Dio/API service/repository/page DTO files, and `erp` prefixes.

## 2. Config, Utility, Endpoints & DataSource

- [x] 2.1 Extract shared `AppConfig.isBrilliantPala` (matching `brilliantpalalms.testpress.in` and `elearn.brilliantpala.org`) for both `showExamResults` and `showBrilliantPalaAnnouncements`, without a separate JSON build flag.
- [x] 2.2 Add shared `HtmlToPlainText` utility (`packages/core/lib/utils/html_to_plain_text.dart`) with public `convert` and `decodeEntities`, export via `core.dart`, and reuse in `AnnouncementDetail` and forum comments.
- [x] 2.3 Add `ApiEndpoints.studentAnnouncements`, `studentAnnouncementDetail`, `studentAnnouncementRead`, `AnnouncementSummary` / `AnnouncementDetail` DTOs, and `DataSource` / `HttpDataSource` / `MockDataSource` implementations.

## 3. Feature Providers, UI, Navigation & Tests

- [x] 3.1 Create feature-local `announcementsProvider`, `announcementDetailProvider`, and `announcementReadActionProvider` in `packages/core/lib/screens/bp_elearn_announcements/announcements_provider.dart` (+ codegen).
- [x] 3.2 Implement `AnnouncementsScreen`, table/pagination widgets, and detail modal reusing existing `l10n` keys and `>= 48x48dp` touch targets.
- [x] 3.3 Register gated `/brilliant-pala/announcements` route in `global_routes.dart` and add bell-icon drawer item (`drawerBrilliantPalaAnnouncements`) in `dashboard_drawer.dart`.
- [x] 3.4 Update unit and widget tests for `AppConfig.isBrilliantPala`, `HtmlToPlainText`, DTOs, `HttpDataSource`, `MockDataSource`, `AnnouncementsScreen` (including list invalidation and cached-provider mark-read retry), drawer gating (with posts enabled and disabled), and gated `/brilliant-pala/announcements` routing.
