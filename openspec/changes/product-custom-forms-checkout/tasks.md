# Tasks

- [x] Create OpenSpec change artifacts (`proposal.md`, `specs/`, `design.md`, `tasks.md`).
- [x] Add `ProductCustomFormDto`, `ProductCustomFormFieldDto`, `ProductCustomFormMode`, and parse `custom_form` on `ProductDto`.
- [x] Add shared custom form widgets in `packages/core/lib/widgets/custom_form/` and export from `packages/core/lib/core.dart`.
- [x] Add `html: ^0.15.6` to `packages/core/pubspec.yaml` (already resolved at `0.15.7` in `pubspec.lock`).
- [x] Extend `DataSource`, `HttpDataSource`, `MockDataSource`, and `StoreRepository` `createOrder` / `createAndConfirmOrder` with `customFields` and `customFieldFiles` (multipart when files exist).
- [x] Add L10n strings across `en`, `ar`, `ml`, `ta` and regenerate localizations (`flutter gen-l10n`).
- [x] Implement `ProductCustomFormController` (`NotifierProvider.autoDispose.family`) and `parseCustomFormValidationErrors` in `packages/courses`.
- [x] Implement `ProductCustomFormFieldInput`, `ProductCustomFormConsentSection`, and `ProductCustomFormSheet` in `packages/courses`.
- [x] Wire `ProductDetailScreen`, `ProductDetailPurchaseFooter`, `ProductDiscountNotifier`, and `ProductInstallmentSheet` (preserving answers on error, reusing existing response on retry, keeping no-form products unchanged).
- [x] Add DTO, error parser, HTTP/validation, and widget tests.
- [x] Run `flutter gen-l10n`, `flutter analyze`, `dart format --output=none --set-exit-if-changed`, and targeted `flutter test`.
- [ ] Device verification on Android & iOS (not executed in this session).
- [ ] `build_runner` codegen for `@riverpod` (blocked in this environment by `analyzer 7.6.0` / `riverpod_generator 2.6.5` crashing on Dart 3.13 `visitDotShorthandPropertyAccess`; worked around cleanly with manual `NotifierProvider.autoDispose.family`).
