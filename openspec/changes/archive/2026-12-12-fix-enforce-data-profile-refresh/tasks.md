## 1. Profile Refresh on Form Completion

- [x] 1.1 Update `_handleFormCompleted()` in `packages/profile/lib/screens/enforce_student_data_screen.dart` to await `ref.read(userRepositoryProvider.future)` and `userRepo.refreshProfile()` inside a `try/catch` block after `checkStudentDataCollected(throwOnParallelLogin: true)` returns `true` and before resetting `enforceStudentDataRequiredProvider` / navigating to `/home`
- [x] 1.2 In the `catch (e, stack)` block, report the error via `ref.read(sentryServiceProvider).captureException(e, stackTrace: stack)` without blocking completion or navigation

## 2. Tests and Verification

- [x] 2.1 Update `packages/profile/test/screens/enforce_student_data_screen_test.dart` to verify `refreshProfile()` is called after `checkStudentDataCollected()` returns `true` and before `onCompleted` / navigation to `/home`
- [x] 2.2 Add a test in `packages/profile/test/screens/enforce_student_data_screen_test.dart` verifying that when `refreshProfile()` throws, the exception is reported to Sentry and completion/navigation still proceeds
- [x] 2.3 Run `flutter test packages/profile/test/screens/enforce_student_data_screen_test.dart` and verify all tests pass

## 3. Parallel Login Recovery Profile Refresh

- [x] 3.1 Update `Auth.logoutOtherDevices()` in `packages/core/lib/data/auth/auth_provider.dart` to await `userRepo.refreshProfile()` inside a `try/catch` after `_repository.verifyLogin()` succeeds and before clearing `parallelLoginRequiredProvider` / setting `state = const AsyncData(true)`
- [x] 3.2 Add unit tests in `packages/core/test/data/auth/auth_provider_test.dart` verifying `refreshProfile()` is called during `logoutOtherDevices()` and that errors are reported to Sentry without blocking recovery
- [x] 3.3 Run `flutter test packages/core/test/data/auth/auth_provider_test.dart` and verify all tests pass

## 4. WebView Session Cleanup on Logout

- [x] 4.1 Add a core `WebViewSessionService` that clears persisted `WebViewCookieManager` cookies and exposes it through a provider.
- [x] 4.2 Update `Auth._runCleanup()` to clear the WebView session before logout completes; report cleanup failures to Sentry without preventing the native-data purge or backend logout.
- [x] 4.3 Add unit tests showing the WebView session is cleared before unauthenticated state is emitted and that a session-cleanup failure does not block logout.
- [x] 4.4 Run the focused core auth-provider tests and any new WebView-session service tests.
