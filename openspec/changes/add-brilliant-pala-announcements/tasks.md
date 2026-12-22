## 1. OpenSpec, Config & CI Secret

- [x] 1.1 Update OpenSpec change `add-brilliant-pala-announcements` for `BPElearnExamApiService` / `BPElearnExamRepository` reuse and `bp_elearn_provider.dart` rename.
- [x] 1.2 Gate `AppConfig.showBrilliantPalaAnnouncements` on `isBrilliantPala && brilliantPalaApiKey.trim().isNotEmpty`, warn in `client_utils.dart` when Brilliant Pala builds miss `BRILLIANT_PALA_ERP_API_KEY`, and document the shared-secret trade-off and rotation steps in `design.md`.

## 2. Existing `bp_elearn` Data Layer & Codegen

- [x] 2.1 Add `AnnouncementSummary`, `AnnouncementPage`, and `AnnouncementDetail` DTOs in `packages/core/lib/data/integrations/bp_elearn/models/bp_elearn_announcement_dto.dart` using `HtmlToPlainText`.
- [x] 2.2 Add `fetchAnnouncements`, `fetchAnnouncementDetail`, and `markAnnouncementRead` methods to `BPElearnExamApiService` with structured ERP error mapping to `ApiErrorType`.
- [x] 2.3 Add `getAnnouncements`, `getAnnouncementDetail`, and `markAnnouncementRead` methods to `BPElearnExamRepository`.
- [x] 2.4 Rename `bp_elearn_exam_provider.dart` to `bp_elearn_provider.dart`, add `bPElearnAnnouncements`, `bPElearnAnnouncementDetail`, and `BPElearnAnnouncementReadAction` providers, update `core.dart` exports, and regenerate `bp_elearn_provider.g.dart`.

## 3. UI, Navigation & Tests

- [x] 3.1 Update `AnnouncementsScreen`, `AnnouncementTable`, and detail modal to use `bPElearn*` providers and localized error copy (`localizedAnnouncementErrorMessage`) so raw English exception strings are never shown.
- [x] 3.2 Update unit and widget tests for `BPElearnExamApiService`, `BPElearnExamRepository`, `bp_elearn_provider`, `AnnouncementsScreen`, `DashboardDrawer`, and `/brilliant-pala/announcements`, then verify with `dart format`, `flutter analyze`, and `flutter test`.
