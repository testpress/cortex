## Architecture & Key Decisions

1. **Timed Regular Mode Custom Exams (`ExamRepository._initializeAttempt`):**
   - `OnlineExamRepository.startCustomExam` invokes `_initializeAttempt` with `isCustomTest: true` and `isQuizMode: isQuizMode || attempt.isQuizMode`.
   - When `effectiveQuizMode` is `false` (Regular mode), `_initializeAttempt` runs `heartbeatFuture` when `attempt.remainingTime` is null, `'00:00:00'`, or resumed (`isResume`), updates `remainingSeconds`, promotes `effectiveExam.duration` from `updatedAttempt.remainingTime` if `exam.duration` had parsed `<= 0` (so `TestHeader` renders the timer), and starts `_startCountdown()` + `_startHeartbeat(...)`.
   - When `effectiveQuizMode` is `true` (Quiz mode), countdown and heartbeat remain disabled.
   - Timeout and zero-duration unlimited heartbeat fallbacks keep `!isCustomTest` so custom exams with missing backend timer data do not auto-submit unexpectedly.

2. **History Mode & Payload Continuity (`CustomExamAttemptDto` & `CustomExamHistoryScreen`):**
   - `CustomExamAttemptDto` parses `exam_mode` (fallback `test_mode`) and maps `toAttemptDto()` using `userExamId ?? id` and `attemptType: isQuizMode ? 1 : 0`.
   - `CustomExamQuestionnaireDto` parses `subjects` (`List<int>`) so Retake preserves subject selections alongside `testMode`.
   - Resume passes `AttemptDto` and `isQuizMode=${item.isQuizMode}`; Review passes `ReviewRoutePayload` using `(item.userExamId ?? item.examId ?? item.id)`.
