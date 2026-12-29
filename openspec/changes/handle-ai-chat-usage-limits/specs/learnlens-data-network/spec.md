## MODIFIED Requirements

### Requirement: Unified LearnLens DTO Models & Exception Normalization
The system SHALL define shared data transfer objects and normalized exception types in `packages/core`.

#### Scenario: Deserializing session and turn payloads
- **WHEN** the LearnLens API returns session, conversation, or chat turn JSON payloads
- **THEN** the system SHALL parse them into strongly typed immutable DTOs with `null` preserved for unlimited usage limit fields (`max_messages_per_conversation`, `max_messages_per_hour`, `max_new_conversations_per_day`) and safe fallbacks for `max_message_characters` (`4000`).

#### Scenario: Normalizing rate limits and quota errors
- **WHEN** the API responds with HTTP 429 or quota exhaustion payloads
- **THEN** the system SHALL wrap the response into a `LearnLensException` preserving status code, error code, message, and retry timestamp.
