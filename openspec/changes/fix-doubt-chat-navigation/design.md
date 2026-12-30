# Design: Doubt Chat Submission Navigation and Detail Lookup

## Approach
1. **Atomic post-submit route replacement and retry-safe error handling (`AskDoubtFormScreen`)**:
   - On success, trigger `AppToast.show` and replace `Navigator.pop(context); context.push('/home/discussions/doubts/$newDoubtId');` with `context.pushReplacement('/home/discussions/doubts/$newDoubtId')` so the form route is replaced atomically without reusing a popped `BuildContext`.
   - On submission failure, keep `AskDoubtFormScreen` open, display `doubtsSubmitErrorMessage` toast, and reset `_isSubmitting` in `finally` so typed content and attachments are preserved for retry.
   - Update `ask_doubt_form_screen_test.dart` to mount a `GoRouter` covering `/home/discussions/doubts/ask` and `/home/discussions/doubts/:doubtId` and assert post-submit replacement navigation and failure retry behavior.

2. **Filter-independent, deep-link-safe `doubtDetailProvider`**:
   - Add `Stream<DoubtDto?> watchDoubt(String doubtId)` to `DoubtRepository` querying `doubtsTable` by `id` without `doubtTypeFilter`.
   - Coalesce concurrent `DoubtRepository.syncReplies(doubtId)` requests using an in-flight map keyed by `doubtId` (cleaned up in `finally` on both success and failure) so `doubtDetailProvider` and `doubtRepliesProvider` share a single network request when a thread opens cold.
   - Expose a `@riverpod` stream provider `watchDoubt(id)` for reactive DB observation and keep `doubtDetail(id)` as a `Future<DoubtDto>` provider that reads `ref.watch(watchDoubtProvider(id).future)`, performs a one-shot `await repo.syncReplies(id)` when uncached, and throws only if the doubt remains absent after sync.
