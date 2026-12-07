## Context

The backend exposes `POST /api/v3/orders/discount-quote/` (`AllowAny`) taking `{"product": slug, "code": code, "plan_detail_id": id?}` and returning `{"original_price", "discount_amount", "discounted_price", "processing_fee", "total"}` without creating a persistent `Order`. Meanwhile, `createOrder` and `apply-discount` remain authenticated.

## Goals / Non-Goals

**Goals:**
- Allow unauthenticated users on `ProductDetailScreen` to preview valid/invalid coupon codes via `POST /api/v3/orders/discount-quote/`.
- Avoid calling `createOrder`, `applyCoupon`, `removeCoupon`, or `confirmOrder` with a quote order ID (`id: 0`).
- Ensure a guest quote that survives login never charges full price by re-applying `appliedCouponCode` onto a real order during `_handlePurchase`.

**Non-Goals:**
- Changing `ProductDiscountSheet` / `ProductDetailScreen` to a separate state type (reusing `OrderDto.fromQuote` keeps existing UI and tests compatible).

## Decisions

1. **DTO + DataSource layer (`DiscountQuoteDto`):**
   - Add `DiscountQuoteDto` in `packages/core/lib/data/models/store_models.dart` and `quoteDiscount` across `DataSource`, `HttpDataSource`, `MockDataSource`, and `StoreRepository`.

2. **`OrderDto.fromQuote` & `isQuote` helper:**
   - Add `OrderDto.quoteStatus`, `isQuote` (`id == 0 && status == quoteStatus`), and `factory OrderDto.fromQuote(...)` so sentinel values are encapsulated in `OrderDto`.

3. **Post-login purchase fallback in `ProductDetailScreen._handlePurchase`:**
   - Check `!discountOrder.isQuote` before confirming `discountOrder`.
   - If `!hasRealOrder` and `appliedCouponCode != null`, run `createOrder` → `applyCoupon(created.id, appliedCouponCode)` → `confirmOrder` instead of `createAndConfirmOrder` without a coupon.
