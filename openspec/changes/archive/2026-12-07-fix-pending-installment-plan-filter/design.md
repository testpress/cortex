## Context

The v3 endpoint `GET /api/v3/products/<slug>/installment-plans/` returns `user_installment_plans` containing any `UserInstallmentPlan` row for the authenticated user on that product, including `PENDING` (`status: "1"`, `paid_installment_count: 0`) rows created during previously abandoned or failed checkouts.

Backend `UserInstallmentPlan.status` values:
- `"1"`: `PENDING` (`paid_installment_count == 0`)
- `"2"`: `PAID` (fully paid)
- `"3"`: `OVERDUE` (ongoing, overdue)
- `"4"`: `PARTIALLY_PAID` (ongoing, partially paid)
- `"5"`: `WAIVE_OFF` (closed/waived)

Currently:
1. `UserInstallmentPlanDto.fromJson` defaults `status` to `'active'` when missing and has no helper to distinguish an active ongoing plan from a `PENDING` (`"1"`) or completed (`"2"`, `"5"`) plan.
2. `ProductInstallmentSheet` checks `res.userInstallmentPlans.isNotEmpty` and immediately renders `_buildUserOngoingInstallment(res.userInstallmentPlans.first)`.

## Goals / Non-Goals

**Goals:**
- Prevent `PENDING` (`"1"`, `paid_installment_count == 0`) or completed/waived (`"2"`, `"5"`) `user_installment_plans` entries from triggering the "Ongoing Installment" UI.
- Keep backward compatibility if a test or future API returns `status: "Active"` / `"active"` with `paidInstallmentCount > 0`.

**Non-Goals:**
- Changing backend `UserInstallmentPlan` creation or API response format.
- Redesigning the `_buildUserOngoingInstallment` UI.

## Decisions

### 1. Add `isOngoing` getter on `UserInstallmentPlanDto`
In `packages/core/lib/data/models/store_models.dart`, add a `bool get isOngoing` getter on `UserInstallmentPlanDto`:
- Returns `false` if `paidInstallmentCount <= 0`.
- Returns `false` if normalized `status` (lowercased/trimmed) is `'1'` (`PENDING`), `'2'` (`PAID`), `'5'` (`WAIVE_OFF`), `'pending'`, `'paid'`, `'completed'`, `'cancelled'`, `'failed'`, or `'waive_off'`.
- Otherwise returns `true` (covers backend `'3'` `OVERDUE`, `'4'` `PARTIALLY_PAID`, and `'active'`).

### 2. Filter `userInstallmentPlans` in `ProductInstallmentSheet`
In `packages/courses/lib/widgets/store/product_installment_sheet.dart`:
- Replace `if (res.userInstallmentPlans.isNotEmpty)` with `final ongoingPlan = res.userInstallmentPlans.where((p) => p.isOngoing).firstOrNull;` (or `cast`/`firstWhere` without extra imports).
- If `ongoingPlan != null`, render `_buildUserOngoingInstallment(context, ongoingPlan, design)`.
- Otherwise, fall through to the normal `res.installmentPlans` list/details flow.

## Risks / Trade-offs

- **Risk:** If a user has a `PENDING` (`"1"`) row and selects a plan to pay, the backend `process_installment_payment` calls `get_or_create_user_installment_plan`, which reuses the existing row cleanly.
- **Risk:** Minimal surface area; purely additive getter on `UserInstallmentPlanDto` and a 3-line filter in `ProductInstallmentSheet`.
