# store-purchasing Specification

## Purpose
TBD - created by archiving change integrate-store-api. Update Purpose after archive.
## Requirements
### Requirement: Simple Product Purchasing
The system SHALL allow users to directly purchase a simple product (a product where `plan_ids` is empty). The order SHALL be created via `POST /api/v3/orders/` with only the product slug.

#### Scenario: User buys a simple product
- **WHEN** the user views a simple product (no `plan_ids`)
- **THEN** they can directly initiate checkout at the product's listed price

### Requirement: Subscription Product Plan Selection
The system SHALL require users to select a subscription plan and duration tier when purchasing a subscription product (a product with non-empty `plan_ids`). The subscription plan selector SHALL group options by plan, showing plan titles, bundled courses mapped from `plan.courseIds`, included benefits mapped from `plan.benefits` (or `plan.benefitIds`), and duration options without pre-selection.

#### Scenario: User views a subscription product
- **WHEN** the user views a product with `plan_ids` populated
- **THEN** the system SHALL display a duration selector showing available plans, their bundled courses, their included benefits, and their `plan_details` (with `duration_in_days`, `price`, and `strike_through_price`)

#### Scenario: User compares plan benefits
- **WHEN** the user inspects multiple plans in the subscription sheet
- **THEN** the system SHALL clearly display which benefits are included for each plan so the student can compare perk differences across tiers

#### Scenario: User selects a plan duration
- **WHEN** the user selects a duration tier under a plan
- **THEN** checkout SHALL create the order with `plan_detail_id: <selected_plan_detail_id>`

#### Scenario: User has not selected a duration tier
- **WHEN** the user attempts to checkout on a subscription product without selecting a tier
- **THEN** the system SHALL prevent checkout and prompt the user to select a duration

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

