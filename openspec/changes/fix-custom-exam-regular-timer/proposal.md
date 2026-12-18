## Why

Backend PR `testpress_python#13465` now sets and returns `remaining_time` for Regular mode custom exams and returns `exam_mode` (`"quiz"` / `"regular"`) in custom test history. However, Cortex currently skips countdown timers and heartbeats for all custom exams (`effectiveQuizMode || isCustomTest`), does not parse `exam_mode` or questionnaire `subjects` in `CustomExamAttemptDto`, and omits `AttemptDto` / `isQuizMode` / `ReviewRoutePayload` when resuming, retaking, or reviewing from History.

## What Changes

- Parse `exam_mode` (`"quiz"` / `"regular"`) and questionnaire `subjects` in `CustomExamAttemptDto` / `CustomExamQuestionnaireDto`, and add `isQuizMode` and `toAttemptDto()`.
- Enable countdown timer and heartbeat syncing in `ExamRepository._initializeAttempt` for timed (`!effectiveQuizMode`) custom exams, including refreshing `remaining_time` and `exam.duration` when resumed with `'00:00:00'` or null.
- Update `CustomExamHistoryScreen` **Resume**, **Retake**, and **Review** actions to pass `AttemptDto` (`userExamId ?? id`), `isQuizMode` (`item.isQuizMode`), `subjects` + `testMode`, and `ReviewRoutePayload`.
- Preserve `examMode` on `CustomExamHistory.renameAttempt` and update `MockDataSource` custom exam mocks with `examMode`, `userExamId`, and `remainingTime` in Regular mode.

## Capabilities

### Modified Capabilities
- `custom-exam`: Support countdown timer and heartbeat updates for timed Regular mode custom exams.
- `custom-exam-history`: Parse `exam_mode` and `subjects`, and preserve mode and attempt payloads on Resume, Retake, and Review.

## Impact

- `packages/core`: `CustomExamAttemptDto`, `MockDataSource`, and `custom_exam_attempt_dto_test.dart`.
- `packages/exams`: `ExamRepository`, `CustomExamHistory`, `CustomExamHistoryScreen`, and `exam_repository_custom_timer_test.dart`.
