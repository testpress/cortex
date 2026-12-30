# Change: Fix Doubt Chat Submission Navigation and Detail Lookup

## Why
Two edge cases affect the Doubt Chat navigation and detail loading flow:
1. After creating a doubt in `AskDoubtFormScreen`, `_submitDoubt` calls `Navigator.pop(context)` (which pops the form route itself since `_SubmitOptionsSheet` is an inline `AppBottomSheet`) and then calls `context.push('/home/discussions/doubts/$newDoubtId')` on the popped `BuildContext`, while on submission failure it pops the form and discards the user's input so they cannot retry.
2. `doubtDetailProvider(id)` watches `doubtsListProvider.future`, which only reads locally cached doubts matching the active `doubtTypeFilterProvider` (`All` / `AI` / `Mentor`). Opening a doubt via a cold deep link (`/discussions/doubts/:id`), from a lesson when another list filter is active, or for an uncached thread throws `Doubt with ID $id not found.` instead of fetching the thread via `syncReplies(id)`.

## What Changes
- Update `AskDoubtFormScreen._submitDoubt` to replace the form route atomically via `context.pushReplacement('/home/discussions/doubts/$newDoubtId')` on success, and keep the form open on failure while resetting `_isSubmitting` so the user can retry.
- Add `DoubtRepository.watchDoubt(String doubtId)` and coalesce concurrent `syncReplies(String doubtId)` calls in `packages/core`.
- Split single-doubt observation (`watchDoubt` `@riverpod` stream provider) from one-shot sync fallback in `doubtDetailProvider(id)` in `packages/core` so it resolves independently of `doubtTypeFilterProvider` and syncs uncached threads via `repo.syncReplies(id)`.
- Add widget and unit tests in `packages/discussions` and `packages/core`.

## Impact
- Affected packages: `packages/discussions`, `packages/core`
- Affected specs: `doubts-compose-ui`, `doubts-core`
