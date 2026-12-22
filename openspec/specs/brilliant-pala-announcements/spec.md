# brilliant-pala-announcements Specification

## Purpose
Tenant-gated paginated student announcements screen, plain-text detail modal, read-status sync, and navigation for Brilliant Pala integrated into `bp_elearn`.
## Requirements
### Requirement: Brilliant Pala Announcements Drawer Entry and Route
The system SHALL display `"Brilliant Pala Announcements"` with `LucideIcons.bell` in the dashboard drawer and allow navigation to `/brilliant-pala/announcements` only when `AppConfig.isBrilliantPala` (matching `brilliantpalalms.testpress.in` or `elearn.brilliantpala.org`) is true AND `AppConfig.brilliantPalaApiKey` is non-empty, redirecting direct unauthorized navigation back to `/home`.

#### Scenario: Enabled for Brilliant Pala hosts with API key
- **WHEN** `API_BASE_URL` uses host `brilliantpalalms.testpress.in` or `elearn.brilliantpala.org` AND `BRILLIANT_PALA_ERP_API_KEY` is non-empty
- **THEN** `AppConfig.showBrilliantPalaAnnouncements` is true, the dashboard drawer displays `"Brilliant Pala Announcements"` with `LucideIcons.bell` regardless of `postsEnabled`, and tapping it closes the drawer and navigates to `/brilliant-pala/announcements`

#### Scenario: Disabled when host differs or API key is empty
- **WHEN** `API_BASE_URL` uses another host OR `BRILLIANT_PALA_ERP_API_KEY` is empty
- **THEN** `AppConfig.showBrilliantPalaAnnouncements` is false, the drawer item is hidden, and navigating directly to `/brilliant-pala/announcements` redirects to `/home`

### Requirement: Brilliant Pala Mobile Announcements Integration
The system SHALL fetch announcement lists, announcement details, and mark-read acknowledgements via `BPElearnExamApiService` and `BPElearnExamRepository` using `POST /mobileapi/announcements`, `POST /mobileapi/announcement`, and `POST /mobileapi/announcementread` on `https://admissions.brilliantpala.org` with `X-Api-Key` from `AppConfig.brilliantPalaApiKey` and `studentno` from the logged-in user's username.

#### Scenario: Fetch paginated announcements list
- **WHEN** `bPElearnAnnouncementsProvider(page: P)` loads for a signed-in student
- **THEN** `BPElearnExamApiService.fetchAnnouncements` sends `POST /mobileapi/announcements` with `studentno`, `page`, `length`, `days`, and `unread` and parses `AnnouncementPage`

#### Scenario: Fetch detail and mark as read
- **WHEN** `bPElearnAnnouncementDetailProvider(id: id)` returns an unread announcement
- **THEN** the detail modal calls `bPElearnAnnouncementReadActionProvider.notifier.markAsRead(id)` once via `POST /mobileapi/announcementread` and invalidates `bPElearnAnnouncementsProvider` on confirmation, logging errors under `kDebugMode` while leaving content readable so reopening retries

#### Scenario: Structured ERP error mapping and localized UI rendering
- **WHEN** the API returns a structured `status: "error"` payload or missing/malformed error
- **THEN** `BPElearnExamApiService` maps the ERP `code` and HTTP status to `ApiErrorType` (`unauthorized`, `forbidden`, `notFound`, `rateLimited`, `badRequest`, `serverError`, or `malformedResponse`) and `AppErrorView` renders localized copy (`sessionExpiredFallbackMessage` for `unauthorized`/`forbidden`, `errorServerMessage` for `serverError`, `errorSetupConnectionMessage` for `noInternet`, or `errorGenericMessage` otherwise) without exposing raw English exception text

### Requirement: Student Announcements Screen and Plain-Text Modal
The system SHALL provide `AnnouncementsScreen` with neutral Core UI primitives displaying columns `S.No.`, `Date`, `Subject`, and `Action` (`View`), `>= 48x48dp` interactive targets, numbered pagination, pull-to-refresh, centered `"No Announcement"` empty state, and a compact `MotionPreferences`-aware detail modal rendering message content via shared `HtmlToPlainText`.

#### Scenario: Empty announcements list
- **WHEN** `AnnouncementPage.items` is empty
- **THEN** the screen displays a centered `"No Announcement"` empty state inside the table card

#### Scenario: Detail modal with URL in body
- **WHEN** the user taps `View` on an announcement row
- **THEN** the modal displays the subject and plain-text body with visible non-clickable URLs via `HtmlToPlainText.convert` and dismisses when tapping `Close`
