## Why

On iOS when Apple In-App Purchase (`appleIapEnabled`) is enabled, tapping a dashboard banner ad that links to a product (`/products/:slug` or `/store/product/:slug`) currently navigates unconditionally to `ProductDetailScreen`, even if that product does not have Apple IAP configured. Android and non-IAP flows should remain unaffected, while on iOS only products with Apple IAP configured should navigate.

## What Changes

- In `TopCarouselSectionWidget`, check `isAppleIapPlatformProvider` and `instituteSettingsProvider?.appleIapEnabled ?? false`.
- When both are `true` and the banner link resolves to `/store/product/:slug`:
  - Fetch the product via `storeRepositoryProvider` (`fetchProductDetail(slug)`).
  - Navigate to `/store/product/:slug` (with `extra: product`) only if `product.appleIapEnabled` is `true`.
  - If `product.appleIapEnabled` is `false` (or the fetch fails), stay on the dashboard without navigating.
- Android and non-IAP institutes continue using `dispatchAppUrl` unchanged.
- Update widget tests in `top_carousel_section_widget_test.dart`.

## Capabilities

### Modified Capabilities
- `dashboard-banners`: Gate product detail redirects from dashboard banner taps on iOS by checking whether the target product has Apple IAP configured.

## Impact

- `packages/testpress/lib/screens/dashboard/widgets/top_carousel_section_widget.dart`
- `packages/testpress/test/screens/dashboard/top_carousel_section_widget_test.dart`
