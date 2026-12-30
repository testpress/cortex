## 1. Repository & Provider Fix (`packages/core`)

- [x] 1.1 Add `watchDoubt(String doubtId)` and coalesce concurrent `syncReplies(String doubtId)` calls in `packages/core/lib/data/repositories/doubt_repository.dart`.
- [x] 1.2 Add `watchDoubt` `@riverpod` stream provider and simplify `doubtDetail` in `packages/core/lib/data/providers/doubt_providers.dart` to read `watchDoubtProvider(id).future` with one-shot `syncReplies` fallback, and regenerate `doubt_providers.g.dart`.

## 2. Post-Submit Navigation Fix (`packages/discussions`)

- [x] 2.1 Update `AskDoubtFormScreen._submitDoubt` in `packages/discussions/lib/screens/ask_doubt_form_screen.dart` to use `context.pushReplacement('/home/discussions/doubts/$newDoubtId')` on success and keep the form open on failure.

## 3. Tests & Verification

- [x] 3.1 Add unit tests for `DoubtRepository.watchDoubt` and `syncReplies` coalescing/error cleanup in `packages/core/test/data/repositories/doubt_repository_test.dart`, and provider tests for `doubtDetailProvider` (filter independence, cold deep-link sync, status updates, unknown-ID error & cleanup) in `packages/core/test/data/providers/doubt_provider_test.dart`.
- [x] 3.2 Update `packages/discussions/test/screens/ask_doubt_form_screen_test.dart` to use `GoRouter` and verify post-submit replacement navigation and failure retention/retry.
