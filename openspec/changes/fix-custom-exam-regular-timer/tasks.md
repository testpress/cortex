## 1. Core Models and Mocks

- [x] 1.1 Parse `subjects`, `exam_mode`, and add `effectiveExamMode` (`'quiz'` default), `activeId`, `reviewId`, `isQuizMode`, `toAttemptDto()`, `ExamDto.copyWith`, and `AttemptDto` type constants
- [x] 1.2 Update `MockDataSource` custom exam generation and history mocks with `userExamId`, `examMode`, and Regular mode `remainingTime`

## 2. Exams Timer and History Actions

- [x] 2.1 Enable Regular mode custom exam countdown timer and heartbeat fallback in `OnlineExamRepository._initializeAttempt` using `ExamDto.copyWith` and `_parseDuration`
- [x] 2.2 Preserve `examMode` in `CustomExamHistory.renameAttempt` fallback and pass `AttemptDto`, `isQuizMode`, `subjects`, and `ReviewRoutePayload` from `CustomExamHistoryScreen`

## 3. Verification

- [x] 3.1 Add unit tests for `exam_mode` / `subjects` / `ExamDto.copyWith` and `ExamRepository` Regular, Quiz, and zero-remainingTime custom timers, then run `dart format`, `flutter analyze`, and `flutter test`
