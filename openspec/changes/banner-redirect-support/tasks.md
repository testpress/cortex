## 1. HeroBannerCarousel Tap Support (`packages/courses`)

- [x] 1.1 Add optional `onBannerTap` (`void Function(HeroBanner banner)?`) parameter to `HeroBannerCarousel` in `packages/courses/lib/widgets/hero_banner_carousel.dart`.
- [x] 1.2 Wrap actionable banner items (`link.trim().isNotEmpty && link.trim() != '#'` when `onBannerTap != null`) with `GestureDetector` and `AppSemantics.button` in `HeroBannerCarousel`, leaving non-actionable banners as non-interactive containers.
- [x] 1.3 Add widget tests in `packages/courses/test/widgets/hero_banner_carousel_test.dart` covering `onBannerTap` invocation for actionable links and no-op/non-button semantics for empty or `#` links.

## 2. Dashboard Banner Redirect Dispatch (`packages/testpress`)

- [x] 2.1 Extract or reuse URL dispatch logic (`DeepLinkHandler.isExternalUrl` + `launchUrl` for external URLs, and `DeepLinkHandler.resolve` + `DeepLinkHandler.filterRouteByAvailability` + `goRouterProvider` for internal routes) so it can be shared cleanly without duplicating `PushNotificationService._dispatchRoute`.
- [x] 2.2 Wire `onBannerTap` in `TopCarouselSectionWidget` (`packages/testpress/lib/screens/dashboard/widgets/top_carousel_section_widget.dart`) to dispatch actionable banner links and ignore empty/`#` links.
- [x] 2.3 Add widget/unit tests in `packages/testpress/test/screens/dashboard/` verifying internal deep-link routing (`router.go` vs `router.push`), external URL launching via `url_launcher`, and no-op for non-actionable links.

## 3. Verification

- [x] 3.1 Run `flutter test` for `packages/courses/test/widgets/hero_banner_carousel_test.dart` and `packages/testpress` dashboard/navigation tests to confirm all tests pass.
