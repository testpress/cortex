# learnlens-data-network Specification

## Purpose
TBD - created by archiving change centralize-learnlens-data-network. Update Purpose after archive.
## Requirements
### Requirement: Centralized LearnLens Session Management
The system SHALL manage LearnLens session tokens in `packages/core` supporting both organization-scoped generic chat and content-scoped lesson contexts.

#### Scenario: Acquiring an organization AI session token
- **WHEN** an organization-wide AI chat operation is initiated without a cached session
- **THEN** the session manager SHALL call the organization session endpoint (`/api/v3/ai-chat/sessions/create/`) and cache the session token.

#### Scenario: Acquiring a content lesson AI session token
- **WHEN** a video lesson AI tutoring operation is initiated
- **THEN** the session manager SHALL call the content session endpoint (`/contents/<id>/ai-sessions/create/`) with the lesson ID and cache the session token.

#### Scenario: In-flight request coalescing
- **WHEN** multiple concurrent calls request a session token simultaneously
- **THEN** the session manager SHALL coalesce them into a single in-flight network call to avoid duplicate session creations.

#### Scenario: User switch token invalidation
- **WHEN** the authenticated user logs out or switches accounts
- **THEN** all cached session tokens SHALL be purged immediately.

#### Scenario: In-flight invalidation on session clear
- **WHEN** a content or organization session is cleared while a session creation request is in-flight
- **THEN** the session manager SHALL abort writing the completed response to cache and throw a `session_cleared` exception.

### Requirement: HTTP 401 Session Renewal & Interceptor
The system SHALL provide an interceptor that attaches the `X-Session-Token` header to outgoing requests and attempts a single token renewal on HTTP 401 responses for managed sessions.

#### Scenario: Transparent 401 retry for managed sessions
- **WHEN** an outgoing AI request using a managed session token receives an HTTP 401 Unauthorized response
- **THEN** the interceptor SHALL force-refresh the session token and retry the original request once with the new token.

#### Scenario: Skip 401 retry on caller-supplied session token
- **WHEN** an outgoing AI request supplies its own explicit session token and receives an HTTP 401 Unauthorized response
- **THEN** the interceptor SHALL NOT attempt to refresh with an organization session and SHALL propagate the 401 error.

#### Scenario: Prevent interceptor retry deadlock
- **WHEN** a retried request encounters an error
- **THEN** the error SHALL propagate cleanly through the interceptor pipeline without deadlocking or blocking subsequent network requests.

### Requirement: Unified LearnLens DTO Models & Exception Normalization
The system SHALL define shared data transfer objects and normalized exception types in `packages/core`.

#### Scenario: Deserializing session and turn payloads
- **WHEN** the LearnLens API returns session, conversation, or chat turn JSON payloads
- **THEN** the system SHALL parse them into strongly typed immutable DTOs with `null` preserved for unlimited usage limit fields (`max_messages_per_conversation`, `max_messages_per_hour`, `max_new_conversations_per_day`) and safe fallbacks for `max_message_characters` (`4000`).

#### Scenario: Normalizing rate limits and quota errors
- **WHEN** the API responds with HTTP 429 or quota exhaustion payloads
- **THEN** the system SHALL wrap the response into a `LearnLensException` preserving status code, error code, message, and retry timestamp.

### Requirement: Idempotent Request Tracking
The system SHALL generate standard RFC 4122 v4 UUIDs for turn requests to ensure idempotent message submission.

#### Scenario: Submitting chat turns with client request ID
- **WHEN** a user message or follow-up is submitted to LearnLens
- **THEN** the client SHALL generate and attach a unique RFC 4122 v4 UUID client request identifier.

### Requirement: Streamed Turn Submission
The system SHALL support submitting chat turns over the LearnLens SSE routes `POST /chats/stream/` and `POST /chats/<chat_id>/messages/stream/` using the same `request_id` and `query` body as the JSON routes, the `X-Session-Token` header, and `Accept: text/event-stream`.

#### Scenario: Streaming a first message
- **WHEN** a first message is submitted with streaming enabled
- **THEN** the client SHALL POST to `/chats/stream/` and emit `accepted`, `delta`, `done`, and `error` events as they arrive.

#### Scenario: Streaming a follow-up message
- **WHEN** a follow-up is submitted for an existing conversation with streaming enabled
- **THEN** the client SHALL POST to `/chats/<chat_id>/messages/stream/` with the same event handling.

#### Scenario: Pre-stream JSON error
- **WHEN** the streaming route responds with a non-success status before streaming starts
- **THEN** the client SHALL read the JSON error body and surface a `LearnLensException` with the same code, message, limit, and retry timestamp normalization as the JSON routes.

#### Scenario: Unexpected JSON success body
- **WHEN** the streaming route responds with HTTP 200 and a JSON content type
- **THEN** the client SHALL parse the body as a turn response and emit it as a `done` event.

### Requirement: Incremental SSE Parsing
The system SHALL parse server-sent events incrementally from the byte stream.

#### Scenario: Fragmented and combined chunks
- **WHEN** a network chunk contains part of an event, several events, or part of a multi-byte UTF-8 character
- **THEN** the parser SHALL buffer bytes and emit each event exactly once with correctly decoded text.

#### Scenario: Keep-alive comments
- **WHEN** the stream contains lines beginning with `:`
- **THEN** the parser SHALL ignore them without emitting an event.

#### Scenario: Malformed event payload
- **WHEN** an event's `data` is not valid JSON
- **THEN** the stream SHALL surface a normalized `LearnLensException` instead of a raw decoding error.

