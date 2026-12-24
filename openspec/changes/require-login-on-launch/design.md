## Context

On cold start (`main()` -> `CortexAppRoot` -> `goRouterProvider`), `cachedAuthFlagProvider` synchronously provides whether an auth token exists, whereas `instituteSettingsProvider` loads asynchronously from the backend. Using `const initialLocation = '/home'` previously mounted `PaidActiveHomeScreen` on frame 1 even before settings arrived, firing dashboard fetches and rendering banner ads and posts to unauthenticated users.

## Goals / Non-Goals

**Goals:**
- Display `/login` immediately on frame 1 for unauthenticated users when a client configures `ALLOW_GUEST_BROWSING=false` (starting with `config/elearn_brilliantpala.json`).
- Prevent `/home` (and its banner ads/posts), `/home/posts`, `/store`, and `/info` from loading or displaying before login when `AppConfig.allowGuestBrowsing` is `false`.
- Preserve existing `guest-browsing` behavior untouched (`defaultValue: true`) for all other clients.

**Non-Goals:**
- Hardcoding client URLs/domains in router logic (keeps routing generic via `AppConfig.allowGuestBrowsing`).
- Changing post-login or post-logout redirects.

## Decisions

1. **Generic compile-time `AppConfig.allowGuestBrowsing` flag (`ALLOW_GUEST_BROWSING`, default `true`):**
   - Matches existing client configuration patterns (`ENABLE_AI_DOUBT`, `HIDE_LOGIN_BRANDING_ON_BACKGROUND`) in `packages/core/lib/data/config/app_config.dart` and `config/elearn_brilliantpala.json`.
   - Synchronous compile-time availability ensures `goRouterProvider.initialLocation` selects `'/login'` on frame 1 before `PaidActiveHomeScreen` or dashboard providers mount.
   - Exposes `@visibleForTesting static bool? allowGuestBrowsingOverride;` for clean test isolation.
2. **Router and redirect alignment (`app_router.dart` & `auth_routes.dart`):**
   - `initialLocation = (isLoggedIn || AppConfig.allowGuestBrowsing) ? '/home' : '/login';`
   - `AuthRoutes.isGuestBrowsablePath(path)` returns `false` when `!AppConfig.allowGuestBrowsing`.
   - Unauthenticated `AuthRoutes.redirect` for `/home` (when `!AppConfig.allowGuestBrowsing`, both in `loading` when `!cachedIsLoggedIn` and in `unauthenticated`) redirects cleanly to `'/login'` (instead of `'/login?redirect=%2Fhome'`, since `/home` is already the default post-login target), while deep links such as `/study` or `/home/posts/:slug` preserve `?redirect=...`.

## Risks / Trade-offs

- **Builds omitting `--config=config/elearn_brilliantpala.json`:** Because `ALLOW_GUEST_BROWSING` defaults to `true`, Brilliant Pala builds must pass `--config=config/elearn_brilliantpala.json` (already required for login backgrounds, `SHOW_PROFILE_TAB`, and `ENABLE_AI_DOUBT`).
