## 1. Core API & DataSource Layer

- [x] 1.1 Add `attemptPdf(String attemptId)` returning `/api/v2.5/attempts/$attemptId/pdf/` to `packages/core/lib/network/api_endpoints.dart`
- [x] 1.2 Add `Future<void> triggerAttemptPdf(String attemptId);` to `packages/core/lib/data/sources/data_source.dart`
- [x] 1.3 Implement `triggerAttemptPdf(String attemptId)` in `packages/core/lib/data/sources/http_data_source.dart` using `POST`
- [x] 1.4 Implement `triggerAttemptPdf(String attemptId)` as a no-op in `packages/core/lib/data/sources/mock_data_source.dart`

## 2. Exam Repository Integration

- [x] 2.1 Update `OnlineExamRepository.endExam()` in `packages/exams/lib/repositories/exam_repository.dart` to call `await _dataSource.triggerAttemptPdf(attemptId)` after `endExam()` succeeds, wrapped in a `try/catch` that logs warnings to Sentry without blocking `ExamAttemptStatus.completed`

## 3. Tests & Verification

- [x] 3.1 Add unit tests verifying `OnlineExamRepository.endExam()` calls `triggerAttemptPdf(attemptId)` and still emits `ExamAttemptStatus.completed` if `triggerAttemptPdf` throws
- [x] 3.2 Run `flutter test` and `flutter analyze` on `packages/core` and `packages/exams` to verify all checks pass
