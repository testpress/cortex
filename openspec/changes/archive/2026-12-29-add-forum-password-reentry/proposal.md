## Why

Students using shared or unattended devices (such as hostel or lab tablets) can stay signed in to Cortex, allowing another person to open the Discussion Forum under their account. Requiring password re-entry before opening the Discussion Forum confirms the student's identity and keeps forum activity accountable, matching the step-up authentication behavior already used on the Brilliant Pala web portal.

## What Changes

- Add a compile-time `REQUIRE_FORUM_PASSWORD_REENTRY` flag (default `false`) in `AppConfig` and enable it in `config/elearn_brilliantpala.json` so only Brilliant Pala prompts before opening the Discussion Forum.
- Add `ApiEndpoints.verifyPassword` (`/api/v3/auth/verify-password/`), `AuthApiService.verifyPassword`, `AuthRepository.verifyPassword`, and `StepUpAuthNotifier` (`stepUpAuthProvider`) to verify the current user's password without creating a new login session or triggering parallel-login restrictions, caching verification for the server-returned window (`120` seconds / 2 minutes) and clearing it on logout.
- Add a reusable neutral `VerifyPasswordDialog` (`Verify it's really you`) matching the web step-up modal flow (empty-field guard, incorrect password error, 429 rate-limit cooldown countdown, cancel, and password visibility toggle).
- Gate Discussion Forum entry in `DashboardDrawer` and wrap `/home/discussions/forum` routes (`ForumPostsListScreen`, `ForumPostCreateScreen`, `ForumPostDetailScreen`) in `ForumPasswordGate` so both drawer taps and direct deep links/bookmarks require verification before loading forum content.

## Capabilities

### Modified Capabilities
- `global-forum-feed`: Require password re-entry before accessing Discussion Forum when `REQUIRE_FORUM_PASSWORD_REENTRY` is enabled, honoring a 2-minute step-up verification window cleared on logout.

## Impact

- `config/elearn_brilliantpala.json`
- `packages/core/lib/data/config/app_config.dart`
- `packages/core/lib/network/api_endpoints.dart`
- `packages/core/lib/data/auth/auth_api_service.dart`
- `packages/core/lib/data/auth/auth_repository.dart`
- `packages/core/lib/data/auth/step_up_auth_provider.dart`
- `packages/core/lib/data/auth/auth_provider.dart`
- `packages/core/lib/data/auth/types/auth_exception.dart`
- `packages/core/lib/widgets/verify_password_dialog.dart`
- `packages/core/lib/l10n/`
- `packages/testpress/lib/widgets/dashboard_drawer.dart`
- `packages/testpress/lib/widgets/forum_password_gate.dart`
- `packages/testpress/lib/navigation/routes/home_routes.dart`
- Backend companion in `testpress_python`: `POST /api/v3/auth/verify-password/` (DRF JWT endpoint mirroring `StepUpAuthenticateView` without CSRF/session cookies).
