## MODIFIED Requirements

### Requirement: Unauthenticated users can browse public Home and Store routes
When `AppConfig.allowGuestBrowsing` is `true` (the default), the router SHALL launch unauthenticated users on `/home` and allow unauthenticated access to `/home`, `/home/posts`, `/home/posts/:slug`, `/store`, `/store/product/:slug`, and `/info` without redirecting to `/onboarding` or `/login`. When `AppConfig.allowGuestBrowsing` is `false`, `goRouterProvider` SHALL start unauthenticated users on `/login`, `AuthRoutes.isGuestBrowsablePath` SHALL return `false` for all routes, and unauthenticated navigation to `/` or `/home` SHALL redirect to `/login` so `/home` banner ads and posts are not loaded or displayed prior to authentication.

#### Scenario: Cold launch while unauthenticated with guest browsing enabled
- **WHEN** `AppConfig.allowGuestBrowsing` is `true` and the app launches with no stored auth token (`cachedAuthFlagProvider` is `false`)
- **THEN** the user lands on `/home` instead of `/onboarding` or `/login`

#### Scenario: Cold launch while unauthenticated with guest browsing disabled
- **WHEN** `AppConfig.allowGuestBrowsing` is `false` and the app launches with no stored auth token (`cachedAuthFlagProvider` is `false`)
- **THEN** `goRouterProvider` opens directly on `/login` and unauthenticated requests to `/home`, `/home/posts`, `/store`, or `/info` redirect to `/login` (with sub-routes other than `/home` preserving `?redirect=`) without displaying Home banner ads or posts

#### Scenario: Navigating to Store or Product Detail while unauthenticated with guest browsing enabled
- **WHEN** `AppConfig.allowGuestBrowsing` is `true` and an unauthenticated user opens `/store` or `/store/product/:slug`
- **THEN** the route renders `StorePage` or `ProductDetailScreen` without redirecting to `/login`
