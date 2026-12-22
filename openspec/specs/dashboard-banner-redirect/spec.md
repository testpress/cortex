# dashboard-banner-redirect Specification

## Purpose
TBD - created by archiving change banner-redirect-support. Update Purpose after archive.
## Requirements
### Requirement: Hero Banner Tap Interaction
`HeroBannerCarousel` SHALL support an optional tap callback (`onBannerTap`) that is invoked when a user taps a banner with an actionable link.

#### Scenario: Tapping a banner with a valid link
- **WHEN** `HeroBannerCarousel` has an `onBannerTap` callback and the user taps a banner whose `link` is non-empty and not `#`
- **THEN** `onBannerTap` MUST be called with that `HeroBanner` instance
- **AND** the banner MUST expose button semantics for accessibility

#### Scenario: Tapping a banner with a non-actionable link
- **WHEN** a banner has an empty, whitespace-only, or `#` `link` (or `onBannerTap` is null)
- **THEN** tapping the banner MUST NOT invoke `onBannerTap`
- **AND** the banner MUST NOT expose interactive button semantics

### Requirement: Dashboard Banner Redirect Resolution
When a user taps a hero banner on the dashboard (`TopCarouselSectionWidget`), the system SHALL redirect the user to the target destination based on whether the banner link is internal or external.

#### Scenario: Redirecting to an internal route or deep link
- **WHEN** the user taps a hero banner whose `link` is an internal path (e.g., `/courses/15`, `/products/neet-2026`) or an internal host URL (e.g., `https://staging.testpress.in/courses/15`)
- **THEN** the system MUST resolve the link via `DeepLinkHandler.resolve` and `DeepLinkHandler.filterRouteByAvailability` using the current `appHost` and `instituteSettingsProvider`
- **AND** navigate using `router.go` if the resolved target is a `NavTab` route, or `router.push` otherwise

#### Scenario: Redirecting to an external URL
- **WHEN** the user taps a hero banner whose `link` is an external URL (`DeepLinkHandler.isExternalUrl` returns `true`)
- **THEN** the system MUST attempt to open the URL externally via `launchUrl` with `LaunchMode.externalApplication`
- **AND** if launching fails or throws, it MUST fail gracefully without crashing

#### Scenario: Ignoring banners without a redirect URL
- **WHEN** a `DashboardBannerDto` has `link` equal to `null`, empty, or `#`
- **THEN** tapping the banner MUST be a no-op and MUST NOT trigger navigation or external URL launch

