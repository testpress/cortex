## MODIFIED Requirements

### Requirement: Detail and Follow-ups Syncing
The `DoubtRepository` SHALL sync doubt details and comment threads by calling the `/api/v3/helpdesk/<pk>/` endpoint, and SHALL provide a single-doubt lookup independent of list filters.
- **Sync Behavior**: When a doubt is retrieved, its details and follow-ups SHALL be fetched from the remote server, and the local `doubts` and `doubt_replies` tables SHALL be updated. Concurrent `syncReplies(doubtId)` calls for the same `doubtId` SHALL share a single in-flight request, and in-flight tracking SHALL be cleared on both completion and error.
- **Single-Doubt Watch**: `DoubtRepository` SHALL expose `watchDoubt(doubtId)` and a `watchDoubt` Riverpod stream provider to observe a doubt record by ID regardless of any active `DoubtTypeFilter`.
- **Detail Provider Fallback**: `doubtDetailProvider(id)` SHALL watch `watchDoubtProvider(id)` and, if the doubt is not yet cached locally (e.g., opened via a cold deep link or beyond synced list pages), SHALL run a one-shot `syncReplies(id)` before resolving or surfacing any error.
- **Source Attribute**: The parser SHALL extract the `source` attribute (e.g. "Bot" or "Human") from the API payload and persist it in the `DoubtRepliesTable` for each reply.

#### Scenario: Opening a doubt detail when list filter excludes its query type
- **GIVEN** the doubts list filter is set to `AI`
- **AND** a `Mentor` doubt exists in the local database (e.g., opened from a lesson or deep link)
- **WHEN** `doubtDetailProvider(id)` resolves for that `Mentor` doubt
- **THEN** the provider SHALL return the doubt instead of throwing a not-found error

#### Scenario: Opening a doubt detail from a cold deep link
- **GIVEN** the local `doubts` table does not contain doubt `id`
- **WHEN** `doubtDetailProvider(id)` is watched alongside `doubtRepliesProvider(id)`
- **THEN** `DoubtRepository` SHALL coalesce concurrent `syncReplies(id)` requests into one network call
- **AND** `doubtDetailProvider(id)` SHALL resolve with the synced `DoubtDto` once the response is persisted

#### Scenario: Syncing an unknown doubt ID fails cleanly
- **GIVEN** the local `doubts` table does not contain doubt `unknown_id`
- **AND** `syncReplies('unknown_id')` throws an error
- **WHEN** `doubtDetailProvider('unknown_id')` is read and later retried
- **THEN** `doubtDetailProvider('unknown_id')` SHALL surface the error and `_inFlightReplySyncs` SHALL be cleared so retries perform a fresh request
