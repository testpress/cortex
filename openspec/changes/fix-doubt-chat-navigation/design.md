# Design: Doubt Detail Lookup

## Approach
1. **Filter-independent, deep-link-safe `doubtDetailProvider`**:
   - Add `Stream<DoubtDto?> watchDoubt(String doubtId)` to `DoubtRepository` querying `doubtsTable` by `id` without `doubtTypeFilter`.
   - Coalesce concurrent `DoubtRepository.syncReplies(doubtId)` requests using an in-flight map keyed by `doubtId` (cleaned up in `finally` on both success and failure) so `doubtDetailProvider` and `doubtRepliesProvider` share a single network request when a thread opens cold.
   - Expose a `@riverpod` stream provider `watchDoubt(id)` for reactive DB observation and keep `doubtDetail(id)` as a `Future<DoubtDto>` provider that reads `ref.watch(watchDoubtProvider(id).future)`, performs a one-shot `await repo.syncReplies(id)` when uncached, and throws only if the doubt remains absent after sync.
