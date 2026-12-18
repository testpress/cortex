## Context

`TopCarouselSectionWidget` dispatches `banner.link` via `dispatchAppUrl`, which resolves `/products/:slug` and `/store/product/:slug` to `/store/product/:slug` and pushes `ProductDetailScreen`. `DashboardBannerDto` does not carry `appleIapEnabled`.

## Decisions

1. **Client-side product IAP check on iOS banner taps**:
   - Compute `isIos = ref.read(isAppleIapPlatformProvider)` and `appleIapEnabled = settings?.appleIapEnabled ?? false`.
   - When `isIos && appleIapEnabled`, resolve `banner.link` via `DeepLinkHandler.resolve` + `DeepLinkHandler.filterRouteByAvailability`.
   - If the resolved route starts with `'/store/product/'`, extract `slug` and call `ref.read(storeRepositoryProvider).fetchProductDetail(slug)`.
   - Only push `/store/product/$slug` (with `extra: product`) if `product.appleIapEnabled == true`.
   - Otherwise, return without navigating.
   - Non-product banner links, Android, and non-IAP institutes call `dispatchAppUrl` directly.
