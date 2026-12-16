## Why

Institutes using Testpress sell paid courses and digital content on the web and Android, while Cortex iOS has had no native In-App Purchase (IAP) flow. Apple requires digital content sold inside iOS apps to use StoreKit In-App Purchases and has rejected app updates—and warned against temporarily hiding the store during review—when paid products are sold externally without an in-app purchase option.

Adding native Apple IAP to Cortex iOS unblocks App Store releases and routine updates for enabled institutes while keeping existing web and Android payment flows unchanged.

## What Changes

- **Localized iOS pricing**: Show eligible products on iOS with localized prices from Apple StoreKit (falling back to backend-configured Apple prices when StoreKit details are not yet loaded) and hide web strikethrough pricing.
- **Native StoreKit checkout**: Support purchasing lifetime products and fixed-duration subscriptions through Apple's native purchase sheet, backed by a pending Testpress Order and student account token.
- **Transaction verification & states**: Submit completed Apple transactions to the backend for verification before granting access, and display clear loading, pending, cancelled, failed, and success states.
- **Entitlement-aware CTA**: Show **Start Learning** instead of **Buy Now** when the student already has valid access to the product's courses.
- **iOS compliance guardrails**: Hide unsupported checkout options (coupons, discounts, installments) when Apple IAP is active on iOS, and block fallback to external payment gateways.
- **Platform isolation & tests**: Keep Android and web purchase flows unchanged and add unit and widget tests covering StoreKit integration and purchase UI states.

## Capabilities

### New Capabilities
- `apple-iap-purchase-flow`: Native Apple StoreKit In-App Purchase flow, localized pricing, pending Order initiation, and backend transaction verification in Cortex iOS.

### Modified Capabilities
- None. Existing web and Android checkout flows remain intact.

## Out of Scope
- App-startup recovery for unfinished transactions and **Restore Purchases** in iOS Settings (planned as a follow-up change).
- Coupons, discounts, installments, and discounted subscription upgrades on iOS Apple IAP.
- Automated institute payout or Apple commission reconciliation.

## Impact
- **`packages/core`**: StoreKit service abstraction, store/institute model extensions, and order/verification API support.
- **`packages/courses`**: Store repository, Apple IAP state management, product cards/detail UI, and automated tests.
- **`packages/testpress`**: Localized Apple IAP pricing on dashboard product cards for iOS.
- **Android & Web**: Unchanged.
