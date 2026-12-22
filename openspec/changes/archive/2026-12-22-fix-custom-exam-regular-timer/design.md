## Architecture & Key Decisions

1. **Timed Regular Mode Custom Exams (`ExamRepository._initializeAttempt`):**
   - `OnlineExamRepository.startCustomExam` accepts `isResume` (default `false`; set `true` only when resuming from History) and invokes `_initializeAttempt` with `isCustomTest: true`, `isResume: isResume`, and `isQuizMode: isQuizMode || attempt.isQuizMode`.
   - When resuming a paused timed custom exam (`isResume && !effectiveQuizMode && exam.pausesTimer`), `_initializeAttempt` calls `startAttempt` (`PATCH /api/v2.3/attempts/<id>/start/`) so the server resets `last_started_time` without subtracting the paused gap (logging a warning and falling back cleanly if the backend rejects custom `startAttempt`).
   - When `effectiveQuizMode` is `false` (Regular mode) and `heartbeatFetched` is `false`, `_initializeAttempt` runs `heartbeatFuture` when `attempt.remainingTime` is null, `<= 0` via `_remainingSecondsOrZero`, or resumed (`isResume`), updates `remainingSeconds`, promotes `effectiveExam.duration` from `updatedAttempt.remainingTime` if `exam.duration` parsed `<= 0` (so `TestHeader` renders the timer), and starts `_startCountdown()` + `_startHeartbeat(...)`.
   - When `effectiveQuizMode` is `true` (Quiz mode), countdown and heartbeat remain disabled.
   - Timeout and zero-duration unlimited heartbeat fallbacks keep `!isCustomTest` so custom exams with missing backend timer data do not auto-submit unexpectedly.

2. **History Mode & Payload Continuity (`CustomExamAttemptDto` & `CustomExamHistoryScreen`):**
   - `CustomExamAttemptDto` parses `exam_mode` (fallback `test_mode`) and maps `toAttemptDto()` using `activeId` (`userExamId ?? id`) and `AttemptDto.attemptTypeRegular` / `AttemptDto.attemptTypeQuiz`.
   - `CustomExamQuestionnaireDto` parses `subjects` (`List<int>`) so Retake preserves subject selections alongside `testMode`.
   - Resume passes `AttemptDto`, `isQuizMode=${item.isQuizMode}`, and `isResume=true`; Review passes `ReviewRoutePayload` using `item.reviewId` (`userExamId ?? examId ?? id`).
