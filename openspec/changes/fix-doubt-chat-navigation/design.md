# Design: Doubt Chat Submission Navigation and Detail Lookup

## Approach
1. **Atomic post-submit route replacement (`AskDoubtFormScreen`)**:
   - Trigger `AppToast.show` before replacing/dismissing `AskDoubtFormScreen` and replace `Navigator.pop(context); context.push('/home/discussions/doubts/$newDoubtId');` with `context.pushReplacement('/home/discussions/doubts/$newDoubtId')` (and `context.pop()` on failure) so the form route is replaced atomically without reusing a popped `BuildContext`.
   - Update `ask_doubt_form_screen_test.dart` to mount a `GoRouter` covering `/home/discussions/doubts/ask` and `/home/discussions/doubts/:doubtId` and assert post-submit navigation directly.

2. **Filter-independent, deep-link-safe `doubtDetailProvider`**:
   - Add `Stream<DoubtDto?> watchDoubt(String doubtId)` to `DoubtRepository` querying `doubtsTable` by `id` without `doubtTypeFilter`.
   - Coalesce concurrent `DoubtRepository.syncReplies(doubtId)` requests using an in-flight map keyed by `doubtId` so `doubtDetailProvider` and `doubtRepliesProvider` share a single network request when a thread opens cold.
   - Update `doubtDetailProvider(id)` to preserve its `Future<DoubtDto>` signature, check `repo.watchDoubt(id).first`, call `await repo.syncReplies(id)` if uncached, subscribe to subsequent row updates (`skip(1)`) to call `ref.invalidateSelf()`, and throw only if the doubt is still absent after sync.
