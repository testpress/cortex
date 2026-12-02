## Why

Students taking tests through the mobile app (Cortex) do not receive review PDFs via email after submitting, whereas students taking the same tests on Web do. Web triggers `POST /api/v2.5/attempts/{id}/pdf/` after ending an attempt, while Cortex only calls `/end/`. Until the backend centralizes PDF email dispatch inside `UserExam.end()`, Cortex needs to trigger `/api/v2.5/attempts/{id}/pdf/` upon online exam submission so students receive their review PDFs immediately.

## What Changes

- Add an `attemptPdf` endpoint helper (`/api/v2.5/attempts/$attemptId/pdf/`) in `ApiEndpoints`.
- Add `triggerAttemptPdf(String attemptId)` to `DataSource`, `HttpDataSource` (using `POST`), and `MockDataSource`.
- Update `OnlineExamRepository.endExam()` to call `triggerAttemptPdf(attemptId)` after `endExam()` completes, catching and logging any errors as warnings so exam submission never fails if PDF generation is disabled or unavailable.

## Capabilities

### New Capabilities
- None.

### Modified Capabilities
- `exam-lifecycle-operations`: Add a requirement for `DataSource` and `OnlineExamRepository` to trigger attempt review PDF generation/emailing on online exam completion without blocking submission on failure.

## Impact

- `packages/core/lib/network/api_endpoints.dart`
- `packages/core/lib/data/sources/data_source.dart`
- `packages/core/lib/data/sources/http_data_source.dart`
- `packages/core/lib/data/sources/mock_data_source.dart`
- `packages/exams/lib/repositories/exam_repository.dart`
- Mock/test implementations of `DataSource` and `OnlineExamRepository` unit tests
