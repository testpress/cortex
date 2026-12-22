## ADDED Requirements

### Requirement: Brilliant Pala Announcements Drawer Entry and Route
The system SHALL display a bell-icon announcements entry in the dashboard drawer and allow navigation to `/brilliant-pala/announcements` only when `AppConfig.showBrilliantPalaAnnouncements` (`SHOW_BRILLIANT_PALA_ANNOUNCEMENTS`) is true, redirecting direct unauthorized navigation back to `/home`.

#### Scenario: Enabled with explicit config flag
- **WHEN** `SHOW_BRILLIANT_PALA_ANNOUNCEMENTS` is true
- **THEN** `AppConfig.showBrilliantPalaAnnouncements` is true, the dashboard drawer renders the item with `LucideIcons.bell` (`Announcements` when sole feed, or `Brilliant Pala Announcements` when LMS posts are also enabled), and tapping it closes the drawer and navigates to `/brilliant-pala/announcements`

#### Scenario: Disabled when flag is false
- **WHEN** `SHOW_BRILLIANT_PALA_ANNOUNCEMENTS` is false
- **THEN** `AppConfig.showBrilliantPalaAnnouncements` is false, the drawer item is hidden, and navigating directly to `/brilliant-pala/announcements` redirects to `/home`

### Requirement: Student Announcements DataSource Integration
The system SHALL fetch paginated `AnnouncementSummary` lists, `AnnouncementDetail` records, and mark-read acknowledgements through Testpress `DataSource` endpoints (`GET /api/v3/student-announcements/`, `GET /api/v3/student-announcements/{id}/`, and `PUT /api/v3/student-announcements/{id}/read/`), reusing `PaginatedResponseDto<AnnouncementSummary>`.

#### Scenario: Fetch paginated announcements list
- **WHEN** `getStudentAnnouncements(page: P)` is called
- **THEN** `HttpDataSource` sends `GET /api/v3/student-announcements/` with `page: P` and parses `PaginatedResponseDto<AnnouncementSummary>`

#### Scenario: Fetch detail and mark as read
- **WHEN** `getStudentAnnouncement(id)` returns an unread announcement
- **THEN** the detail modal calls `markStudentAnnouncementRead(id)` once via `PUT /api/v3/student-announcements/{id}/read/` and refreshes the list only after confirmation, leaving the announcement readable if mark-read fails

### Requirement: Student Announcements Screen and Plain-Text Modal
The system SHALL provide `AnnouncementsScreen` with neutral Core UI primitives displaying columns `S.No.`, `Date`, `Subject`, and `Action` (`View`), `>= 48x48dp` interactive targets, numbered pagination, pull-to-refresh, centered `"No Announcement"` empty state, and a `MotionPreferences`-aware detail modal rendering message content via shared `HtmlToPlainText`.

#### Scenario: Empty announcements list
- **WHEN** `PaginatedResponseDto<AnnouncementSummary>.results` is empty
- **THEN** the screen displays a centered `"No Announcement"` empty state inside the table card

#### Scenario: Detail modal with URL in body
- **WHEN** the user taps `View` on an announcement row
- **THEN** the modal displays the subject and plain-text body with visible non-clickable URLs via `HtmlToPlainText.convert` and dismisses when tapping `Close`
