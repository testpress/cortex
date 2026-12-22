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

- **Reuse Existing `bp_elearn` Service & Repository**: Add `fetchAnnouncements`, `fetchAnnouncementDetail`, and `markAnnouncementRead` inside `BPElearnExamApiService` (`static const` endpoints under `https://admissions.brilliantpala.org`), keeping a separate TLS-verified `Dio` for `admissions.brilliantpala.org` while keeping `badCertificateCallback` scoped to `65.108.62.51` for `/studentexamapi`. Structured ERP error `code` fields and HTTP status codes map to `ApiErrorType` via a uniform lookup table, and UI error views always supply localized strings instead of raw exception messages.
- **Provider Consolidation (Requested Rename)**: Renamed `bp_elearn_exam_provider.dart` to `bp_elearn_provider.dart` per senior reviewer request (`BPElearnExamApiService` review) and defined `bPElearnAnnouncements`, `bPElearnAnnouncementDetail`, and `@Riverpod(keepAlive: true) class BPElearnAnnouncementReadAction` alongside the existing exam providers.
- **Feature & Key Gate**: `AppConfig.showBrilliantPalaAnnouncements` requires both `isBrilliantPala` and a non-empty `brilliantPalaApiKey` so misconfigured builds without `BRILLIANT_PALA_ERP_API_KEY` fail closed instead of exposing a broken menu entry; `client_utils.dart` warns at build time if a Brilliant Pala build lacks the key.
- **Security Trade-Off & Key Rotation**: Compiling `BRILLIANT_PALA_ERP_API_KEY` via `--dart-define` embeds a shared client secret alongside client-supplied `studentno` in release binaries (matching PR `#245`'s direct-ERP precedent). This accepted interim trade-off requires rotating the key leaked in earlier branch commit `ee32e77`, setting the rotated `BRILLIANT_PALA_ERP_API_KEY` repository secret, confirming `admissions.brilliantpala.org/mobileapi/*` allows mobile client traffic, and squash-merging PR `#494` so `ee32e77` stays out of `main` history (long-term follow-up: per-student server auth and moving `_examApiToken` to a define).
- **Drawer Label**: Always displays `l10n.drawerBrilliantPalaAnnouncements` (`"Brilliant Pala Announcements"`) independently of `postsEnabled` or `postsLabel`.
- **Plain-Text Safety & Best-Effort Read Sync**: `AnnouncementDetail` formats HTML bodies via `HtmlToPlainText.convert` so links appear strictly as non-clickable text. Read sync invokes `bPElearnAnnouncementReadActionProvider.notifier.markAsRead(detail.id)` once per open after valid detail loads, invalidating `bPElearnAnnouncementsProvider` on confirmation. Mark-read failures are logged only under `kDebugMode` (silent in release builds as best-effort so reading is never blocked) and reopening retries read sync.
