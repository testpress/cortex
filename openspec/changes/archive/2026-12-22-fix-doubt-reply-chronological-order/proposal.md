## Why

Doubt thread replies in Cortex currently sort descending (`createdAt DESC`), placing the newest reply at the top and older messages below. Conversations should read naturally top-to-bottom like WhatsApp (oldest message first, new replies appearing underneath old messages above the bottom reply composer), matching the existing `doubt-thread-detail` chronological specification.

## What Changes

- Change `AppDatabase.watchRepliesForDoubt` and `DoubtRepository.getDoubtReplies` from `OrderingTerm.desc(t.createdAt)` to `OrderingTerm.asc(t.createdAt)` so replies always display in chronological order (oldest → newest).
- Keep the doubts list (`watchDoubts`, `watchDoubtsForLesson`) sorted descending (`createdAt DESC`) so newest doubts appear first in the list.
- Scroll `DoubtDetailScreen` to the bottom when a new reply is appended while viewing a thread so newly sent replies are immediately visible above the reply composer.

## Capabilities

### New Capabilities
<!-- None -->

### Modified Capabilities
- `doubt-thread-detail`: Enforce ascending chronological ordering (`createdAt ASC`) for doubt replies in local storage queries and scroll to newly appended replies in `DoubtDetailScreen`.

## Impact

- `packages/core/lib/data/db/app_database.dart` (`watchRepliesForDoubt`)
- `packages/core/lib/data/repositories/doubt_repository.dart` (`getDoubtReplies`)
- `packages/discussions/lib/screens/doubt_detail_screen.dart` (`_DoubtScrollBody`)
- Unit and widget tests in `packages/core/test/` and `packages/discussions/test/`
