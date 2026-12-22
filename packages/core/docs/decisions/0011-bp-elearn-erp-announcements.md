# 0011: Brilliant Pala ERP Announcements Integration Boundary

## Status
Accepted

## Context
Brilliant Pala students require access to official ERP announcements served by an external system (`admissions.brilliantpala.org/mobileapi/...`) using an `X-Api-Key` header and `studentno` (`UserDto.username`) identifier.

Cortex's primary `DataSource` / `HttpDataSource` / `dioProvider` stack targets the institute's Testpress LMS backend (`AppConfig.apiBaseUrl`), attaches Testpress JWT `Authorization` headers via `AuthInterceptor`, and triggers a full app logout when an upstream response returns HTTP `401 Unauthorized`.

Routing external ERP requests through `dioProvider` or `HttpDataSource` would:
1. Send the student's Testpress LMS JWT token to a third-party ERP host.
2. Risk triggering a Testpress session-expired logout if the ERP server returns `401`.
3. Couple external tenant-specific ERP payloads into the shared LMS `DataSource` contract and `MockDataSource`.

## Decision
Keep the Brilliant Pala ERP announcements integration in `packages/core/lib/data/integrations/bp_elearn/` alongside `BPElearnExamApiService`, with explicit boundaries:

1. **Isolated `Dio` Provider (`bPElearnAnnouncementDioProvider`)**:
   - Constructed via `@riverpod` without `AuthInterceptor`, so Testpress JWTs never leave LMS hosts and ERP auth errors are surfaced locally via `ApiException`.
2. **Environment-Injected Configuration (`AppConfig`) & Build Wiring**:
   - `AppConfig.bpErpApiKey` (`String.fromEnvironment('BRILLIANT_PALA_ERP_API_KEY')`) and `AppConfig.bpErpBaseUrl` (`String.fromEnvironment('BP_ERP_BASE_URL', defaultValue: 'https://admissions.brilliantpala.org')`) provide build-time config with zero hardcoded credentials in source.
   - `AppConfig.showErpAnnouncements` requires both `SHOW_ERP_ANNOUNCEMENTS=true` (in `config/elearn_brilliantpala.json`) and a non-empty `BRILLIANT_PALA_ERP_API_KEY`, disabling the menu entry safely when unconfigured.
   - Release and client build scripts (`app/scripts/prepare_release.dart`, `app/scripts/client_utils.dart`, `.github/workflows/deploy.yml`, `.github/workflows/android-release.yml`, `.github/workflows/ios-release.yml`, `.github/workflows/generate_client_app.yaml`) forward optional `BRILLIANT_PALA_ERP_API_KEY` (`brilliant_pala_erp_api_key`) from CI secrets/env into `--dart-define` / `dart_defines.json`.
   - `BPElearnAnnouncementApiService` validates that `_apiKey` is non-empty before issuing any HTTP request, and providers throw `ApiException` if the user is unauthenticated (`username.isEmpty`).
3. **Online-Only Repository (`BPElearnAnnouncementRepository`)**:
   - Kept internal to `packages/core` (not re-exported from `core.dart`), exposing `getAnnouncements`, `getAnnouncementDetail`, and `markAsRead` directly without Drift persistence so read state reflects live ERP server state.
4. **Accepted Shared Client Secret Trade-Off**:
   - Because Brilliant Pala's Mobile API v1.0 requires a static `X-Api-Key` header directly from the mobile app, injecting `BRILLIANT_PALA_ERP_API_KEY` via `--dart-define` removes the secret from git but still embeds a shared secret in compiled client binaries. Key rotation and moving ERP calls behind a backend-issued per-student token/proxy on `testpress_python` are accepted as the durable follow-up architecture.

## Consequences
- **Positive**: No credentials are committed in source; builds omitting `BRILLIANT_PALA_ERP_API_KEY` fail safely with the drawer item hidden and clear API configuration errors if navigated directly.
- **Positive**: Complete isolation from Testpress LMS `AuthInterceptor` and `HttpDataSource`.
- **Negative**: Builds enabling ERP announcements must configure `BRILLIANT_PALA_ERP_API_KEY` (`brilliant_pala_erp_api_key`) in GitHub Secrets / `--dart-define`; compiled binaries still carry the shared key until migrated to a backend proxy.
