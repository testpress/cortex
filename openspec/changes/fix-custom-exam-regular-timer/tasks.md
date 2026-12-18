## 1. Core Models and Mocks

- [x] 1.1 Parse `subjects`, `exam_mode`, and add `effectiveExamMode` (inferring `'regular'` if `remaining_time > 0`, else `'quiz'`), `activeId`, `reviewId`, `isQuizMode`, `toAttemptDto()`, `ExamDto.copyWith`, and `AttemptDto` type constants
- [x] 1.2 Update `MockDataSource` custom exam generation and history mocks with `userExamId`, `examMode`, Regular mode `remainingTime`, and `AttemptDto` type constants

## 2. Exams Timer and History Actions

- [x] 2.1 Enable Regular mode custom exam countdown timer and heartbeat fallback in `OnlineExamRepository._initializeAttempt` using `ExamDto.copyWith`, shared `TimeFormatter.parseDuration` (`MM:SS` and `HH:MM:SS` support), and preserve non-custom heartbeat gating
- [x] 2.2 Preserve `examMode` in `CustomExamHistory.renameAttempt` fallback, extract a shared custom exam player route helper, and pass `AttemptDto`, `isQuizMode`, `subjects`, and `ReviewRoutePayload` from `CustomExamHistoryScreen`

## 3. Verification

- [x] 3.1 Add unit and widget tests for `exam_mode` / legacy `remaining_time` inference / `ExamDto.copyWith`, `ExamRepository` Regular (`HH:MM:SS`, `MM:SS`, `00:00:00`, and non-custom unlimited exam), Quiz, and `ReviewAnalyticsScreen` with empty `questions` and `attemptStates`, then run `dart format`, `flutter analyze`, and `flutter test`
