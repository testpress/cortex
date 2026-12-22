## ADDED Requirements

### Requirement: ERP Announcements Drawer Entry
The system SHALL display an "Announcement" entry with a bell icon in the dashboard drawer when ERP announcements are enabled for the tenant, navigating to the ERP Announcements screen.

#### Scenario: Enabled for Brilliant Pala configuration or domain
- **WHEN** `AppConfig.showErpAnnouncements` is true (including `brilliantpalalms.testpress.in`, `elearn.brilliantpala.org`, or `SHOW_ERP_ANNOUNCEMENTS=true`)
- **THEN** the dashboard drawer displays the "Announcement" item with a bell icon and tapping it closes the drawer and navigates to `/erp-announcements`

#### Scenario: Disabled for other tenants
- **WHEN** `AppConfig.showErpAnnouncements` is false
- **THEN** the "Announcement" ERP menu item is hidden from the dashboard drawer

### Requirement: ERP Announcements API Integration
The system SHALL fetch announcement lists, announcement details, and mark announcements read via `POST` JSON requests to `https://admissions.brilliantpala.org` with `X-Api-Key` authentication and `studentno` set to the logged-in user's username.

#### Scenario: Fetch paginated announcement list
- **WHEN** the announcements provider loads page `P` with length `L`
- **THEN** it sends `POST /mobileapi/announcements` with `{"studentno": <username>, "page": P, "length": L, "days": 90, "unread": 0}` and parses `data`, `total`, `unread`, `page`, `pages`, `length`, `from`, and `to`

#### Scenario: API returns structured error payload
- **WHEN** the API returns `{"status": "error", "code": ..., "message": ...}` or a non-200 error response
- **THEN** the service throws a descriptive exception without exposing the API key

### Requirement: ERP Announcements List Screen
The system SHALL provide `BPElearnAnnouncementsScreen` built exclusively with neutral Core UI primitives showing a paginated table with columns `S.No.`, `Date` (formatted as `dd MMM yyyy`), `Subject`, and `Action` (`View`), plus pull-to-refresh and a centered empty state.

#### Scenario: Announcements available
- **WHEN** the API returns one or more announcements
- **THEN** the table displays sequential row numbers based on `from`/page offset, formatted date (`dd MMM yyyy`), subject, and a `View` action button for each row

#### Scenario: Empty announcements list
- **WHEN** the API returns an empty `data` list
- **THEN** the table renders a centered `"No Announcement"` message below the header row

#### Scenario: Pagination across pages
- **WHEN** total pages exceed 1 and the user selects another page or `Next`/`Prev`
- **THEN** the screen fetches and displays the requested page of announcements

### Requirement: ERP Announcement Detail Modal & Read Sync
The system SHALL open a neutral modal dialog when tapping `View`, displaying the announcement subject, plain-text body without clickable URLs, and a `CLOSE` button, while marking the announcement as read.

#### Scenario: Viewing announcement detail with URL in message
- **WHEN** the student taps `View` on an announcement row
- **THEN** the app fetches `POST /mobileapi/announcement` with `studentno` and `id`, displays the subject and HTML-stripped plain-text message where URLs are rendered strictly as non-clickable text, calls `POST /mobileapi/announcementread`, and dismisses on tapping `CLOSE`
