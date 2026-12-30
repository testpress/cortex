## 1. Repository & Provider Fix (`packages/core`)

- [x] 1.1 Add `watchDoubt(String doubtId)` and coalesce concurrent `syncReplies(String doubtId)` calls in `packages/core/lib/data/repositories/doubt_repository.dart`.
- [x] 1.2 Update `doubtDetail` in `packages/core/lib/data/providers/doubt_providers.dart` to watch by ID directly and sync via `syncReplies` when uncached.

## 2. Post-Submit Navigation Fix (`packages/discussions`)

- [x] 2.1 Update `AskDoubtFormScreen._submitDoubt` in `packages/discussions/lib/screens/ask_doubt_form_screen.dart` to use `context.pushReplacement('/home/discussions/doubts/$newDoubtId')` on success and `context.pop()` on failure.

## 3. Tests & Verification

- [x] 3.1 Add unit tests for `DoubtRepository.watchDoubt` and `syncReplies` coalescing in `packages/core/test/data/repositories/doubt_repository_test.dart`, and provider tests for `doubtDetailProvider` (filter independence and cold deep-link sync) in `packages/core/test/data/providers/doubt_provider_test.dart`.
- [x] 3.2 Update `packages/discussions/test/screens/ask_doubt_form_screen_test.dart` to use `GoRouter` and verify post-submit replacement navigation and failure dismissal.
- [x] 3.3 Run `dart format`, `flutter analyze`, and `flutter test` across `packages/core` and `packages/discussions`.
