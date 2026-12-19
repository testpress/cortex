## Context

`goRouterProvider` listens to `bootstrapProvider` and calls `router.refresh()`. Previously, `/home` required authentication, so flipping `bootstrapProvider` to `BootstrapState.unauthenticated` during `Auth.logout()` caused `AuthRoutes.redirect` to send the user to `/login`. Since guest browsing (`AuthRoutes.isGuestBrowsablePath`) permits unauthenticated access to `/home`, `/home/posts`, `/store`, `/store/product/:slug`, and `/info`, `router.refresh()` returns `null` when logging out from `/home`, leaving the user on `/home`.

## Goals / Non-Goals

**Goals:**
- Redirect authenticated users (or explicit logout flows) to `/login` immediately when `bootstrapProvider` transitions to `BootstrapState.unauthenticated`.
- Handle all logout paths uniformly: `LogoutConfirmationSheet` (from Drawer on `/home` or from Profile), `SessionExpiredDialog` ("Login Again"), and `EnforceStudentDataScreen` logout.
- Keep cold-start guest browsing unchanged (`loading` -> `unauthenticated` continues to allow `/home`).

**Non-Goals:**
- Disabling guest browsing for cold launch (`openspec/specs/guest-browsing/spec.md` remains intact).
- Modifying auth cleanup logic in `packages/core`.

## Decisions

1. **Detect logout transitions in `goRouterProvider`'s `bootstrapProvider` listener:**
   - When `next == BootstrapState.unauthenticated` and either `previous == BootstrapState.authenticated` or `ref.read(isLoggingOutProvider)` is `true`, call `router.go('/login')` instead of `router.refresh()`.
   - Calling `router.go('/login')` clears any in-app navigation stack and avoids carrying a stale `?redirect=...` query parameter from whichever screen triggered logout.
   - Checking `isLoggingOutProvider` ensures explicit `Auth.logout()` calls (including from `EnforceStudentDataScreen` or while `bootstrapProvider` was `loading` with `cachedAuthFlagProvider == true`) also navigate cleanly to `/login`, while cold-start `loading -> unauthenticated` (`isLoggingOutProvider == false`) still calls `router.refresh()` and preserves guest browsing on `/home`.
