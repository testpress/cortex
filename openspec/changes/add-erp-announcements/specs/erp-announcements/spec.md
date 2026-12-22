## ADDED Requirements

### Requirement: ERP Announcements Drawer Entry
The system SHALL display an "Announcement" entry with the bell icon in the dashboard drawer only when `SHOW_ERP_ANNOUNCEMENTS` is enabled and `BRILLIANT_PALA_ERP_API_KEY` is configured, navigating to `/erp-announcements`.

#### Scenario: Enabled with explicit config flag and API key
- **WHEN** `SHOW_ERP_ANNOUNCEMENTS` is true and `BRILLIANT_PALA_ERP_API_KEY` is non-empty
- **THEN** `AppConfig.showErpAnnouncements` is true, the dashboard drawer displays the "Announcement" item, and tapping it closes the drawer and navigates to `/erp-announcements`

#### Scenario: Disabled when flag is false or API key is missing
- **WHEN** `SHOW_ERP_ANNOUNCEMENTS` is false OR `BRILLIANT_PALA_ERP_API_KEY` is empty
- **THEN** `AppConfig.showErpAnnouncements` is false and the "Announcement" ERP menu item is hidden from the dashboard drawer

### Requirement: ERP Announcements API Integration
The system SHALL fetch announcement lists, announcement details, and mark announcements read via `POST` JSON requests to `AppConfig.bpErpBaseUrl` with `X-Api-Key` from `AppConfig.bpErpApiKey` and `studentno` set to the logged-in user's username, failing clearly if the key is missing.

#### Scenario: Fetch paginated announcement list
- **WHEN** the announcements provider loads page `P` with length `L` and a valid API key is configured
- **THEN** it sends `POST /mobileapi/announcements` with `{"studentno": <username>, "page": P, "length": L, "days": 90, "unread": 0}` and parses `data`, `total`, `unread`, `page`, `pages`, `length`, `from`, and `to`

#### Scenario: Missing API key fails fast without network call
- **WHEN** the API service is invoked with an empty `BRILLIANT_PALA_ERP_API_KEY`
- **THEN** it throws an `ApiException` indicating the API key is not configured without making an unauthenticated HTTP request

#### Scenario: API returns structured error payload
- **WHEN** the API returns `{"status": "error", "code": ..., "message": ...}` or a non-200 error response
- **THEN** the service throws a descriptive `ApiException` without exposing the API key

### Requirement: ERP Announcements List Screen
The system SHALL provide `BPElearnAnnouncementsScreen` built exclusively with neutral Core UI primitives showing a paginated table with columns `S.No.`, `Date` (formatted as `dd MMM yyyy`), `Subject`, and `Action` (`View`), `>= 48x48dp` interactive targets, localized semantics, pull-to-refresh, and a centered empty state.

#### Scenario: Announcements available
- **WHEN** the API returns one or more announcements
- **THEN** the table displays sequential row numbers based on `from`/page offset, formatted date (`dd MMM yyyy`), subject, and a `View` action button (`>= 48x48dp`) for each row

#### Scenario: Empty announcements list
- **WHEN** the API returns an empty `data` list
- **THEN** the table renders a centered `"No Announcement"` message inside a card surface below the header row

#### Scenario: Pagination across pages
- **WHEN** total pages exceed 1 and the user selects another page or `Next`/`Prev` (`>= 48x48dp` touch targets)
- **THEN** the screen fetches and displays the requested page of announcements

### Requirement: ERP Announcement Detail Modal & Read Sync
The system SHALL open a neutral modal dialog (`MotionPreferences`-aware) when tapping `View`, displaying the announcement subject, plain-text body without clickable URLs, and a `CLOSE` button, while marking the announcement as read.

#### Scenario: Viewing announcement detail with URL in message
- **WHEN** the student taps `View` on an announcement row
- **THEN** the app fetches `POST /mobileapi/announcement` with `studentno` and `id`, displays the subject and HTML-stripped plain-text message where URLs are rendered strictly as non-clickable text, calls `POST /mobileapi/announcementread`, and dismisses on tapping `CLOSE`
