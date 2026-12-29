## MODIFIED Requirements

### Requirement: Error Recovery & Idempotent Resubmission
The system SHALL support recovery from send failures, generation failures, and quota exhaustion.

#### Scenario: Send error retry with preserved request ID
- **WHEN** a message submission fails due to a network connection error
- **THEN** the controller SHALL preserve the original `requestId` on the user message and resubmit using the exact same `requestId` upon user retry.

#### Scenario: Generation failure retry
- **WHEN** generation fails and the user taps retry on the assistant failure card
- **THEN** the controller SHALL resubmit the preceding user prompt with a new request ID.

#### Scenario: Quota limit exhaustion handling
- **WHEN** the API returns an HTTP 429 rate limit or quota error with `retry_at`
- **THEN** the controller SHALL surface the retry timestamp (`retry_at`) and disable query submissions until the quota window expires.

#### Scenario: Non-timed quota or conversation limit error handling
- **WHEN** the API returns a quota or conversation limit error without `retry_at`
- **THEN** the controller SHALL surface `quotaError`, mark the conversation limit state as reached, and disable further query submissions for that conversation until the user starts or switches to another chat.

## ADDED Requirements

### Requirement: Per-Conversation Message Limit Enforcement
The controller SHALL enforce `policy.maxMessagesPerConversation` when configured (non-null) on the active conversation.

#### Scenario: Active conversation reaches message limit
- **WHEN** `policy.maxMessagesPerConversation` is non-null and the active conversation's committed user message count reaches that limit
- **THEN** the controller SHALL report the conversation limit as reached and prevent sending or retrying messages in that conversation.

#### Scenario: Unlimited conversation policy
- **WHEN** `policy.maxMessagesPerConversation` is `null`
- **THEN** the controller SHALL NOT impose a client-side per-conversation message limit.

#### Scenario: Resetting conversation limit state on new or switched chat
- **WHEN** the user starts a new chat or selects a different conversation
- **THEN** the controller SHALL clear any previous conversation-limit error state and re-evaluate against the newly active conversation.
