# resume-playback Specification

## Purpose
TBD - created by archiving change resume-playback. Update Purpose after archive.
## Requirements
### Requirement: Fetch and Initialize Video Player Progress
The system SHALL retrieve the last watched position for Video lessons and initialize the player at that position to allow seamless resume playback.

#### Scenario: Opening a video lesson with existing progress
- **WHEN** the user opens a Video lesson that has a non-zero `last_position` from the `attempts_url` API
- **THEN** the video player SHALL initialize and seek to that specific position.

#### Scenario: Opening a non-video lesson
- **WHEN** the user opens a lesson that is NOT a Video type
- **THEN** the system SHALL NOT fetch the `attempts_url` API and SHALL load the lesson normally.

### Requirement: Track Watched Time Ranges
The system SHALL track the intervals of time the user watches during the current session, capturing continuous playback as delta ranges.

#### Scenario: Continuous playback tracking
- **WHEN** the user plays the video
- **THEN** the system SHALL track the start and end positions to form a continuous watched time range.

#### Scenario: Pausing or seeking creates a new range
- **WHEN** the user pauses or seeks the video player
- **THEN** the system SHALL commit the current continuous time range to the delta list and prepare for a new range when playback resumes.

### Requirement: Sync Delta Video Progress
The system SHALL synchronize the user's `last_watch_position` and newly tracked `watched_time_ranges` (delta ranges) to the server targeting the active video attempt session.

#### Scenario: Synchronizing progress to active video attempt
- **WHEN** an active video attempt ID is resolved for the lesson
- **THEN** the system SHALL send `last_position` and `time_ranges` to the `user_videos/{id}/` endpoint.

#### Scenario: Periodic background sync
- **WHEN** the user is actively watching a video and the periodic sync interval triggers
- **THEN** the system SHALL synchronize the delta ranges and clear the local delta list upon success.

#### Scenario: Event-driven sync on pause, seek, or back navigation
- **WHEN** the user pauses, seeks, or navigates away from the video player
- **THEN** the system SHALL synchronize pending progress to the server.

#### Scenario: Fallback synchronization when attempt ID is unavailable
- **WHEN** the active video attempt ID cannot be resolved or playback is offline
- **THEN** the system SHALL fall back to synchronizing progress using the chapter content video update endpoint.

