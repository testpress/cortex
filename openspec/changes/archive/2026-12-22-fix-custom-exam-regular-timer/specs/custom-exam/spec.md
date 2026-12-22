## MODIFIED Requirements

### Requirement: Custom Exam Timed Regular Mode Timer
When taking or resuming a custom exam in Regular (timed) mode (`effectiveQuizMode == false`), the system SHALL display the remaining countdown timer and sync periodic heartbeats when `remaining_time` is positive.

#### Scenario: Starting or resuming Regular mode custom exam with positive remaining_time
- **WHEN** a learner starts or resumes a Regular mode custom exam whose `AttemptDto.remainingTime` is positive (e.g. `"00:10:00"`)
- **THEN** `OnlineExamRepository` emits `inProgress` state with `isQuizMode: false`, positive `remainingSeconds`, and starts countdown and heartbeat updates

#### Scenario: Resuming Regular mode custom exam with zero or null remaining_time
- **WHEN** a Regular mode custom exam is opened with `remainingTime` null or `"00:00:00"` and `sendHeartbeat` returns a positive `remaining_time`
- **THEN** `OnlineExamRepository` updates `remainingSeconds` and `exam.duration` from the heartbeat response and starts the countdown timer

#### Scenario: Starting or resuming Quiz mode custom exam
- **WHEN** a learner starts or resumes a Quiz mode custom exam (`effectiveQuizMode == true`)
- **THEN** countdown timer and heartbeat updates remain disabled
