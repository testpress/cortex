## 1. Core Models and Mocks

- [x] 1.1 Parse `subjects`, `exam_mode`, and add `isQuizMode` and `toAttemptDto()` in `CustomExamAttemptDto`
- [x] 1.2 Update `MockDataSource` custom exam generation and history mocks with `userExamId`, `examMode`, and Regular mode `remainingTime`

## 2. Exams Timer and History Actions

- [x] 2.1 Enable Regular mode custom exam countdown timer and heartbeat fallback in `OnlineExamRepository._initializeAttempt`
- [x] 2.2 Preserve `examMode` in `CustomExamHistory.renameAttempt` fallback and pass `AttemptDto`, `isQuizMode`, `subjects`, and `ReviewRoutePayload` from `CustomExamHistoryScreen`

## 3. Verification

- [x] 3.1 Add unit tests for `exam_mode` / `subjects` DTO parsing and `ExamRepository` Regular vs Quiz mode timers, then run `dart format`, `flutter analyze`, and `flutter test`
