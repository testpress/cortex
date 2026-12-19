## Why

After guest browsing made `/home`, `/home/posts`, `/store`, `/store/product/:slug`, and `/info` unauthenticated-accessible (`AuthRoutes.isGuestBrowsablePath`), logging out while on `/home` (for example from the Home Drawer on Brilliant Pala Elearn where the Profile tab is disabled) leaves the student on `/home` instead of redirecting to `/login`. Even on protected routes like `/profile`, `router.refresh()` redirects to `/login?redirect=%2Fprofile` rather than a clean `/login`.

## What Changes

- Update `goRouterProvider`'s `bootstrapProvider` listener in `packages/testpress/lib/navigation/app_router.dart` so transitioning to `BootstrapState.unauthenticated` after an authenticated session or explicit logout (`previous == BootstrapState.authenticated || ref.read(isLoggingOutProvider)`) navigates directly to `/login` via `router.go('/login')`.
- Preserve cold-launch guest browsing (`loading` -> `unauthenticated` still refreshes normally and keeps guests on `/home`).
- Add regression tests in `packages/testpress/test/navigation/app_router_test.dart` covering post-logout redirection to `/login` from `/home` while preserving cold-launch guest mode on `/home`.

## Capabilities

### Modified Capabilities
- `logout-ui-design`: Update post-logout navigation requirement so confirmed logout redirects to `/login` instead of `/home`.

## Impact

- `packages/testpress/lib/navigation/app_router.dart`: Update `bootstrapProvider` listener in `goRouterProvider`.
- `packages/testpress/test/navigation/app_router_test.dart`: Add unit/widget tests for post-logout `/login` navigation.
