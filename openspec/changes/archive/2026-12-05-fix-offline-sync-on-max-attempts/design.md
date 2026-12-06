## Context

See `proposal.md` for motivation. In `ExamPrescreenBottomBar`, when `message != null` (`lesson?.hasEnded == true` or `!canAttempt`), `build()` returns early with a centered `AppText.label(message)` and omits `OfflineExamActionButton`.

## Goals / Non-Goals

**Goals:**
- Surface the offline Sync button in `ExamPrescreenBottomBar` when `download.status` is `PENDING_SYNC` or `SYNCING`, even when `message != null`.
- Keep all other offline actions (`DOWNLOADED`, `IN_PROGRESS`, `SYNCED`, or not downloaded) hidden whenever `message != null`.

**Non-Goals:**
- Changing attempt eligibility logic (`canAttempt`) or backend sync API validation.
- Modifying `OfflineExamsListScreen` (which already renders Sync independently of attempt limits).

## Decisions

1. **Add `syncOnly` mode to `OfflineExamActionButton` (`bool syncOnly = false`)**
   - *Rationale:* `OfflineExamActionButton` already watches `offlineExamDownloadProvider(widget.examId)` and owns `_buildSyncButton` + `_syncExam` toast/loading handling. Adding `syncOnly` lets `ExamPrescreenBottomBar` reuse that exact sync widget and state without duplicating provider watching or sync logic.
   - *Alternative considered:* Watching `offlineExamDownloadProvider` inside `ExamPrescreenBottomBar` directly (which would convert it to a `ConsumerWidget` and duplicate status checks). Rejected to keep `ExamPrescreenBottomBar` stateless and avoid duplication.

2. **Render `OfflineExamActionButton(..., syncOnly: true)` inside `ExamPrescreenBottomBar` when `message != null` and `exam != null && !isAssessment`**
   - *Rationale:* Placing the sync-only action button in a `Column(mainAxisSize: MainAxisSize.min)` above the blocked `AppText.label(message)` makes the Sync button visible when `PENDING_SYNC`/`SYNCING`, and collapses to `SizedBox.shrink()` with zero extra vertical space in all other states.

## Risks / Trade-offs

- [Syncing an expired exam (`lesson?.hasEnded == true`) could fail on the backend] → Keeping `syncOnly` available even when `hasEnded` or `!canAttempt` lets users attempt submission (or have stale rows cleared on permanent 4xx) rather than leaving local attempts stranded silently.
