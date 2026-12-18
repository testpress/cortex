## 1. Data Layer (Core)

- [x] 1.1 Update `AppDatabase.watchRepliesForDoubt` in `packages/core/lib/data/db/app_database.dart` to sort by `OrderingTerm.asc(t.createdAt)`
- [x] 1.2 Update `DoubtRepository.getDoubtReplies` in `packages/core/lib/data/repositories/doubt_repository.dart` to sort cached reads by `OrderingTerm.asc(t.createdAt)`

## 2. UI Layer (Discussions)

- [x] 2.1 Update `_DoubtScrollBodyState` in `packages/discussions/lib/screens/doubt_detail_screen.dart` to scroll to the bottom when a new reply is appended while the thread is open

## 3. Verification

- [x] 3.1 Add unit test in `packages/core/test/data/repositories/doubt_repository_test.dart` for ascending `watchReplies` and `getDoubtReplies` ordering
- [x] 3.2 Add widget tests in `packages/discussions/test/screens/doubt_detail_screen_test.dart` verifying chronological top-to-bottom reply rendering and scroll-to-bottom on new reply, then run `dart format`, `flutter analyze`, and `flutter test`
