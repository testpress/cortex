## 1. Configuration & Client Flag

- [x] 1.1 Add `ALLOW_GUEST_BROWSING` (`defaultValue: true`), `allowGuestBrowsingOverride`, and `allowGuestBrowsing` getter to `AppConfig` in `packages/core/lib/data/config/app_config.dart`.
- [x] 1.2 Set `"ALLOW_GUEST_BROWSING": false` in `config/elearn_brilliantpala.json`.

## 2. Router & Auth Redirect Gating

- [x] 2.1 Update `goRouterProvider` `initialLocation` in `packages/testpress/lib/navigation/app_router.dart` to start on `'/login'` when `cachedAuthFlagProvider` is `false` and `AppConfig.allowGuestBrowsing` is `false`.
- [x] 2.2 Update `AuthRoutes.isGuestBrowsablePath` and `AuthRoutes.redirect` in `packages/testpress/lib/navigation/routes/auth_routes.dart` so disabling `AppConfig.allowGuestBrowsing` blocks guest browsing and redirects unauthenticated `/home` traffic cleanly to `'/login'`.

## 3. Verification

- [x] 3.1 Add unit tests for `AppConfig.allowGuestBrowsing` in `packages/core/test/data/config/` and router/redirect tests for `allowGuestBrowsing == false` in `packages/testpress/test/navigation/app_router_test.dart` and `packages/testpress/test/navigation/auth_routes_test.dart`.
- [x] 3.2 Run `dart format`, `flutter analyze`, and `flutter test` across `packages/core` and `packages/testpress`, and verify cold launch on tablet with `elearn.brilliantpala.org`.
