# Change: Fix Doubt Detail Lookup for Filtered and Deep-Linked Threads

## Why
`doubtDetailProvider(id)` previously watched `doubtsListProvider.future`, which only reads locally cached doubts matching the active `doubtTypeFilterProvider` (`All` / `AI` / `Mentor`). Opening a doubt via a cold deep link (`/discussions/doubts/:id`), from a lesson when another list filter is active, or for an uncached thread threw `Doubt with ID $id not found.` instead of fetching the thread via `syncReplies(id)`.

## What Changes
- Add `DoubtRepository.watchDoubt(String doubtId)` and coalesce concurrent `syncReplies(String doubtId)` calls in `packages/core`.
- Split single-doubt observation (`watchDoubt` `@riverpod` stream provider) from one-shot sync fallback in `doubtDetailProvider(id)` in `packages/core` so it resolves independently of `doubtTypeFilterProvider` and syncs uncached threads via `repo.syncReplies(id)`.
- Add unit and provider tests in `packages/core`.

## Impact
- Affected package: `packages/core`
- Affected spec: `doubts-core`
