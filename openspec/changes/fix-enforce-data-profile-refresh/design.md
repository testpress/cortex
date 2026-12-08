## Context

`userProvider` is a reactive stream backed by the local Drift `usersTable`. The Dashboard greeting, Dashboard header, and Profile screen all watch `userProvider` to display the current user's name and metadata.

Because the Enforce Student Data form runs inside an embedded WebView, submitting it updates the profile on the backend without updating `usersTable` on the device. Additionally, if a user has an active parallel-login restriction while completing the form, they are routed to Login Activity before reaching Home, and `logoutOtherDevices()` previously re-verified the session without persisting the refreshed profile. Finally, `WebViewCookieManager` persists cookies across widget lifecycles independently of the native auth token and Drift database, so manual logout must explicitly clear WebView cookies.

## Goals / Non-Goals

**Goals:**
- Ensure `usersTable` is updated before Home renders after Enforce Student Data completion and after parallel-login recovery.
- Ensure manual logout clears persisted WebView cookies before transitioning to the unauthenticated state.
- Keep all profile-refresh and cookie-cleanup steps non-blocking on transient errors, with Sentry reporting.

**Non-Goals:**
- Modifying backend `/api/v2.5/me/` or `/settings/force/mobile/` behavior.
- Changing `userProvider` or `UserRepository.refreshProfile()` internals.

## Decisions

1. **Await `UserRepository.refreshProfile()` before navigating to Home**
   - *Decision:* Inside `EnforceStudentDataScreen._handleFormCompleted()`, await `userRepo.refreshProfile()` after `checkStudentDataCollected(throwOnParallelLogin: true)` returns `true` and before clearing `enforceStudentDataRequiredProvider` and navigating.
   - *Rationale:* Updating `usersTable` before navigation prevents a visible flash of stale user details on the Dashboard.
   - *Alternative considered:* Triggering an unawaited refresh or refreshing on Dashboard mount. Rejected because it causes stale UI flashes and couples the Dashboard to onboarding state.

2. **Refresh profile in `Auth.logoutOtherDevices()` after `verifyLogin()`**
   - *Decision:* After `verifyLogin()` confirms the parallel-login restriction is cleared, await `userRepo.refreshProfile()` before clearing `parallelLoginRequiredProvider` and setting `state = const AsyncData(true)`.
   - *Rationale:* Covers users who complete Enforce Student Data while restricted by a parallel login and then recover via Login Activity straight to Home.

3. **Clear WebView cookies during `Auth._runCleanup()`**
   - *Decision:* Introduce `WebViewSessionService` wrapping `WebViewCookieManager().clearCookies()` and invoke it at the start of `_runCleanup()`.
   - *Rationale:* Ensures WebView portal sessions are cleared alongside native tokens and local database state before a new user logs in.
   - *Alternative considered:* Clearing cookies only when opening `EnforceStudentDataScreen`. Rejected because clearing on logout protects all WebView-backed screens consistently.

4. **Non-blocking `try/catch` with Sentry reporting**
   - *Decision:* Wrap profile refreshes and WebView cookie cleanup in `try/catch` blocks that report failures to `sentryServiceProvider.captureException(...)` and allow the flow to proceed.
   - *Rationale:* Transient network or platform-channel failures should not trap users on onboarding, recovery, or logout screens.

## Risks / Trade-offs

- **[Extra network round-trip before Home]** → Awaiting `/api/v2.5/me/` adds one lightweight request before leaving Enforce Student Data or Login Activity, which is acceptable to avoid stale UI on Home.
- **[Transient refresh failure]** → If `/api/v2.5/me/` fails during onboarding or recovery, the error is logged to Sentry and Home opens with cached data until the next profile refresh.
