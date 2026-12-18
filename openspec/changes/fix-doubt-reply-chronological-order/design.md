## Context

In `DoubtDetailScreen`, `_DoubtHeaderCard` renders at the top, followed by `_RepliesList`, with `_DoubtReplyComposer` pinned at the bottom. Although `openspec/specs/doubt-thread-detail/spec.md` specifies a chronological reply thread, `AppDatabase.watchRepliesForDoubt` and `DoubtRepository.getDoubtReplies` both sorted Drift rows with `OrderingTerm.desc(t.createdAt)`.

## Decisions

1. **Sort replies ascending in the data layer (`createdAt ASC`)**
   - Updating `OrderingTerm.asc(t.createdAt)` in both `AppDatabase.watchRepliesForDoubt` and `DoubtRepository.getDoubtReplies` ensures cached reads and live Drift streams emit oldest → newest replies consistently.
   - `watchDoubts` and `watchDoubtsForLesson` remain descending (`createdAt DESC`) so the doubts list continues showing the latest doubt at the top.

2. **Scroll to bottom when a reply is added**
   - Inside `_DoubtScrollBodyState`, listen to `doubtRepliesProvider(widget.doubtId)` and animate `_scrollController` to `maxScrollExtent` when the reply count grows after initial load (`prevCount != null && nextCount > prevCount`), keeping newly sent messages visible right above the bottom composer.
