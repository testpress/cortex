## Why

Different white-label clients (such as Delhi IAS Academy) require specific custom UI configurations, including customized bottom navigation sequence and labels, hiding unneeded drawer items (such as Live Classes, Offline Exams), and custom section titles on the dashboard.

## What Changes

- Add compile-time `AppConfig` feature flags for `SHOW_LIVE_CLASSES_CALENDAR`, `SHOW_CONTEXTUAL_HERO`, `SHOW_OFFLINE_EXAMS`, `WHATS_NEW_TITLE`, `STUDY_TAB_LABEL`, and `BOTTOM_NAV_TABS`.
- Conditionally render Live Classes and Offline Exams in `DashboardDrawer` based on these flags.
- Conditionally render `DashboardLiveSectionCard` in `paid_active_home_screen.dart` based on `SHOW_CONTEXTUAL_HERO`.
- Allow custom bottom navigation order and labels in `NavTab` / `app_router.dart`, including support for the Doubt tab.
- Support custom "What's New" section title in `LessonCardsSectionWrapper`.
- Add client configuration file `config/delhiiasacademy.json`.

## Capabilities

### New Capabilities
- `client-ui-customization`: Configurable navigation ordering, section titles, and feature visibility via client environment definitions.

### Modified Capabilities

## Impact

- `packages/core/lib/data/config/app_config.dart`
- `packages/testpress/lib/widgets/dashboard_drawer.dart`
- `packages/testpress/lib/screens/dashboard/paid_active_home_screen.dart`
- `packages/testpress/lib/screens/dashboard/widgets/lesson_cards_section_wrapper.dart`
- `packages/testpress/lib/navigation/app_router.dart`
- `config/delhiiasacademy.json`
