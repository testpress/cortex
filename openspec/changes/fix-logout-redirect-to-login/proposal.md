## Why

After guest browsing made `/home`, `/home/posts`, `/store`, `/store/product/:slug`, and `/info` unauthenticated-accessible (`AuthRoutes.isGuestBrowsablePath`), logging out while on `/home` (for example from the Home Drawer on Brilliant Pala Elearn where the Profile tab is disabled) leaves the student on `/home` instead of redirecting to `/login`. Even on protected routes like `/profile`, `router.refresh()` redirects to `/login?redirect=%2Fprofile` rather than a clean `/login`.

## What Changes

- Update `goRouterProvider`'s `bootstrapProvider` listener in `packages/testpress/lib/navigation/app_router.dart` so transitioning from any signed-in `BootstrapState` (`authenticated`, `enforceStudentData`, or `parallelLoginRequired`) to `BootstrapState.unauthenticated` navigates directly to `/login` via `router.go('/login')`, without depending on `isLoggingOutProvider`.
- Ensure `LogoutConfirmationSheet.onConfirm` in `_AppShellBuilder` also navigates to `/login` if the current route is not already `/login` after logout completes (covering explicit logout while `bootstrapProvider` is still `loading`).
- Preserve cold-launch guest browsing (`loading` or `error` -> `unauthenticated` still refreshes normally and keeps guests on `/home`).
- Add regression tests in `packages/testpress/test/navigation/app_router_test.dart` covering transitions from `authenticated`, `enforceStudentData`, and `parallelLoginRequired` to `unauthenticated`, explicit logout confirmation during `loading`, and cold-launch guest retention on `/home`.

## Capabilities

### Modified Capabilities
- `logout-ui-design`: Update post-logout navigation requirement so confirmed logout redirects to `/login` instead of `/home`.

## Impact

- `packages/testpress/lib/navigation/app_router.dart`: Update `bootstrapProvider` listener in `goRouterProvider` and `LogoutConfirmationSheet.onConfirm` fallback.
- `packages/testpress/test/navigation/app_router_test.dart`: Add widget tests for post-logout `/login` navigation.
