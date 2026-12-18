## Why

Currently, unauthenticated users are immediately redirected to `/onboarding` / `/login` and cannot preview the Home dashboard, promotional banners, or Store courses/products before signing in. Allowing guest browsing lets prospective students explore available courses first and only authenticate when accessing enrolled content or purchasing.

## What Changes

- Allow unauthenticated users to access guest-browsable routes (`/home`, `/store`, `/store/product/:slug`, `/info`) via `AuthRoutes.redirect` instead of forcing `/login` on launch.
- Suppress `SessionExpiredDialog` (`401` session-expired prompt) when there is no active auth token (guest mode).
- Skip user-scoped API calls (e.g., `/api/v2.5/me/`, live classes, leaderboard/announcements if auth-gated) when unauthenticated, and handle guest state in `PaidActiveHomeScreen` / `GreetingSectionWidget`.
- Gate protected tabs (`Study`, `Exams`, `AI`, `Profile`) and auth-required actions (**Buy Now** on `ProductDetailScreen`, bookmarks, downloads) to redirect to `/login?redirect=...` (or show a Sign In prompt).

## Capabilities

### New Capabilities
- `guest-browsing`: Unauthenticated browsing of Home dashboard, Store catalog, and Product Detail pages with login redirection on protected tabs/actions and suppression of `SessionExpiredDialog` for guests.

### Modified Capabilities

## Impact

- `packages/core`: `AuthInterceptor` / `auth_provider.dart` (`SessionExpiredDialog` guard when unauthenticated), `AppConfig` optional guest-mode flag if needed.
- `packages/courses`: `ProductDetailScreen` (**Buy Now** auth gate redirecting to `/login?redirect=...`), `StorePage` / `dashboard_providers.dart` guest-safe behavior.
- `packages/testpress`: `AuthRoutes.redirect` (`auth_routes.dart`), `app_router.dart`, `PaidActiveHomeScreen` / `GreetingSectionWidget`, protected tab gating (`Study`, `Exams`, `AI`, `Profile`).
- Backend dependency: Requires unauthenticated `GET` support on `/api/v3/dashboard/`, `/api/v3/products/`, `/api/v3/products/<slug>/`, `/api/v2.5/products/categories/`, and `/api/v3/products/<slug>/installment-plans/` for live data (testable locally with `MockDataSource` in the meantime).
