## Context

White-label client "Delhi IAS Academy" requires specific UI tailoring:
1. Reordering bottom navigation to `Home -> Store -> My Course -> Doubt -> Profile`.
2. Renaming the study tab to "My Course".
3. Renaming the "What's New" section to "Posts".
4. Hiding Live Classes from dashboard and drawer menu.
5. Hiding Offline Exams from drawer menu.

## Goals / Non-Goals

**Goals:**
- Provide compile-time environment flags in `AppConfig` allowing white-label clients to configure menu items, section titles, and bottom navigation order.
- Preserve existing default behavior across all other clients if flags are omitted.
- Add `config/delhiiasacademy.json` containing the specific definitions for Delhi IAS Academy.

**Non-Goals:**
- Rewriting backend API endpoints or altering network payloads.

## Decisions

- **Decision 1: Use `--dart-define` environment strings in `AppConfig`:**
  - Define `SHOW_LIVE_CLASSES_CALENDAR` (defaults to true).
  - Define `SHOW_CONTEXTUAL_HERO` (defaults to true).
  - Define `SHOW_OFFLINE_EXAMS` (defaults to true).
  - Define `WHATS_NEW_TITLE` (defaults to empty string, fallback to localized title).
  - Define `STUDY_TAB_LABEL` (defaults to empty string, fallback to localized title or backend setting).
  - Define `BOTTOM_NAV_TABS` (comma-separated list, e.g. `home,store,study,doubt,profile`).

- **Decision 2: Support `NavTab.doubt` in `app_router.dart`:**
  - Add `NavTab.doubt` pointing to `/home/discussions/doubts` so doubts can be hosted in the bottom navigation shell.

## Risks / Trade-offs

- [Risk: Invalid bottom nav IDs in config] → Mitigation: Silently filter out unrecognized IDs and default to standard tabs if none match.
