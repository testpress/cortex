## Context

`AuthRoutes.redirect` currently redirects all unauthenticated users to `/onboarding` / `/login`, and `AuthInterceptor` triggers `SessionExpiredDialog` on any unauthenticated `401` response. Meanwhile, `PaidActiveHomeScreen` renders `banner_ads`, `popular_products`, and `recently_added_products` from `/api/v3/dashboard/`, and `StorePage` / `ProductDetailScreen` render `/api/v3/products/` and `/api/v3/products/<slug>/`.

## Goals / Non-Goals

**Goals:**
- Allow unauthenticated users to land on `/home` and browse `/home`, `/store`, `/store/product/:slug`, and `/info`.
- Prevent `SessionExpiredDialog` ("Session Ended") from appearing when the user has no auth token (guest mode).
- Redirect guests to `/login?redirect=...` when they tap auth-required tabs (`Study`, `Exams`, `AI`, `Profile`) or actions (**Buy Now**, **Bookmarks**, **Downloads**), returning them to the target route after login.
- Skip user-only background fetches (e.g., `/api/v2.5/me/`, user live classes) when unauthenticated.

**Non-Goals:**
- Changing backend endpoints (backend will separately allow unauthenticated `GET` on `/api/v3/dashboard/`, `/api/v3/products/`, `/api/v3/products/<slug>/`, `/api/v2.5/products/categories/`, and `/api/v3/products/<slug>/installment-plans/`).
- Allowing unauthenticated users to enroll, purchase, or take exams/lessons.

## Decisions

1. **Guest-browsable route allowlist in `AuthRoutes.redirect`:**
   - Permit `/home`, `/store`, `/store/product/:slug`, and `/info` when `bootstrapState == BootstrapState.unauthenticated`.
   - Protected routes (`/study`, `/exams`, `/ai`, `/profile`, `/bookmarks`, `/downloads`, `/my-report`, etc.) continue redirecting to `/login?redirect=<encoded_target>`.
   - Cold-start `/onboarding` is intentionally skipped in guest mode so unauthenticated users launch directly into `/home` (re-introducing first-run onboarding is deferred to a separate change if needed).
2. **Suppress `SessionExpiredDialog` when unauthenticated (`AuthInterceptor` / `auth_provider.dart`):**
   - Only emit `sessionExpiredMessageProvider` when a user session/token actually existed (so a `401` for a guest never shows "Session Ended").
3. **Auth gate on **Buy Now** & protected tabs:**
   - `ProductDetailScreen` checks auth state before creating an order; if unauthenticated, navigates to `/login?redirect=/store/product/<slug>`.
   - Protected tabs (`Study`, `Exams`, `AI`, `Profile`) either redirect to `/login?redirect=<tab>` on tap or show a Sign In prompt without firing `401` API calls.

## Risks / Trade-offs

- **Backend `401` before backend rollout** → Until the backend opens `GET /api/v3/dashboard/` and `/api/v3/products/`, `PaidActiveHomeScreen` and `StorePage` must handle `401` gracefully without triggering `SessionExpiredDialog` or crashing, and can be verified locally with `MockDataSource`.
- **Stale guest cache after login** → On login, `dashboardBootstrapProvider` and store providers refresh so enrolled/purchased state updates immediately.
