# Spec: Product Custom Forms in Checkout

## Requirements

### Product Custom Form Metadata
- `ProductDto.fromJson` SHALL parse an optional `custom_form` object into `ProductCustomFormDto?`.
- Missing, null, or malformed `custom_form` values SHALL result in `customForm == null`.
- `ProductDto.toJson` SHALL serialize `custom_form` only when non-null to preserve backward compatibility.
- Hidden fields (`hidden == true`) MUST be filtered out of `visibleQuestions`.
- Display mode MUST resolve as:
  - `none` when `customForm == null` or `visibleQuestions` is empty.
  - `consent` when all visible questions have `type == 15` (`DECISION_BOX`).
  - `questions` otherwise.

### Supported Field Types & Client Validation
- Support all `CustomField` integer types `1`–`15`:
  - `1` (`FILE`), `2` (`PHOTO`), `3` (`NUMBER`), `4` (`DECIMAL`), `5` (`SHORT_TEXT`), `6` (`PARAGRAPH_TEXT`), `7` (`RADIO`), `8` (`CHECKBOX`), `9` (`DROP_DOWN`), `10` (`MULTIPLE_CHOICE`), `11` (`DATE`), `12` (`TIME`), `13` (`EMAIL`), `14` (`WEBSITE`), `15` (`DECISION_BOX`).
- Client-side validation MUST check:
  - Required fields non-empty (and `true` for required `DECISION_BOX`).
  - File/photo extensions (`jpg`, `jpeg`, `png` for `PHOTO`; plus `pdf`, `doc`, `docx`, `txt` for `FILE`) and size (`1 B` to `10 MB`).
  - `SHORT_TEXT` `pattern` regex full match using `error` message when provided.
  - Basic numeric/decimal/email/website format checks when non-empty.

### Checkout UI & Gating
- `mode == none`: checkout UI, CTA, discount, and installment flows remain unchanged.
- `mode == consent`: render inline Decision Box checkboxes with safe HTML links above the primary CTA; disable the CTA until all required Decision Boxes are checked.
- `mode == questions`: tapping Buy Now / Subscribe / Apply Discount (without an existing draft order) / Pay Installment opens a pre-payment `AppBottomSheet` containing all visible fields. The submit CTA is gated on required consents and validates all fields before submitting.

### Submission & Retry Semantics
- Submit `custom_fields` keyed by `field.slug` on initial `POST /api/v3/orders/` (including free and 100%-discounted orders):
  - Without files: JSON body with `custom_fields` map.
  - With files: `multipart/form-data` with JSON-encoded `order_items`, JSON-encoded `custom_fields` (excluding file fields), and `MultipartFile` parts keyed by `field.slug`.
- Do NOT add a standalone post-order `/custom-form/` edit flow.
- Retries on the same created order (`orderId`) reuse the existing response without duplicate submission.
- New orders and installment orders require fresh submissions.

### Error Handling & Preservation
- Parse server 400 validation errors in both `{"custom_fields": {"<slug>": ["..."]}}` and flat `{"<slug>": ["..."]}` / `{"detail": "..."}` shapes.
- Keep user answers and selected files intact when validation fails so students can correct and resubmit.
- Report unexpected failures to `SentryService` without swallowing stack traces or displaying raw `e.toString()`.
