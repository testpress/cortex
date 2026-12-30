# store-installments Specification

## Purpose
TBD - created by archiving change store-product-features. Update Purpose after archive.
## Requirements
### Requirement: View Installment Plans
The system SHALL display available installment plans for a product and SHALL distinguish between a first-time installment enrollment and an active ongoing installment plan.

#### Scenario: Product has installments
- **WHEN** user views the installment plans sheet and `user_installment_plans` is empty or contains only non-ongoing entries (such as `PENDING` `status == "1"` with `paid_installment_count == 0`, or completed/waived entries `status == "2"` / `"5"`)
- **THEN** system displays the list of available installment plans

#### Scenario: User has an active ongoing installment plan
- **WHEN** `user_installment_plans` contains an ongoing entry with `paid_installment_count > 0` and an active/ongoing status (such as `OVERDUE` `status == "3"`, `PARTIALLY_PAID` `status == "4"`, or `"Active"`)
- **THEN** the system SHALL show a "Pay Next Installment" CTA with the due amount from `next_due_amount`

#### Scenario: Select an installment plan
- **WHEN** user selects a specific plan (first-time enrollment)
- **THEN** system highlights the selected plan and enables checkout with `installment_plan_id` sent to `POST /api/v3/orders/`

#### Scenario: No installment plans available
- **WHEN** `installment_plans` is empty
- **THEN** system hides the installments option entirely

### Requirement: External Payment Link Redirect on Installment Purchase
When an authenticated user triggers installment payment from `ProductInstallmentSheet` (first-time plan enrollment or ongoing next-installment payment) for a product with a valid `externalPaymentUri` on a supported platform (`externalPaymentLinkSupportedProvider == true`), the system SHALL launch the external payment URL externally instead of invoking `PaymentProcessingScreen` and SHALL close the installment sheet.

#### Scenario: Product has WhatsApp link and installment plans on Android
- **WHEN** an authenticated Android user opens `ProductInstallmentSheet` and taps the Pay button for an installment plan on a product with `payment_link` set
- **THEN** the external link (`product.externalPaymentUri`) is launched externally, the installment sheet closes, and no checkout order is created

#### Scenario: External payment link on iOS installment purchase
- **WHEN** an iOS user (`externalPaymentLinkSupportedProvider == false`) taps Pay inside `ProductInstallmentSheet` even if `payment_link` is set
- **THEN** the external link is skipped and normal native installment checkout proceeds

#### Scenario: External payment link launch fails on Android installment purchase
- **WHEN** launching `product.externalPaymentUri` fails or returns `false`
- **THEN** the system falls back cleanly to normal native installment checkout (`PaymentProcessingScreen`)

