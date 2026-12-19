## Context

`goRouterProvider` listens to `bootstrapProvider` and calls `router.refresh()`. Previously, `/home` required authentication, so flipping `bootstrapProvider` to `BootstrapState.unauthenticated` during `Auth.logout()` caused `AuthRoutes.redirect` to send the user to `/login`. Since guest browsing (`AuthRoutes.isGuestBrowsablePath`) permits unauthenticated access to `/home`, `/home/posts`, `/store`, `/store/product/:slug`, and `/info`, `router.refresh()` returns `null` when logging out from `/home`, leaving the user on `/home`.

Reading `isLoggingOutProvider` inside the `bootstrapProvider` listener would introduce an ordering coupling with `Auth.logout()` (`packages/core/lib/data/auth/auth_provider.dart`), because `isLoggingOutProvider` is meant for HTTP 401 suppression and is reset to `false` in `finally` right after `state = const AsyncData(false)`. In addition, session expiry from non-`authenticated` signed-in states (such as `enforceStudentData` or `parallelLoginRequired`) transitions to `unauthenticated` without `isLoggingOutProvider`.

## Goals / Non-Goals

**Goals:**
- Redirect any ended signed-in session (`authenticated`, `enforceStudentData`, or `parallelLoginRequired` -> `unauthenticated`) to `/login` via `router.go('/login')`, with zero dependence on `isLoggingOutProvider` timing.
- Handle explicit logout confirmation from `LogoutConfirmationSheet` even if `bootstrapProvider` was still `loading` when confirmed.
- Keep non-signed-in bootstrap transitions (`loading` -> `unauthenticated`, `error` -> `unauthenticated` on cold launch or initial boot recovery) falling through to `router.refresh()` so guest browsing on `/home`, `/store`, and `/info` remains intact.

**Non-Goals:**
- Disabling guest browsing for cold launch (`openspec/specs/guest-browsing/spec.md` remains intact).
- Modifying auth cleanup logic in `packages/core`.

## Decisions

1. **Detect signed-in session end in `goRouterProvider`'s `bootstrapProvider` listener:**
   - Every `BootstrapState` reachable only when `authState.valueOrNull == true` (`BootstrapState.authenticated`, `BootstrapState.enforceStudentData`, and `BootstrapState.parallelLoginRequired`) is treated as a signed-in state.
   - When `next == BootstrapState.unauthenticated` and `previous` is one of those signed-in states, call `router.go('/login')` instead of `router.refresh()`.
   - Because this checks `previous` directly rather than `isLoggingOutProvider`, both manual logout and session expiry from `authenticated`, `enforceStudentData`, or `parallelLoginRequired` redirect cleanly to `/login` with no race condition.
   - Non-signed-in transitions (`BootstrapState.loading` or `BootstrapState.error` -> `BootstrapState.unauthenticated` without explicit logout confirmation) intentionally fall through to `router.refresh()`, preserving guest browsing on guest-browsable screens (`/home`, `/store`, `/info`) during cold launch or boot retry.

2. **Explicit `LogoutConfirmationSheet.onConfirm` guard:**
   - Capture `final router = GoRouter.of(context);` before `await ref.read(authProvider.notifier).logout();`.
   - After `logout()` resolves, close the sheet if `context.mounted`, then outside the `context.mounted` guard check `if (router.routeInformationProvider.value.uri.toString() != '/login') { router.go('/login'); }`.
   - Capturing `router` up front guarantees `/login` navigation (without stale `?redirect=` params) even if the shell is torn down while `logout()` is awaiting, covering manual logout confirmation while `bootstrapProvider` is still `BootstrapState.loading`.
