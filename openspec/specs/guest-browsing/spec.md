# guest-browsing Specification

## Purpose
TBD - created by archiving change guest-browsing-mode. Update Purpose after archive.
## Requirements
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

### Requirement: SessionExpiredDialog is suppressed for unauthenticated requests
The network and auth layer SHALL NOT trigger `SessionExpiredDialog` ("Session Ended") when a `401` response occurs without an active user session/token.

#### Scenario: Unauthenticated 401 response
- **WHEN** an unauthenticated user triggers a request that returns `401`
- **THEN** `sessionExpiredMessageProvider` remains `null` and `SessionExpiredDialog` is not shown

#### Scenario: Authenticated token expiry
- **WHEN** an authenticated user's session expires and token refresh fails on a `401`
- **THEN** `SessionExpiredDialog` is shown as before

### Requirement: Protected tabs and purchase actions redirect guests to login
The app SHALL redirect unauthenticated users to `/login?redirect=<encoded_route>` when accessing protected tabs (`Study`, `Exams`, `AI`, `Profile`) or initiating a purchase (**Buy Now**), and return them to that route after signing in.

#### Scenario: Guest taps Buy Now on ProductDetailScreen
- **WHEN** an unauthenticated user taps **Buy Now** on `/store/product/<slug>`
- **THEN** the app navigates to `/login?redirect=%2Fstore%2Fproduct%2F<slug>` without calling order creation APIs

#### Scenario: Guest taps a protected tab
- **WHEN** an unauthenticated user taps `Study`, `Exams`, `AI`, or `Profile`
- **THEN** the app redirects to `/login?redirect=<tab_path>` without firing authenticated API calls

