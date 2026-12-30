# Product Custom Forms in Cortex Checkout

## Why
Students purchasing products with attached published `PRODUCT` custom forms in Testpress web checkout must complete required questions and consents (including file uploads and Decision Boxes) before paying. Cortex Flutter checkout currently ignores `custom_form` on `ProductDto` and omits `custom_fields` on order creation, causing `400 Bad Request` errors and missing web parity.

## What Changes
- Parse `custom_form` metadata on `ProductDto` with safe handling for missing/null/malformed payloads and filtering out `hidden == true` questions.
- Add shared, neutral-UI custom-form primitives in `packages/core/lib/widgets/custom_form/` (toggle, safe HTML consent label, select dropdown, upload typedef) so `packages/courses` can reuse them without importing `packages/profile`.
- Extend `DataSource`, `HttpDataSource`, `MockDataSource`, and `StoreRepository` `createOrder` / `createAndConfirmOrder` to send `slug`-keyed `custom_fields` as JSON (no files) or `multipart/form-data` with JSON-encoded `order_items` / `custom_fields` and file parts keyed by `slug` (when files exist).
- Support `none`, `consent` (inline above CTA), and `questions` (pre-payment bottom sheet) modes in Cortex checkout (`ProductDetailScreen`, `ProductDetailPurchaseFooter`, `ProductDiscountNotifier`, `ProductInstallmentSheet`).
- Gate payment actions until required fields and consents are satisfied; parse both `{"custom_fields": ...}` and flat/`{"detail": ...}` 400 validation errors and preserve entered answers for correction.
- Add localized strings in `app_en.arb`, `app_ar.arb`, `app_ml.arb`, and `app_ta.arb`.
- Do NOT build a standalone post-order `/custom-form/` edit/update flow. Retries on the same order reuse the existing saved response; new orders/installments require fresh submissions.
- Keep checkout unchanged for products with `custom_form == null` or no visible fields.

## Out of Scope
- Modifying `testpress_python`.
- Post-order custom form editing or update endpoints.
- Apple IAP custom-form backend contract changes (flagged as unresolved risk pending backend confirmation).
