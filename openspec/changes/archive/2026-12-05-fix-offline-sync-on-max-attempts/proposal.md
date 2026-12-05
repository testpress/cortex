## Why

When an exam reaches its maximum attempt limit (or is otherwise blocked on the prescreen), `ExamPrescreenBottomBar` returns early with only the blocked message and omits `OfflineExamActionButton`. As a result, a user who has a completed offline exam waiting to be synced (`PENDING_SYNC` or `SYNCING`) loses access to the Sync button on the exam prescreen.

## What Changes

- Keep the offline Sync action visible on the exam prescreen when an offline download is in `PENDING_SYNC` or `SYNCING` status, even if further exam attempts are blocked (e.g., max attempts reached).
- Keep Download, Start Offline, and Resume Offline actions hidden whenever attempts are blocked.

## Capabilities

### New Capabilities

### Modified Capabilities
- `exam-prescreen-ui`: Ensure pending offline exam sync remains available in the prescreen bottom bar when new attempts are blocked.

## Impact

- `packages/exams/lib/widgets/offline_exam_action_button.dart`
- `packages/exams/lib/widgets/exam_prescreen_bottom_bar.dart`
- `packages/exams/test/widgets/offline_exam_action_button_test.dart`
- `packages/exams/test/screens/exam_prescreen_test.dart`
