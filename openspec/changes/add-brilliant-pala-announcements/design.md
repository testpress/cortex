## Context

PR `#245` already established the Brilliant Pala integration layer in `packages/core/lib/data/integrations/bp_elearn/` (`BPElearnExamApiService`, `BPElearnExamRepository`, and `bp_elearn_exam_provider.dart`) to call Brilliant Pala's portal server directly outside the Testpress LMS `DataSource`. Adding announcement endpoints to `BPElearnExamApiService` and `BPElearnExamRepository`, and renaming `bp_elearn_exam_provider.dart` to `bp_elearn_provider.dart`, avoids needing new Testpress backend routes while reusing the existing online-only integration pattern.

## Goals / Non-Goals

- **Goals**:
  - Derive Brilliant Pala visibility from shared `AppConfig.isBrilliantPala` (matching `brilliantpalalms.testpress.in` and `elearn.brilliantpala.org`) for both `showExamResults` and `showBrilliantPalaAnnouncements`.
  - Reuse `BPElearnExamApiService` and `BPElearnExamRepository` for `/mobileapi/announcements`, `/mobileapi/announcement`, and `/mobileapi/announcementread` without modifying Testpress LMS `DataSource`.
  - Keep `BRILLIANT_PALA_ERP_API_KEY` out of source control by reading it from `--dart-define=BRILLIANT_PALA_ERP_API_KEY` and forwarding it from CI workflows/build scripts.
  - Extract a reusable `HtmlToPlainText` utility in `packages/core/lib/utils/html_to_plain_text.dart` (with public entity decoding) shared by announcements and forum comments.
- **Non-Goals**:
  - Adding Testpress backend proxy routes (`/api/v3/student-announcements/...`) or modifying `DataSource`.
  - Caching announcements in Drift DB or adding a custom drawer icon hook.

## Decisions

- **Reuse Existing `bp_elearn` Service & Repository**: Add `fetchAnnouncements`, `fetchAnnouncementDetail`, and `markAnnouncementRead` inside `BPElearnExamApiService` (`static const` endpoints under `https://admissions.brilliantpala.org`), keeping a separate TLS-verified `Dio` for `admissions.brilliantpala.org` while keeping `badCertificateCallback` scoped to `65.108.62.51` for `/studentexamapi`.
- **Provider Consolidation**: Rename `bp_elearn_exam_provider.dart` to `bp_elearn_provider.dart` and define `bPElearnAnnouncements`, `bPElearnAnnouncementDetail`, and `@Riverpod(keepAlive: true) class BPElearnAnnouncementReadAction` alongside the existing exam providers.
- **Drawer Label**: Always displays `l10n.drawerBrilliantPalaAnnouncements` (`"Brilliant Pala Announcements"`) independently of `postsEnabled` or `postsLabel`.
- **Plain-Text Safety & Read Sync**: `AnnouncementDetail` formats HTML bodies via `HtmlToPlainText.convert` so links appear strictly as non-clickable text. Read sync invokes `bPElearnAnnouncementReadActionProvider.notifier.markAsRead(detail.id)` once per open after valid detail loads, invalidating `bPElearnAnnouncementsProvider` on confirmation and logging failures in debug mode while leaving content readable so reopening retries.
