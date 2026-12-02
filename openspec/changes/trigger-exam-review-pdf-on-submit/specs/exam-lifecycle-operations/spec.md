## ADDED Requirements

### Requirement: Post-Submit Attempt Review PDF Trigger
The `DataSource` interface and its implementations (`HttpDataSource`, `MockDataSource`) SHALL provide `triggerAttemptPdf(String attemptId)` to invoke `POST /api/v2.5/attempts/{attemptId}/pdf/`, and `OnlineExamRepository.endExam()` SHALL call `triggerAttemptPdf(attemptId)` after `endExam()` succeeds without failing exam completion if the PDF trigger throws.

#### Scenario: Online exam submission triggers attempt PDF endpoint
- **WHEN** `OnlineExamRepository.endExam()` successfully concludes an exam attempt with `attemptId`
- **THEN** `DataSource.triggerAttemptPdf(attemptId)` SHALL be called with the underlying attempt ID (`activeId`) before emitting `ExamAttemptStatus.completed`

#### Scenario: PDF trigger failure does not block exam completion
- **WHEN** `OnlineExamRepository.endExam()` concludes an exam attempt and `DataSource.triggerAttemptPdf(attemptId)` throws an exception
- **THEN** the error SHALL be captured as a warning and `OnlineExamRepository` SHALL still emit `ExamAttemptStatus.completed` with the finalized attempt
