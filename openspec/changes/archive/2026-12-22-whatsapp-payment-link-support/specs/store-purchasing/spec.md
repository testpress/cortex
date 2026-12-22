## ADDED Requirements

### Requirement: Product Payment Link Parsing
`ProductDto` SHALL support an optional `paymentLink` (`String?`) mapped to the `payment_link` JSON attribute in `fromJson` and `toJson`.

#### Scenario: Parsing and serializing payment_link
- **WHEN** `ProductDto.fromJson` receives a payload containing `'payment_link': 'https://wa.me/918982068851?text=Hello'`
- **THEN** `product.paymentLink` MUST equal `'https://wa.me/918982068851?text=Hello'`
- **AND** `product.toJson()['payment_link']` MUST preserve `'https://wa.me/918982068851?text=Hello'`

### Requirement: External Payment Link Checkout on Android Only
When an authenticated user taps the primary purchase button on `ProductDetailScreen`, the system SHALL open `product.paymentLink` externally on Android (`defaultTargetPlatform == TargetPlatform.android`) if it is a valid `http` or `https` URL, and skip `paymentLink` on iOS (and other non-Android platforms).

#### Scenario: Launching valid payment link on Android
- **WHEN** `defaultTargetPlatform` is `TargetPlatform.android` and an authenticated user taps Buy Now on a product with a valid `http` or `https` `paymentLink`
- **THEN** the system MUST call `launchUrl` with `LaunchMode.externalApplication` for that URI
- **AND** MUST return without creating an order (`createAndConfirmOrder` is not called)

#### Scenario: Skipping payment link on iOS
- **WHEN** `defaultTargetPlatform` is `TargetPlatform.iOS` and an authenticated user taps Buy Now on a product with a `paymentLink`
- **THEN** the system MUST NOT launch `paymentLink`
- **AND** MUST proceed with the standard in-app checkout flow

#### Scenario: Falling back when payment link is invalid or fails to launch
- **WHEN** `product.paymentLink` is null, empty, not a valid `http`/`https` URL, or `launchUrl` returns `false` / throws while the widget remains mounted
- **THEN** the system MUST fall back to the standard in-app checkout flow without crashing
