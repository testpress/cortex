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
2. **Environment-Injected Configuration (`AppConfig`)**:
   - `AppConfig.bpErpApiKey` (`String.fromEnvironment('BP_ERP_API_KEY')`) and `AppConfig.bpErpBaseUrl` (`String.fromEnvironment('BP_ERP_BASE_URL', defaultValue: 'https://admissions.brilliantpala.org')`) provide build-time config with zero hardcoded credentials in source.
   - `AppConfig.showErpAnnouncements` requires both `SHOW_ERP_ANNOUNCEMENTS=true` and a non-empty `BP_ERP_API_KEY`, disabling the menu entry safely when unconfigured.
   - `BPElearnAnnouncementApiService` validates that `_apiKey` is non-empty before issuing any HTTP request.
3. **Online-Only Repository (`BPElearnAnnouncementRepository`)**:
   - Exposes `getAnnouncements`, `getAnnouncementDetail`, and `markAsRead` directly without Drift persistence so read state and announcement visibility reflect live ERP server state.

## Consequences
- **Positive**: No credentials are committed in source or bundled when `BP_ERP_API_KEY` is omitted; builds without the key fail safely with the drawer item hidden and clear API configuration errors if navigated directly.
- **Positive**: Complete isolation from Testpress LMS `AuthInterceptor` and `HttpDataSource`.
- **Negative**: Builds enabling ERP announcements must supply `--dart-define=BP_ERP_API_KEY=<secret>` at build time alongside `--config=config/elearn_brilliantpala.json`.
