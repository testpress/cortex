## 1. Auth & Network Guard

- [x] 1.1 Guard `SessionExpiredDialog` in `AuthInterceptor` / `auth_provider.dart` so `401` responses without an active auth token do not trigger "Session Ended"
- [x] 1.2 Add unit tests verifying `401` suppresses `SessionExpiredDialog` for guests and preserves it for expired authenticated sessions

## 2. Guest Routing & Protected Tab Gating

- [x] 2.1 Update `AuthRoutes.redirect` in `packages/testpress/lib/navigation/routes/auth_routes.dart` to allow unauthenticated users on `/home`, `/store`, `/store/product/:slug`, and `/info`, and land on `/home` on cold launch
- [x] 2.2 Gate protected tabs (`Study`, `Exams`, `AI`, `Profile`) and protected routes (`/bookmarks`, `/downloads`, `/my-report`) to redirect guests to `/login?redirect=...`
- [x] 2.3 Add router tests in `packages/testpress/test/navigation/` covering guest access, cold launch to `/home`, and protected route redirection

## 3. Home, Store & Purchase Auth Gating

- [x] 3.1 Skip user-only background fetches (e.g., `/api/v2.5/me/`, user live classes) in `PaidActiveHomeScreen` / `GreetingSectionWidget` when unauthenticated
- [x] 3.2 Gate **Buy Now** on `ProductDetailScreen` to redirect guests to `/login?redirect=/store/product/<slug>`
- [x] 3.3 Add widget tests verifying guest Home/Store rendering and **Buy Now** login redirect
