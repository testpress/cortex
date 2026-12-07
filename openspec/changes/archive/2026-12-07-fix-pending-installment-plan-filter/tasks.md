## 1. Domain Model & UI Filter

- [x] 1.1 Add `isOngoing` getter to `UserInstallmentPlanDto` in `packages/core/lib/data/models/store_models.dart` that requires `paidInstallmentCount > 0` and excludes non-ongoing statuses (`"1"` Pending, `"2"` Paid, `"5"` Waive Off, etc.)
- [x] 1.2 Update `ProductInstallmentSheet` in `packages/courses/lib/widgets/store/product_installment_sheet.dart` to select the first `isOngoing` plan from `res.userInstallmentPlans` instead of checking `res.userInstallmentPlans.isNotEmpty`

## 2. Tests & Verification

- [x] 2.1 Add unit tests for `UserInstallmentPlanDto.isOngoing` in `packages/core/test/data/models/product_dto_test.dart` covering `"1"` (Pending / 0 paid), `"2"` (Paid), `"3"` (Overdue), `"4"` (Partially Paid), `"5"` (Waive Off), and `"active"`
- [x] 2.2 Add widget tests in `packages/courses/test/widgets/store/product_installment_sheet_test.dart` verifying `PENDING` (`status: "1"`, `paidInstallmentCount: 0`) shows the full installment plan list while `PARTIALLY_PAID` (`status: "4"`, `paidInstallmentCount: 1`) shows the Ongoing Installment view
- [x] 2.3 Run `flutter test` on `packages/core/test/data/models/product_dto_test.dart` and `packages/courses/test/widgets/store/product_installment_sheet_test.dart`
