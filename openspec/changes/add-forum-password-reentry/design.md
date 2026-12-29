## Context

In `testpress_python`, web Step-Up Authentication (`PR #10543`) verifies a student's password via `POST /step-up-auth/authenticate`, using `django.contrib.auth.authenticate(username=request.user.username, password=password)`, a `5/min` rate limit (`429` with `retry_after_seconds: 60`), and a `120`-second (2-minute) validity window.

Web `/step-up-auth/authenticate` is a Django `View` relying on browser session cookies and `CsrfViewMiddleware`, while Cortex authenticates with `Authorization: JWT <token>`. Using `/api/v2.5/auth-token/` is also unsuitable because `ObtainJSONWebToken` creates a new JWT session and can invalidate existing sessions or trigger parallel-login restrictions.

Unlike the web portal (which prompts on creating a post or posting a comment), the Cortex requirement prompts **before accessing the Discussion Forum**.

## Goals / Non-Goals

**Goals:**
- Gate access to `/home/discussions/forum` (including drawer navigation, bookmarks, and deep links to sub-routes) behind password re-entry when `AppConfig.requireForumPasswordReentry` is `true`.
- Keep all other institutes unaffected by defaulting `REQUIRE_FORUM_PASSWORD_REENTRY` to `false` and enabling it only in `config/elearn_brilliantpala.json`.
- Mirror the reference 2-minute (`120`s) verification window, `Incorrect password` feedback, `429` cooldown timer, cancel handling, and logout reset.
- Keep the code modular, flat, and easy to follow across `core` and `testpress`.

**Non-Goals:**
- Prompting on Doubts (`/home/discussions/doubts`) or reading non-forum screens.
- Adding web-cookie/CSRF support to Cortex HTTP clients.

## Decisions

1. **JWT Verify-Password Endpoint (`POST /api/v3/auth/verify-password/`):**
   - Companion DRF `APIView` in `testpress_python` (`apps/api/v3/auth/views.py`) protected by `IsAuthenticated` and the same `5/min` rate limit (`step_up_authenticate_cache_key`) as web `StepUpAuthenticateView`.
   - Validates `password` with `authenticate(request, username=request.user.username, password=password)` without issuing tokens or touching `Visitor` sessions.
   - Returns `200 {"status": "ok", "window_seconds": 120}`, `400 password_required`, `403 invalid_password`, or `429 retry_after_seconds`.

2. **In-Memory Step-Up Verification State (`stepUpAuthProvider`):**
   - `@Riverpod(keepAlive: true)` `StepUpAuth` notifier holding `DateTime?` (`verifiedUntil`) in memory (with `stepUpAuthClockProvider` for deterministic unit tests).
   - `verifyPassword(password)` caches `now().add(window)`; `isVerified` returns `true` while `now().isBefore(verifiedUntil)`.
   - Checked at route entry / `build`, with `ForumPasswordGate` latching access once granted for that route instance (and clearing that latch only if `stepUpAuthProvider` is reset to `null`), marking `_dismissed = true` on cancel so a leaving route never re-prompts on rebuild, and resetting `_promptScheduled` in a `try/finally` so an already-opened forum screen stays readable after the 2-minute window expires and a reset never leaves the user stuck on a spinner.
   - `reset()` clears `verifiedUntil` inside `Auth._runCleanup()` on logout so switching accounts or logging back in always re-prompts.

3. **Prompt Before Navigation + Route Gate (`ensureForumAccess` & `ForumPasswordGate`):**
   - `DashboardDrawer` calls `ensureForumAccess(context, ref)` before `context.go('/home/discussions/forum')` so cancelling keeps the user cleanly on their current screen.
   - `home_routes.dart` wraps `ForumPostsListScreen`, `ForumPostCreateScreen`, and `ForumPostDetailScreen` in `ForumPasswordGate`, ensuring direct deep links or bookmark opens also block forum UI and API fetches until verified.
   - `VerifyPasswordDialog` uses neutral core primitives (`showGeneralDialog`, `AppSemantics.routeName`, `AppText`, `AppTextField`, `AppButton` with ≥48×48dp targets) matching the reference layout (`design.colors.card` dialog with header divider and `design.colors.surface` footer strip, `Verify it's really you`, plain obscured input without an eye icon, `design.colors.primary` focus border and Confirm button, borderless `Cancel`, and `401`/`403` invalid-password error mapping).
