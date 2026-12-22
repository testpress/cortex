## Why

Students using the Brilliant Pala app need to view official announcements published by administrators from the ERP system directly inside Cortex, matching the feature parity already implemented on Android and Web (ref Basecamp todo `10625182825` / `10603588607`).

## What Changes

- Add an `Announcement` menu item to the dashboard drawer (with bell icon) gated by Brilliant Pala ERP announcement configuration.
- Integrate Brilliant Pala Mobile Announcements API (`https://admissions.brilliantpala.org/mobileapi/...`) using the existing `bp_elearn` integration layer in `packages/core`:
  - `POST /mobileapi/announcements` (paginated announcement list)
  - `POST /mobileapi/announcement` (single announcement detail with HTML body)
  - `POST /mobileapi/announcementread` (idempotent mark-as-read action)
- Add `BPElearnAnnouncementsScreen` with tabular display (`S.No.`, `Date`, `Subject`, `Action`), centered empty state (`No Announcement`), pagination, pull-to-refresh, and a neutral detail dialog displaying the subject, plain-text body (URLs rendered strictly non-clickable), and a `CLOSE` action.
- Register the `/erp-announcements` route in `packages/testpress`.

## Capabilities

### New Capabilities
- `erp-announcements`: Paginated ERP announcement list, detail popup with non-clickable URL rendering, read-status synchronization, and sidebar navigation entry for Brilliant Pala.

## Impact

- **Config**: `packages/core/lib/data/config/app_config.dart` adds `showErpAnnouncements` (enabled via `SHOW_ERP_ANNOUNCEMENTS` or Brilliant Pala domains `brilliantpalalms.testpress.in` / `elearn.brilliantpala.org`).
- **Data Layer**: `packages/core/lib/data/integrations/bp_elearn/` adds announcement DTOs, API service, repository, and Riverpod providers.
- **UI & Localization**: `packages/core/lib/screens/bp_elearn_announcements_screen.dart` and `packages/core/lib/l10n/*.arb` add localized strings and neutral Core UI components.
- **Navigation**: `packages/testpress/lib/widgets/dashboard_drawer.dart` and `packages/testpress/lib/navigation/routes/global_routes.dart` wire the sidebar entry and route.
