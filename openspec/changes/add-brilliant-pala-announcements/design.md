## Context

Brilliant Pala's `BPElearnMyResultsScreen` establishes the pattern for a tenant-gated, online-only screen with numbered pagination. Instead of connecting directly to external ERP servers with a client-side API key and separate Dio/Repository stack, student announcements use authenticated Testpress endpoints backed by a Testpress adapter that handles ERP credentials and student number resolution server-side.

## Goals / Non-Goals

- **Goals**:
  - Derive Brilliant Pala visibility from a single shared `AppConfig.isBrilliantPala` getter used by both `showExamResults` and `showBrilliantPalaAnnouncements`, supporting both `brilliantpalalms.testpress.in` and `elearn.brilliantpala.org`.
  - Use the existing `DataSource` / `HttpDataSource` / `MockDataSource`, `ApiEndpoints`, and `PaginatedResponseDto<AnnouncementSummary>` envelope.
  - Keep announcement providers (`announcementsProvider`, `announcementDetailProvider`) local to the announcements feature folder so existing LMS `announcementsProvider` callers remain unaffected.
  - Reuse shared `l10n` strings (`labelDate`, `labelSubject`, `viewAction`, `commonCloseButton`, `navigationPrevious`, `navigationNext`, `drawerPosts`) instead of duplicating per-screen keys.
  - Extract a reusable `HtmlToPlainText` utility in `packages/core/lib/utils/html_to_plain_text.dart` (with public entity decoding) usable by both announcements and discussions.
  - Gate both the drawer item and `/brilliant-pala/announcements` route on `AppConfig.showBrilliantPalaAnnouncements`.
- **Non-Goals**:
  - Adding a per-feature compile-time flag to `config/elearn_brilliantpala.json`, shipping mobile ERP secrets, build-script env injection, dedicated Dio providers, forwarding repositories, custom drawer icon hooks, or custom page envelope DTOs.
  - Caching announcements in the Drift database.

## Decisions

- **Tenant Host Gate**: `AppConfig.isBrilliantPala` inspects `Uri.tryParse(apiBaseUrl)?.host` against `brilliantpalalms.testpress.in` and `elearn.brilliantpala.org` (with `@visibleForTesting` `isBrilliantPalaOverride`), shared across `showExamResults` and `showBrilliantPalaAnnouncements`.
- **Testpress Endpoints & DataSource**: Three methods (`getStudentAnnouncements`, `getStudentAnnouncement`, `markStudentAnnouncementRead`) on `DataSource` targeting `/api/v3/student-announcements/`, `/api/v3/student-announcements/{id}/`, and `/api/v3/student-announcements/{id}/read/`.
- **Direct `DataSource` Access (No Repository Layer)**: Feature-local `announcementsProvider`, `announcementDetailProvider`, and `announcementReadActionProvider` (`@Riverpod(keepAlive: true)` notifier) call `dataSourceProvider` directly without introducing a forwarding repository, because Brilliant Pala announcements are strictly online-only with no Drift DB cache or multi-source coordination.
- **Drawer Label**: Always displays `l10n.drawerBrilliantPalaAnnouncements` (`"Brilliant Pala Announcements"`) independently of `postsEnabled` or `postsLabel` so unrelated LMS Posts settings never alter or collide with this entry.
- **Plain-Text Safety & Read Sync**: Server provides plain text preserving visible URLs and line breaks, and `AnnouncementDetail` runs `HtmlToPlainText.convert` defensively so HTML fragments or links always render strictly as non-clickable text. Read sync invokes `announcementReadActionProvider.notifier.markAsRead` once per open after valid detail loads, invalidating `announcementsProvider` on confirmation inside the notifier and logging failures in debug mode while leaving content readable so reopening retries cleanly (whether `announcementDetailProvider` auto-disposes or remains cached with `read == false`).
