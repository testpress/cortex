## 1. Offline Sync Action & Prescreen Bottom Bar

- [ ] 1.1 Add `bool syncOnly = false` to `OfflineExamActionButton` in `packages/exams/lib/widgets/offline_exam_action_button.dart` so that when `syncOnly` is true only `PENDING_SYNC` and `SYNCING` render the Sync button and all other states return `SizedBox.shrink()`, verified by `flutter test` in `packages/exams/test/widgets/offline_exam_action_button_test.dart`.
- [ ] 1.2 Update `ExamPrescreenBottomBar` in `packages/exams/lib/widgets/exam_prescreen_bottom_bar.dart` so that when `message != null` and `exam != null && !isAssessment`, it renders `OfflineExamActionButton(..., syncOnly: true)` above the blocked message `AppText.label`, verified by `flutter test` in `packages/exams/test/screens/exam_prescreen_test.dart`.

## 2. Verification & Tests

- [ ] 2.1 Add widget tests in `packages/exams/test/widgets/offline_exam_action_button_test.dart` covering `syncOnly: true` for `PENDING_SYNC`, `SYNCING`, `DOWNLOADED`, `IN_PROGRESS`, `SYNCED`, and `null`, and verify all tests in `offline_exam_action_button_test.dart` pass.
- [ ] 2.2 Add widget tests in `packages/exams/test/screens/exam_prescreen_test.dart` covering `ExamPrescreenBottomBar` when max attempts are reached (`!canAttempt`) with and without a `PENDING_SYNC` offline download, and verify `flutter test test/screens/exam_prescreen_test.dart test/widgets/offline_exam_action_button_test.dart` passes in `packages/exams`.
