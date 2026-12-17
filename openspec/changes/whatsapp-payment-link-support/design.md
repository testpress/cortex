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

1. **Core capability gate (`externalPaymentLinkSupportedProvider`)**
   - *Choice:* Define `externalPaymentLinkSupportedProvider` in `packages/core/lib/payment/external_payment_link_capability.dart` returning `!kIsWeb && defaultTargetPlatform == TargetPlatform.android`, mirroring `appleIapSupportedProvider` in `packages/core/lib/services/apple_iap_service.dart`.
   - *Rationale:* Keeps platform capability checks centralized in `core` rather than raw platform checks in domain screens, complies with Apple App Store guidelines prohibiting external purchase redirects for digital courses on iOS, and remains deterministically testable via `debugDefaultTargetPlatformOverride` or provider overrides.

2. **URI validation on `ProductDto.externalPaymentUri`**
   - *Choice:* Expose `Uri? get externalPaymentUri` on `ProductDto` that trims `paymentLink`, parses with `Uri.tryParse`, and requires `isAbsolute && hasAuthority && host.isNotEmpty && (scheme == 'https' || scheme == 'http')`.
   - *Rationale:* Rejects blank strings, relative paths, and unsafe schemes (such as `javascript:` or `ftp:`), keeps the screen thin, and makes URI validation directly unit-testable.

3. **Placement and double-tap guard in `_initiatePurchase`**
   - *Choice:* Make `_initiatePurchase` return `Future<void>` (invoked via `unawaited`), guard in-flight external launches with `_isLaunchingExternalPayment`, and run `_tryLaunchExternalPaymentLink` right after the `isAuthenticatedProvider` check and before `allPlanDetails.isNotEmpty && !_hasChosenPlan`.
   - *Rationale:* Preserves guest login gating while preventing duplicate external launches or races into native checkout on rapid double taps.

## Risks / Trade-offs

- **External launch failure (`launchUrl` returns `false` or throws)** → Caught safely (and logged to Sentry on exception). If `!mounted`, return early; otherwise fall back to native checkout so the user is not stuck on an unresponsive button.
