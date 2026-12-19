## 1. Navigation Fix

- [x] 1.1 Update `goRouterProvider` in `packages/testpress/lib/navigation/app_router.dart` so transitioning to `BootstrapState.unauthenticated` from `BootstrapState.authenticated` or during an active logout (`isLoggingOutProvider`) navigates to `/login` via `router.go('/login')`.

## 2. Tests & Verification

- [x] 2.1 Add regression tests in `packages/testpress/test/navigation/app_router_test.dart` verifying:
  - Authenticated user on `/home` logging out redirects to `/login`.
  - Unauthenticated cold launch (`loading` -> `unauthenticated`) remains on `/home`.
- [x] 2.2 Run `dart format`, `flutter analyze`, and inspect `git diff` (do NOT run `flutter test`, per session constraint).
