## Context

Brilliant Pala's `BPElearnMyResultsScreen` establishes the pattern for a tenant-gated, online-only screen with numbered pagination. Instead of connecting directly to external ERP servers with a client-side API key and separate Dio/Repository stack, student announcements use authenticated Testpress endpoints backed by a Testpress adapter that handles ERP credentials and student number resolution server-side.

## Goals / Non-Goals

- **Goals**:
  - Use the existing `DataSource` / `HttpDataSource` / `MockDataSource`, `ApiEndpoints`, and `PaginatedResponseDto<AnnouncementSummary>` envelope.
  - Keep announcement providers (`announcementsProvider`, `announcementDetailProvider`) local to the announcements feature folder so existing LMS `announcementsProvider` callers remain unaffected.
  - Reuse shared `l10n` strings (`labelDate`, `labelSubject`, `viewAction`, `commonCloseButton`, `navigationPrevious`, `navigationNext`, `drawerPosts`) instead of duplicating per-screen keys.
  - Extract a reusable `HtmlToPlainText` utility in `packages/core/lib/utils/html_to_plain_text.dart` (with public entity decoding) usable by both announcements and discussions.
  - Gate both the drawer item and `/brilliant-pala/announcements` route on `AppConfig.showBrilliantPalaAnnouncements`.
- **Non-Goals**:
  - Shipping mobile ERP secrets, build-script env injection, dedicated Dio providers, forwarding repositories, custom drawer icon hooks, or custom page envelope DTOs.
  - Caching announcements in the Drift database.

## Decisions

- **Feature Gate**: Single false-by-default compile-time flag `SHOW_BRILLIANT_PALA_ANNOUNCEMENTS` exposed as `AppConfig.showBrilliantPalaAnnouncements` (with `@visibleForTesting` override for widget tests).
- **Testpress Endpoints & DataSource**: Three methods (`getStudentAnnouncements`, `getStudentAnnouncement`, `markStudentAnnouncementRead`) on `DataSource` targeting `/api/v3/student-announcements/`, `/api/v3/student-announcements/{id}/`, and `/api/v3/student-announcements/{id}/read/`.
- **Drawer Label**: Uses `Announcements` (`l10n.drawerPosts`) when LMS posts are hidden, or `Brilliant Pala Announcements` (`l10n.drawerBrilliantPalaAnnouncements`) if both feeds are enabled.
- **Plain-Text Safety & Read Sync**: Server provides plain text preserving visible URLs and line breaks, and `AnnouncementDetail` runs `HtmlToPlainText.convert` defensively so HTML fragments or links always render strictly as non-clickable text. Read sync fires once per open after valid detail loads, leaving content readable on read failure so reopening retries cleanly.
