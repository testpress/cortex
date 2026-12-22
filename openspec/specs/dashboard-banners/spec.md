# dashboard-banners Specification

## Purpose
TBD - created by archiving change disable-banner-product-redirect-ios. Update Purpose after archive.
## Requirements
### Requirement: Gate product detail redirect on iOS banner taps by product IAP status
When running on iOS with `instituteSettings.appleIapEnabled == true`, `TopCarouselSectionWidget` SHALL check the target product's `appleIapEnabled` flag before navigating to `/store/product/:slug` from a banner tap.

#### Scenario: Product banner with Apple IAP configured on iOS
- **WHEN** `isAppleIapPlatformProvider` is `true` and `instituteSettings.appleIapEnabled` is `true`
- **AND** the user taps a banner linking to `/products/upsc-2026` whose product has `appleIapEnabled: true`
- **THEN** the app SHALL navigate to `/store/product/upsc-2026`.

#### Scenario: Product banner without Apple IAP configured on iOS
- **WHEN** `isAppleIapPlatformProvider` is `true` and `instituteSettings.appleIapEnabled` is `true`
- **AND** the user taps a banner linking to `/products/upsc-2026` whose product has `appleIapEnabled: false`
- **THEN** the app SHALL stay on `/home` without navigating to `/store/product/upsc-2026`.

#### Scenario: Product banner tapped on Android or when Apple IAP is disabled
- **WHEN** `isAppleIapPlatformProvider` is `false` or `instituteSettings.appleIapEnabled` is `false`
- **AND** the user taps a banner linking to `/products/upsc-2026`
- **THEN** the app SHALL navigate directly via `dispatchAppUrl` without an extra pre-navigation check.
