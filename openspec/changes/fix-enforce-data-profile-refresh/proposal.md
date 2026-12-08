## Why

When a user completes the Enforce Student Data WebView form, the backend updates their profile, but the app's local user cache is not refreshed before navigating to Home, leaving the Dashboard and Profile screens with stale user details. The same stale state occurs when a user is routed through parallel-login recovery after submitting the form, and persisted WebView cookies across manual logouts can also carry a previous user's portal session into subsequent WebView flows.

## What Changes

- Refresh the cached user profile from the backend when `EnforceStudentDataScreen` verifies that student data collection is complete, before navigating to Home.
- Refresh the cached user profile during `Auth.logoutOtherDevices()` after session re-verification succeeds, before clearing the parallel-login restriction and entering the authenticated state.
- Clear persisted WebView cookies via a core `WebViewSessionService` during `Auth` logout cleanup so a subsequent user starts with a clean WebView session.
- Treat profile refresh and WebView cookie cleanup failures as non-blocking (reported to Sentry) so users are not trapped in onboarding or logout flows.

## Capabilities

### New Capabilities
- `enforce-student-data-profile-refresh`: Keeps the local user profile cache and WebView session state synchronized across Enforce Student Data completion, parallel-login recovery, and manual logout.

### Modified Capabilities
<!-- None -->

## Impact

- `packages/profile/lib/screens/enforce_student_data_screen.dart` — refresh user profile on completion before routing.
- `packages/core/lib/data/auth/auth_provider.dart` — refresh user profile in `logoutOtherDevices()` and clear WebView cookies in `_runCleanup()`.
- `packages/core/lib/data/services/webview_session_service.dart` & `packages/core/lib/data/data.dart` — introduce and export `WebViewSessionService`.
- `packages/profile/test/screens/enforce_student_data_screen_test.dart` & `packages/core/test/data/auth/auth_provider_test.dart` — unit and widget tests for all three flows.
