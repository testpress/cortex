# exam-lifecycle-operations Specification

## Purpose
TBD - created by archiving change exam-api-contract. Update Purpose after archive.
## Requirements
### Requirement: Exam Action Operations
The `DataSource` interface and its implementations (`HttpDataSource`, `MockDataSource`) SHALL support retrieving attempts and initiating/ending sections.

#### Scenario: Start and End Section Lifecycle
- **WHEN** `startSection` is called with a section ID or URL
- **WHEN** `endSection` is called with a section ID or URL
- **THEN** the API returns the updated section/attempt payload successfully

### Requirement: Heartbeat and Countdown Lifecycle Cleanup
The exam repository and player SHALL stop and cancel all periodic background timers, including the heartbeat timer and countdown timer, when the exam session is reset, exited, or disposed.

#### Scenario: Cancel timers on session reset
- **WHEN** the exam session is reset or repository is disposed
- **THEN** the heartbeat timer and countdown timer SHALL be cancelled and stopped immediately.

### Requirement: Post-Submit Attempt Review PDF Trigger
The `DataSource` interface and its implementations (`HttpDataSource`, `MockDataSource`) SHALL provide `triggerAttemptPdf(String attemptId)` to invoke `POST /api/v2.5/attempts/{attemptId}/pdf/`, and `OnlineExamRepository.endExam()` SHALL call `triggerAttemptPdf(attemptId)` after `endExam()` succeeds without failing exam completion if the PDF trigger throws.

#### Scenario: Online exam submission triggers attempt PDF endpoint
- **WHEN** `OnlineExamRepository.endExam()` successfully concludes an exam attempt with `attemptId`
- **THEN** `DataSource.triggerAttemptPdf(attemptId)` SHALL be called with the underlying attempt ID (`activeId`) before emitting `ExamAttemptStatus.completed`

#### Scenario: PDF trigger failure does not block exam completion
- **WHEN** `OnlineExamRepository.endExam()` concludes an exam attempt and `DataSource.triggerAttemptPdf(attemptId)` throws an exception
- **THEN** the error SHALL be captured as a warning and `OnlineExamRepository` SHALL still emit `ExamAttemptStatus.completed` with the finalized attempt

