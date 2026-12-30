## ADDED Requirements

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
