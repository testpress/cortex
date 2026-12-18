## Context

Dashboard hero banners are fetched from `/api/v2.4/banner-ads/`, mapped to `DashboardBannerDto` (with `url` stored as `link`), persisted in `DashboardBannersTable`, and rendered on the dashboard via `TopCarouselSectionWidget` (`packages/testpress`) wrapping `HeroBannerCarousel` (`packages/courses`). Currently, `HeroBannerCarousel` renders images and page indicators without any tap handler, so `banner.link` is unused.

`packages/testpress` already has `DeepLinkHandler` (`resolve`, `isExternalUrl`, `filterRouteByAvailability`) and `goRouterProvider` for internal routing, as well as `url_launcher` (`LaunchMode.externalApplication`) for external URLs (as used in `PushNotificationService._dispatchRoute`).

## Goals / Non-Goals

**Goals:**
- Enable tapping a hero banner with a valid `link` to redirect the user to the target destination.
- Route internal URLs/paths through `DeepLinkHandler` and `goRouterProvider` (respecting `instituteSettingsProvider` feature flags and `NavTab` vs pushed routes).
- Launch external URLs in the external browser via `url_launcher`.
- Keep banners with `null`, empty, or `#` links non-interactive (no-op on tap, container semantics only).

**Non-Goals:**
- Modifying the `/api/v2.4/banner-ads/` API contract or `DashboardBannerDto` schema.
- Adding analytics/tracking events for banner clicks (unless added separately).
- Opening external banner links in an in-app WebView (external URLs use `LaunchMode.externalApplication`, consistent with push notifications).

## Decisions

1. **Callback delegation on `HeroBannerCarousel` (`onBannerTap`)**
   - *Choice:* Add `final void Function(HeroBanner banner)? onBannerTap;` to `HeroBannerCarousel` instead of importing `go_router` or `DeepLinkHandler` into `packages/courses`.
   - *Rationale:* `packages/courses` is a domain UI package and does not own `DeepLinkHandler` or `goRouterProvider` (which live in `packages/testpress`). Passing `onBannerTap` keeps `HeroBannerCarousel` decoupled and easy to test.
   - *Alternative considered:* Injecting a navigation service into `packages/courses` — rejected as unnecessary coupling for a single widget callback.

2. **Actionability check for `banner.link`**
   - *Choice:* Treat `link` as non-actionable when `link.trim().isEmpty || link.trim() == '#'`. Only wrap the banner item with `GestureDetector` and button semantics when `onBannerTap != null` and the link is actionable.
   - *Rationale:* `TopCarouselSectionWidget` currently maps `d.link ?? '#'` and some backend banners may omit `url` or use `#`. Non-actionable banners should not announce as clickable buttons to screen readers.

3. **Shared URL dispatch logic via `DeepLinkHandler` + `url_launcher`**
   - *Choice:* Resolve banner taps using the same logic as `PushNotificationService._dispatchRoute`: check `DeepLinkHandler.isExternalUrl(url, appHost: appHost)` → `launchUrl(uri, mode: LaunchMode.externalApplication)`; otherwise `DeepLinkHandler.resolve` → `DeepLinkHandler.filterRouteByAvailability` → `router.go` (for `NavTab` routes) or `router.push` (for non-tab routes). Extract a shared helper if clean to avoid duplicating dispatch logic between `PushNotificationService` and `TopCarouselSectionWidget`.
   - *Rationale:* Ensures consistent host matching, feature-flag filtering, and tab vs stack navigation across deep links, push notifications, and banners.

## Risks / Trade-offs

- **Gesture conflict with `PageView` and `Listener`** → `HeroBannerCarousel` uses a `Listener` (`onPointerDown`/`onPointerUp`) to pause/resume auto-play and `PageView` for horizontal swiping. Placing `GestureDetector(onTap: ...)` inside `PageView.builder`'s `itemBuilder` lets `PageView` win horizontal drags while cleanly firing `onTap` on taps.
- **External URL launch failure** → If `Uri.tryParse` fails or `launchUrl` returns `false`/throws, log the error and fail gracefully without crashing the dashboard.
