## 1. Config & Verification API (`packages/core` & `config`)

- [x] 1.1 Add `REQUIRE_FORUM_PASSWORD_REENTRY` flag (default `false`) to `packages/core/lib/data/config/app_config.dart` and enable it in `config/elearn_brilliantpala.json`.
- [x] 1.2 Add `ApiEndpoints.verifyPassword` (`'/api/v3/auth/verify-password/'`), `VerifyPasswordRateLimitedException`, `AuthApiService.verifyPassword`, and `AuthRepository.verifyPassword`.
- [x] 1.3 Add `stepUpAuthProvider` (`StepUpAuthState` / `StepUpAuthNotifier`) tracking the 2-minute verification window and reset it during `AuthNotifier._runCleanup()` on logout.

## 2. Backend Verify-Password API (`testpress_python`)

- [x] 2.1 Add DRF JWT `VerifyPasswordView` (`POST /api/v3/auth/verify-password/`) in `testpress/apps/api/v3/auth/views.py` and `urls.py` reusing `authenticate(...)`, `5/min` rate limiting, and `STEP_UP_AUTHENTICATION_SETTINGS["window_seconds"]`.
- [x] 2.2 Add unit tests in `testpress/tests/api/v3/auth/test_views.py` covering valid password, invalid password, missing password, unauthenticated access, and no session/Visitor mutation.

## 3. UI Prompt & Forum Route Guard (`packages/core` & `packages/testpress`)

- [x] 3.1 Add localization strings in `packages/core/lib/l10n/app_en.arb` (and regenerate `l10n`) and create neutral `VerifyPasswordDialog` (`packages/core/lib/widgets/verify_password_dialog.dart`).
- [x] 3.2 Add `ForumPasswordGate` + `ensureForumAccess` helper in `packages/testpress/lib/widgets/forum_password_gate.dart`, wire `DashboardDrawer` Forum tap, and wrap `/home/discussions/forum` routes in `packages/testpress/lib/navigation/routes/home_routes.dart`.

## 4. Tests & Verification

- [x] 4.1 Add unit/widget tests for `AppConfig`, `AuthApiService.verifyPassword` / `StepUpAuthNotifier`, `VerifyPasswordDialog`, and `ForumPasswordGate` / `DashboardDrawer` integration.
- [x] 4.2 Run `dart format`, `flutter analyze`, and relevant `flutter test` suites across `packages/core` and `packages/testpress` (plus Django tests in `testpress_python` if available).
