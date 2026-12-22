## Context

Brilliant Pala already has an ERP integration module in `packages/core/lib/data/integrations/bp_elearn/` and `BPElearnMyResultsScreen` in `packages/core/lib/screens/bp_elearn_my_results_screen.dart`, wired into `packages/testpress` via `dashboard_drawer.dart` and `global_routes.dart`.

The ERP Announcements API (`Brilliant Pala Mobile API: Announcements v1.0`) exposes three `POST` JSON endpoints under `https://admissions.brilliantpala.org/mobileapi/` authenticated with the same `X-Api-Key` used by the Performance Analysis API and scoped by `studentno` (`UserDto.username`).

## Goals / Non-Goals

- **Goals**:
  - Reuse the `bp_elearn` integration folder, naming conventions, neutral Core UI primitives, and Riverpod patterns.
  - Keep announcement data online-only (no Drift database caching, matching `BPElearnExamRepository`).
  - Render announcement message bodies as clean plain text with URLs non-clickable (matching Android PR `#604` requirement).
  - Never log or expose `X-Api-Key` in UI or error messages.
- **Non-Goals**:
  - Modifying the existing LMS posts-based announcements screen (`/announcements`).
  - Replacing admin-side ERP workflows.

## Decisions

- **Feature Gate**: `AppConfig.showErpAnnouncements` checks an explicit `bool.fromEnvironment('SHOW_ERP_ANNOUNCEMENTS')` override or Brilliant Pala API hosts (`brilliantpalalms.testpress.in` and `elearn.brilliantpala.org`), with `@visibleForTesting` override support for deterministic tests.
- **Dedicated Dio Instance**: `BPElearnAnnouncementApiService` uses a dedicated `Dio` configured with base URL `https://admissions.brilliantpala.org`, `Content-Type: application/json`, `Cache-Control: no-store`, and `X-Api-Key` header rather than sharing Testpress auth interceptors.
- **Plain-Text HTML Rendering in Modal**: `BPElearnAnnouncementDetailDto` / pure formatting helper converts `<br>` and block closing tags into line breaks, strips HTML tags, and decodes common HTML entities so links appear as plain non-clickable text inside `AppText`.
- **Neutral Dialog**: Uses `showGeneralDialog` styled with `Design.of(context)` tokens (mirroring `app_confirmation_dialog.dart`) so zero Material/Cupertino widgets are introduced in `packages/core`.
