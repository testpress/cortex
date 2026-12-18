## Why

The backend v3 installment plans endpoint (`/api/v3/products/<slug>/installment-plans/`) currently returns `PENDING` (`status: "1"`, `paid_installment_count: 0`) entries in `user_installment_plans` when a user previously initiated and abandoned an installment checkout. Because `ProductInstallmentSheet` only checks `res.userInstallmentPlans.isNotEmpty`, users who have never completed an installment payment are shown the "Ongoing Installment" screen (`0 Paid`, `Pay Next Installment (#1)`) instead of the full installment schedule.

## What Changes

- Filter `userInstallmentPlans` in `ProductInstallmentSheet` to only treat a plan as ongoing when at least one installment has been paid (`paidInstallmentCount > 0`) and the plan status is an ongoing state (not `PENDING` `"1"`, `PAID` `"2"`, or `WAIVE_OFF` `"5"`).
- Update `UserInstallmentPlanDto` / `store-installments` spec to reflect the actual backend status enum (`"1"`–`"5"`) and `paid_installment_count > 0` check instead of `status == "Active"`.
- Add unit/widget tests covering `PENDING` (`"1"`, `0` paid) vs ongoing (`"3"`/`"4"`, `> 0` paid) `user_installment_plans` responses.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `store-installments`: Clarify that an ongoing installment plan is only shown when `user_installment_plans` contains an active/partially paid/overdue plan (`paid_installment_count > 0` and `status` not in `["1", "2", "5"]`), falling back to the full installment plan list for `PENDING` (`"1"`, `0` paid) records.

## Impact

- `packages/core/lib/data/models/store_models.dart` (`UserInstallmentPlanDto` helper getter for active/ongoing status)
- `packages/courses/lib/widgets/store/product_installment_sheet.dart` (`ProductInstallmentSheet` ongoing plan selection)
- `packages/courses/test/widgets/store/product_installment_sheet_test.dart`
- `packages/core/test/data/models/product_dto_test.dart`
