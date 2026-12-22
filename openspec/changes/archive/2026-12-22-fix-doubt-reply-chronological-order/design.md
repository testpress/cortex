## Context

In `DoubtDetailScreen`, `_DoubtHeaderCard` renders at the top, followed by `_RepliesList`, with `_DoubtReplyComposer` pinned at the bottom. Although `openspec/specs/doubt-thread-detail/spec.md` specifies a chronological reply thread, `AppDatabase.watchRepliesForDoubt` and `DoubtRepository.getDoubtReplies` both sorted Drift rows with `OrderingTerm.desc(t.createdAt)`.

## Decisions

1. **Sort replies ascending in the data layer (`createdAt ASC, id ASC`)**
   - Updating a shared query helper on `AppDatabase` (`OrderingTerm.asc(t.createdAt)`, `OrderingTerm.asc(t.id)`) used by both `watchRepliesForDoubt` and `getRepliesForDoubt` / `DoubtRepository.getDoubtReplies` ensures cached reads and live Drift streams emit oldest → newest replies deterministically even on timestamp ties.
   - `watchDoubts` and `watchDoubtsForLesson` remain descending (`createdAt DESC`) so the doubts list continues showing the latest doubt at the top.

2. **Gate scroll-to-bottom on user intent or bottom proximity**
   - Coordinate reply submission and keyboard dismissal settle callbacks directly onto `_DoubtScrollBodyState` via a `GlobalKey` (avoiding parent `setState` rebuilds on `AnimatedPadding.onEnd`).
   - Background updates only scroll when already near the bottom, while user submissions mark `_pendingSelfReplyScroll` before `submit()`, keep it active across both immediate and post-return Drift stream emits until `repliesGrew` arrives, and bound its lifetime via next post-submit data emit + short expiry timer (plus failure/manual drag cleanup) so deduped or no-op syncs never leave the flag stale. Re-settles after `AnimatedPadding` finishes keyboard dismissal (using `MotionPreferences.duration` and `design.motion.easeOut`).
