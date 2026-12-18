## 1. Data Layer (Core)

- [x] 1.1 Extract shared `AppDatabase._repliesForDoubtQuery` sorting by `OrderingTerm.asc(t.createdAt)` and `OrderingTerm.asc(t.id)` for `watchRepliesForDoubt` and `getRepliesForDoubt`
- [x] 1.2 Reuse `AppDatabase.getRepliesForDoubt` in `DoubtRepository.getDoubtReplies` in `packages/core/lib/data/repositories/doubt_repository.dart`

## 2. UI Layer (Discussions)

- [x] 2.1 Update `_DoubtScrollBodyState` and `_DoubtDetailScreenState` in `packages/discussions/lib/screens/doubt_detail_screen.dart` using `GlobalKey` callbacks (no parent `setState` rebuilds on `onEnd`), gating background auto-scroll on proximity to bottom, bounding `_pendingSelfReplyScroll` by next post-submit data emit and short expiry timer (plus failure/drag cleanup), documenting the concurrent third-party reply race, re-settling after `AnimatedPadding` completes, and using `MotionPreferences` / `design.motion` on `AnimatedPadding`

## 3. Verification

- [x] 3.1 Add unit tests in `packages/core/test/data/repositories/doubt_repository_test.dart` for ascending `watchReplies` and `getDoubtReplies` ordering including equal `createdAt` tie-breakers
- [x] 3.2 Update widget tests in `packages/discussions/test/screens/doubt_detail_screen_test.dart` asserting `offset == position.maxScrollExtent`, viewport visibility of the newest reply, preserved offset when scrolled up during stream updates, and scroll-to-bottom on composer submission (immediate, delayed, deduped same-count, and expired no-op sync) / keyboard resize, without executing tests locally per restriction
