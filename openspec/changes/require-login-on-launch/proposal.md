## Why

Currently `goRouterProvider` unconditionally sets `initialLocation` to `/home` and `AuthRoutes.isGuestBrowsablePath` allows unauthenticated users onto `/home`, `/home/posts`, `/store`, and `/info` for all Cortex builds. On login-gated institutes such as Brilliant Pala elearn (`https://elearn.brilliantpala.org`), launching the app for the first time shows `/home` with banner ads and posts before the student logs in instead of displaying `/login` immediately.

## What Changes

- Add generic compile-time configuration `ALLOW_GUEST_BROWSING` (`defaultValue: true`) and `AppConfig.allowGuestBrowsing` / `@visibleForTesting allowGuestBrowsingOverride` in `packages/core/lib/data/config/app_config.dart`.
- Set `"ALLOW_GUEST_BROWSING": false` in `config/elearn_brilliantpala.json`.
- Update `goRouterProvider` (`packages/testpress/lib/navigation/app_router.dart`) to use `'/login'` as `initialLocation` when both `cachedAuthFlagProvider` and `AppConfig.allowGuestBrowsing` are `false`, while preserving `'/home'` when guest browsing is enabled or the user is cached as logged in.
- Update `AuthRoutes.isGuestBrowsablePath` and `AuthRoutes.redirect` (`packages/testpress/lib/navigation/routes/auth_routes.dart`) so when `AppConfig.allowGuestBrowsing` is `false`, guest routes are disabled and unauthenticated navigation to `/` or `/home` redirects to `/login` (with protected/deep-link paths preserving `?redirect=`), without triggering dashboard banners or posts before login.
- Add unit and widget tests in `packages/core` and `packages/testpress` covering `AppConfig.allowGuestBrowsing` and both `allowGuestBrowsing == true` and `allowGuestBrowsing == false` cold-launch and route-redirect flows.

## Capabilities

### Modified Capabilities
- `guest-browsing`: Gate initial launch onto `/home` and guest-browsable route access behind `AppConfig.allowGuestBrowsing` so builds with `ALLOW_GUEST_BROWSING=false` open directly on `/login` and require authentication before viewing `/home` banner ads or posts.

## Impact

- `packages/core/lib/data/config/app_config.dart`, `packages/core/test/data/config/app_config_login_bg_test.dart` (or dedicated guest-browsing config test)
- `config/elearn_brilliantpala.json`
- `packages/testpress/lib/navigation/app_router.dart`
- `packages/testpress/lib/navigation/routes/auth_routes.dart`
- `packages/testpress/test/navigation/app_router_test.dart`
- `packages/testpress/test/navigation/auth_routes_test.dart`
