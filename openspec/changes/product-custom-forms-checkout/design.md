# Design: Product Custom Forms in Cortex Checkout

## SDK Boundary Compliance
- Shared DTOs (`ProductCustomFormDto`, `ProductCustomFormFieldDto`, `ProductCustomFormMode`) live in `packages/core/lib/data/models/product_custom_form_dto.dart` and are exported via `packages/core/lib/data/data.dart`.
- Shared neutral-UI widgets live in `packages/core/lib/widgets/custom_form/`:
  - `custom_form_toggle.dart` (48×48dp accessible checkbox using `LucideIcons`)
  - `custom_form_consent_label.dart` (safe HTML links `a`/`br`, `url_launcher`, `required` asterisk)
  - `custom_form_select_field.dart` (searchable dropdown selector using `AppSemantics.dropdown`)
  - `custom_form_upload.dart` (`CustomFormUpload` typedef + validation constants)
- `packages/core/lib/core.dart` exports the shared widgets. `packages/courses` imports ONLY `package:core/core.dart` and never imports `packages/profile`.
- Existing `packages/profile` files are not moved or deleted.

## Data & Network Layer
- `DataSource.createOrder` adds optional `customFields` (`Map<String, Object?>?`) and `customFieldFiles` (`Map<String, CustomFormUpload>?`).
- `HttpDataSource.createOrder`:
  - If `customFieldFiles` is non-empty, sends `FormData.fromMap(...)` with JSON-encoded `order_items`, JSON-encoded `custom_fields`, and `MultipartFile.fromBytes(...)` entries keyed by `field.slug`.
  - Otherwise sends JSON body (omitting `custom_fields` when null/empty for backward compatibility).
- `MockDataSource.createOrder` accepts the same optional parameters.
- `StoreRepository.createOrder` and `StoreRepository.createAndConfirmOrder` forward the optional parameters.

## State & Error Parsing
- `ProductCustomFormController` (Riverpod `@riverpod` notifier keyed by product slug) in `packages/courses/lib/providers/product_custom_form_provider.dart` stores answers, files, field errors, general error, submitting flag, and `submittedOrderId`.
- Pure helper `parseCustomFormValidationErrors(Object error)` inspects `DioException.response?.data` (and nested/wrapped structures) to extract field errors keyed by slug plus any `__all__` / `detail` banner message.

## UI Components
- `ProductCustomFormConsentSection`: inline consent rows above the primary CTA in `ProductDetailPurchaseFooter`.
- `ProductCustomFormSheet`: pre-payment `AppBottomSheet` rendering all visible fields (`1`–`15`) using core primitives (`AppTextField`, `AppButton`, `AppText`, `AppCard`, `CustomFormToggle`, `CustomFormConsentLabel`, `CustomFormSelectField`), inline error text, general error banner, and gated submit CTA.
- `ProductDetailScreen`: coordinates standard, free, subscription, and coupon flows; creates the order with `custom_fields` **before** launching `PaymentProcessingScreen` so 400 validation errors keep the form open with answers preserved.
- `ProductInstallmentSheet`: when the product has a `questions` or `consent` form, collects/gates custom form answers before creating the installment order.

## Localization
- Add matching keys to `app_en.arb`, `app_ar.arb`, `app_ml.arb`, and `app_ta.arb`, then regenerate via `flutter gen-l10n` in `packages/core`.
