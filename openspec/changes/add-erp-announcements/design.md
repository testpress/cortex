## Context

Brilliant Pala already has an ERP integration module in `packages/core/lib/data/integrations/bp_elearn/` and `BPElearnMyResultsScreen` in `packages/core/lib/screens/bp_elearn_my_results_screen.dart`, wired into `packages/testpress` via `dashboard_drawer.dart` and `global_routes.dart`.

The ERP Announcements API (`Brilliant Pala Mobile API: Announcements v1.0`) exposes three `POST` JSON endpoints under `AppConfig.bpErpBaseUrl` (defaulting to `https://admissions.brilliantpala.org`) authenticated via `X-Api-Key` (`BRILLIANT_PALA_ERP_API_KEY`) and scoped by `studentno` (`UserDto.username`).

## Goals / Non-Goals

- **Goals**:
  - Reuse the `bp_elearn` integration folder, neutral Core UI primitives, and Riverpod `@riverpod` DI patterns.
  - Keep announcement data online-only (no Drift database caching, matching `BPElearnExamRepository`).
  - Keep the API key strictly out of source control by reading `BRILLIANT_PALA_ERP_API_KEY` from `--dart-define` and disabling the feature when absent.
  - Render announcement message bodies as clean plain text with URLs non-clickable (matching Android PR `#604` requirement).
  - Ensure WCAG 2.5.5 touch targets (`>= 48x48dp`), `MotionPreferences` dialog transitions, and full `l10n` coverage.
- **Non-Goals**:
  - Modifying the existing LMS posts-based announcements screen (`/announcements`).
  - Routing external ERP APIs through Testpress LMS `DataSource` / `HttpDataSource` (documented in ADR `0011-bp-elearn-erp-announcements.md`).

## Decisions

- **Feature Gate & Secret Injection**: `AppConfig.showErpAnnouncements` checks the explicit compile-time flag `SHOW_ERP_ANNOUNCEMENTS` AND a non-empty `BRILLIANT_PALA_ERP_API_KEY` (no hostname substring sniffing and no hardcoded fallback key). Release/client scripts (`app/scripts/prepare_release.dart`, `app/scripts/client_utils.dart`, and release GitHub Actions workflows) forward `BRILLIANT_PALA_ERP_API_KEY` (`brilliant_pala_erp_api_key`) from CI secrets/env into `--dart-define` / `dart_defines.json`. `AppConfig.bpErpBaseUrl` defaults to `https://admissions.brilliantpala.org` and can be overridden via `BP_ERP_BASE_URL`.
- **Unauthenticated Fail-Loud Behavior**: `bPElearnAnnouncements` and `bPElearnAnnouncementDetail` throw `ApiException(type: ApiErrorType.unauthorized)` when no logged-in username is present rather than returning an empty DTO.
- **Dedicated `@riverpod` `Dio` Provider**: `bPElearnAnnouncementDioProvider` supplies a dedicated `Dio` instance without Testpress `AuthInterceptor`, preventing Testpress JWT leakage to the external ERP host and preventing ERP 401 responses from triggering LMS logout. `BPElearnAnnouncementRepository` stays internal to `packages/core` (not re-exported from `core.dart`).
- **Plain-Text HTML Rendering in Modal**: `BPElearnAnnouncementDetailDto` converts `<br>` and block closing tags into line breaks, strips HTML tags, and decodes common HTML entities so links appear as plain non-clickable text inside `AppText`.
- **Neutral Dialog & Modular Widgets**: Uses `showGeneralDialog` with `MotionPreferences` and `Navigator.of(dialogContext).pop()` (as `showGeneralDialog` pushes a modal overlay route rather than a GoRouter destination), split into focused table, pagination, detail dialog, and icon widgets under `packages/core/lib/screens/bp_elearn_announcements/`.
