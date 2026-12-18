## 1. Implementation (`packages/testpress`)

- [x] 1.1 Update `onBannerTap` in `TopCarouselSectionWidget` to check `storeRepositoryProvider.fetchProductDetail(slug)` on iOS when `appleIapEnabled == true`, navigating to `/store/product/$slug` only if `product.appleIapEnabled` is `true`.

## 2. Tests & Verification

- [x] 2.1 Add widget tests in `top_carousel_section_widget_test.dart` covering iOS with `appleIapEnabled: true` (both `product.appleIapEnabled: true` and `false`) and non-iOS behavior.
- [x] 2.2 Run `flutter test test/screens/dashboard/top_carousel_section_widget_test.dart` and confirm all tests pass.
