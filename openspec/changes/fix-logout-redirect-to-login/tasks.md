## 1. Navigation Fix

- [x] 1.1 Update `goRouterProvider` in `packages/testpress/lib/navigation/app_router.dart` so transitioning to `BootstrapState.unauthenticated` from any signed-in state (`authenticated`, `enforceStudentData`, `parallelLoginRequired`) navigates to `/login` via `router.go('/login')` without relying on `isLoggingOutProvider`.
- [x] 1.2 Capture `router` before awaiting `logout()` in `LogoutConfirmationSheet.onConfirm` (`_AppShellBuilder`) and navigate to `/login` when `uri.toString() != '/login'` even if the shell has unmounted.

## 2. Tests & Verification

- [x] 2.1 Update regression tests in `packages/testpress/test/navigation/app_router_test.dart` verifying:
  - `authenticated` -> `unauthenticated` from `/home` and `/profile` redirects cleanly to `/login`.
  - `enforceStudentData` -> `unauthenticated` and `parallelLoginRequired` -> `unauthenticated` redirect to `/login` without requiring `isLoggingOutProvider`.
  - Confirming `LogoutConfirmationSheet` during `BootstrapState.loading` redirects to `/login`, including when the shell tears down before `logout()` resolves.
  - Cold launch (`loading` -> `unauthenticated` without logout) remains on `/home`.
- [x] 2.2 Run `dart format`, `flutter analyze`, and inspect `git diff` (do NOT run `flutter test`, per session constraint).
