## Context

When a student completes an online exam in Cortex (`OnlineExamRepository.endExam`), the repository concludes the attempt via `PUT /api/v2.3/content_attempts/{contentAttemptId}/end/` (for course-linked exams) or `PUT /api/v2.2/attempts/{attemptId}/end/` (for standalone/custom exams). Unlike Web, which follows `/end/` with `POST /api/v2.5/attempts/{attemptId}/pdf/` to queue `send_review_pdf_email`, Cortex currently stops after `/end/`. Until the backend centralizes PDF email dispatch inside `UserExam.end()`, Cortex needs to issue the `/pdf/` call after `endExam()` completes.

## Goals / Non-Goals

**Goals:**
- Trigger `POST /api/v2.5/attempts/{attemptId}/pdf/` after an online exam attempt is successfully ended in `OnlineExamRepository.endExam()`.
- Keep exam submission resilient: any error from the `/pdf/` call (e.g., `allow_pdf` disabled on the exam, network blip, 4xx/5xx) MUST NOT fail the exam submission or block transition to `ExamAttemptStatus.completed`.
- Keep the `DataSource` contract clean by adding `triggerAttemptPdf(String attemptId)` to `DataSource`, `HttpDataSource`, and `MockDataSource`.

**Non-Goals:**
- Parsing or gating on `allow_pdf` in `ExamDto` (the backend enforces exam PDF settings on `/api/v2.5/attempts/{id}/pdf/`).
- Triggering `/pdf/` for offline exam sync (`OfflineExamSyncService`), which submits asynchronously via `submit-offline-exam-answers` and receives `202 Accepted` without a synchronous attempt ID.
- Duplicating or replacing the backend's planned deduplication in `UserExam.end()`.

## Decisions

1. **Fire-and-Forget via `unawaited(...)` with `.catchError(...)` in `OnlineExamRepository.endExam()`**
   - **Decision:** Call `unawaited(_dataSource.triggerAttemptPdf(attemptId).catchError(...))` right after `_dataSource.endExam(...)` succeeds and before emitting `ExamAttemptStatus.completed`, capturing any exception to Sentry with `AppErrorLevel.warning`.
   - **Rationale:** `endExam()` is user-facing—a slow `/pdf/` endpoint must not delay transitioning to `ExamAttemptStatus.completed` and the result screen. Because `_dataSource` (`Dio`) and `_sentryService` are app-level singletons, the HTTP request completes independently of screen/provider disposal, and `.catchError` guarantees errors (such as 400/403 when `allow_pdf` is off) are logged without blocking completion.
   - **Alternative considered:** `await _dataSource.triggerAttemptPdf(attemptId)` inside `try/catch` or with a short timeout. Rejected because awaiting adds latency to the user-facing submit flow.

2. **Use `attempt.activeId` (`attemptId`) for `/pdf/`**
   - **Decision:** Always pass `attemptId` (`_currentState.attempt!.activeId!.toString()`), which resolves to `userExamId ?? id`, rather than `contentAttemptId`.
   - **Rationale:** `/api/v2.5/attempts/{id}/pdf/` operates on the `UserExam` / `Attempt` resource, not `ChapterContentAttempt`.

3. **HTTP method `POST` in `HttpDataSource.triggerAttemptPdf`**
   - **Decision:** Use `_dio.post(ApiEndpoints.attemptPdf(attemptId))` via `performNetworkRequest` with `fromJson: (_) => null`.
   - **Rationale:** Matches Web's `POST /api/v2.5/attempts/{id}/pdf/` trigger for `send_review_pdf_email`.

## Risks / Trade-offs

- **Duplicate email once backend fix lands** → Mitigated by the backend ticket explicitly deduplicating `/pdf/` calls when `UserExam.end()` already queued the email. Once backend deduplication is live, this client call can remain safely or be removed in a future cleanup.
- **Extra latency (~100–300ms) on submit** → Acceptable trade-off to ensure the PDF email request completes before navigation; errors are non-fatal.
