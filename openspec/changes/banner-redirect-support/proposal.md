## Why

Dashboard hero banners already receive and persist a `url` (`link`) from the backend `/api/v2.4/banner-ads/` endpoint, but tapping a banner in the UI currently does nothing. Users expect tapping a promotional hero banner to navigate to its target destination (either an internal app screen or an external web page).

## What Changes

- Add tap interaction support (`onBannerTap` callback) to `HeroBannerCarousel` in `packages/courses` when a banner has a valid, actionable link.
- Wire `TopCarouselSectionWidget` in `packages/testpress` to handle banner taps by routing internal URLs through `DeepLinkHandler` + `goRouterProvider` and launching external URLs via `url_launcher`.
- Ignore empty, `null`, or placeholder (`#`) banner links so non-actionable banners do not trigger navigation or announce as interactive buttons.
- Add unit/widget tests for banner tap callbacks and redirect resolution.

## Capabilities

### New Capabilities
- `dashboard-banner-redirect`: Tap-to-redirect handling for dashboard hero banners, supporting internal deep-link routing, external URL launching, and graceful no-op for non-actionable links.

### Modified Capabilities
<!-- No existing spec requirements are changing; `api-dashboard-banners` already maps `url` to `link`. -->

## Impact

- `packages/courses/lib/widgets/hero_banner_carousel.dart`: Add optional `onBannerTap` callback and tap/semantics wrapper on banner items.
- `packages/testpress/lib/screens/dashboard/widgets/top_carousel_section_widget.dart`: Wire `onBannerTap` to resolve and dispatch banner links.
- `packages/testpress/lib/navigation/` & `packages/testpress/lib/providers/push_notification_service.dart`: Reuse or share URL dispatch logic (`DeepLinkHandler` + `launchUrl`).
- `packages/courses/test/widgets/hero_banner_carousel_test.dart` & `packages/testpress/test/screens/dashboard/`: Add widget tests for banner redirect behavior.
