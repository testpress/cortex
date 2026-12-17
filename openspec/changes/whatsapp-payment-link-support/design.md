## Context

`ProductDetailScreen` (`packages/courses`) initiates checkout via `_initiatePurchase`, which currently checks authentication, optional subscription plan selection, and then pushes `PaymentProcessingScreen` (`packages/core`) to create/confirm orders through Razorpay or PayU.

Backend PR `#13427` added an optional `payment_link` string to product payloads (`/api/v3/products/<slug>`). `packages/courses` already depends on `url_launcher`.

## Goals / Non-Goals

**Goals:**
- Parse and serialize `payment_link` on `ProductDto` (`paymentLink`).
- On non-iOS platforms, when an authenticated user taps Buy Now on a product with a valid `http`/`https` `paymentLink`, open the link in an external application (`LaunchMode.externalApplication`) without creating a store order.
- On iOS (`defaultTargetPlatform == TargetPlatform.iOS`), ignore `paymentLink` and continue through the normal in-app checkout flow to prevent App Store rejection.
- Fall back gracefully to native checkout if `paymentLink` is missing, malformed, non-http(s), or fails to launch while mounted.

**Non-Goals:**
- Changing store UI layout, button styling, or `buy_now_text` rendering (already supported by `ProductDto.buyNowText`).
- Hardcoding WhatsApp numbers or pre-filled messages in the mobile app (the backend provides the full URL in `payment_link`).
- Bypassing guest login checks when `isAuthenticatedProvider` is false.

## Decisions

1. **Platform check via `defaultTargetPlatform == TargetPlatform.android`**
   - *Choice:* Guard external `paymentLink` launching with `defaultTargetPlatform == TargetPlatform.android` (returning `false` when `defaultTargetPlatform != TargetPlatform.android`) rather than `Platform.isAndroid` (`dart:io`).
   - *Rationale:* Matches the requirement to enable `payment_link` only on Android while keeping iOS on the in-app checkout/IAP flow, governs compliance behavior rather than visual styling, avoids `dart:io` coupling, and can be deterministically verified in Flutter widget tests via `debugDefaultTargetPlatformOverride`.

2. **Strict URI validation before launching**
   - *Choice:* Trim `product.paymentLink`, parse with `Uri.tryParse`, and require `isAbsolute && hasAuthority && host.isNotEmpty && (scheme == 'https' || scheme == 'http')`.
   - *Rationale:* Rejects blank strings, relative paths, and unsafe schemes (such as `javascript:` or `tel:`) before calling `launchUrl`.

3. **Placement in `_initiatePurchase`**
   - *Choice:* Run the `paymentLink` launch check right after the `isAuthenticatedProvider` check and right before `allPlanDetails.isNotEmpty && !_hasChosenPlan`.
   - *Rationale:* Keeps guest login gating intact while avoiding unnecessary subscription-sheet prompts or order creation when an external payment link handles the purchase.

## Risks / Trade-offs

- **External launch failure (`launchUrl` returns `false` or throws)** → Caught safely (and logged to Sentry on exception). If `!mounted`, return early; otherwise fall back to native checkout so the user is not stuck on an unresponsive button.
