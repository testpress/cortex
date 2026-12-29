# generic-ai-chat-controller Specification

## Purpose
TBD - created by archiving change wire-generic-ai-chat-ui. Update Purpose after archive.
## Requirements
### Requirement: Live Conversation Lifecycle & Turn Dispatch
The system SHALL manage conversational state in Riverpod, coordinating query dispatch, turn creation, and follow-up messaging with `LearnLensRepository`.

#### Scenario: Starting a new conversation
- **WHEN** the user submits a message with no active conversation ID
- **THEN** the controller SHALL generate a unique RFC 4122 v4 UUID request ID, call `repository.startConversation`, save the returned `chat_id`, and update the conversation title and messages.

#### Scenario: Sending a follow-up in an existing conversation
- **WHEN** the user submits a message while a conversation ID is active
- **THEN** the controller SHALL generate a unique request ID, call `repository.sendFollowUpMessage` targeting the active `chat_id`, and append the assistant turn upon completion.

#### Scenario: Optimistic message rendering
- **WHEN** the user initiates a message send
- **THEN** the controller SHALL immediately append the user message to the UI message list in an `isSending: true` state before the network call completes.

### Requirement: In-Flight Status Polling
The system SHALL poll the backend conversation status whenever a submitted turn returns in a `processing` state.

#### Scenario: Poll until completion
- **WHEN** an initial or follow-up response returns with `generation.status == 'processing'`
- **THEN** the controller SHALL periodically poll `repository.getConversationStatus(chatId)` until the status transitions to `completed` and load the reconciled assistant message.

#### Scenario: Handle terminal generation failure
- **WHEN** a polled generation transitions to status `failed`
- **THEN** the controller SHALL halt polling, update the turn to a failure state, and display the returned error message.

#### Scenario: Cancel polling on controller disposal
- **WHEN** the chat controller or screen is disposed while polling is active
- **THEN** all polling timers SHALL be cancelled immediately.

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

### Requirement: Canonical State Synchronization
The system SHALL synchronize conversation state with LearnLens to refresh generation status and message history without duplicate turn creation.

#### Scenario: Sync canonical state on resume
- **WHEN** canonical synchronization is requested for an active conversation
- **THEN** the controller SHALL fetch conversation status and message history, update the in-memory message list, and resume status polling if generation is still processing.

#### Scenario: Preserve uncommitted and failed local messages during resume sync
- **WHEN** canonical synchronization completes while local messages with send errors exist
- **THEN** the controller SHALL deduplicate local messages against server messages by `requestId` and append any uncommitted failed messages so that the user retains the ability to retry.

### Requirement: AI Chat Policy Capabilities
The system SHALL parse and expose learner-level access policy capabilities from the backend session.

#### Scenario: Policy exposes generation permission
- **WHEN** the session policy is parsed
- **THEN** `AiChatPolicyDto` SHALL expose `canGenerate` reflecting whether the student is authorized to send queries.

#### Scenario: Mid-session access revocation during send
- **WHEN** a message submission fails with a 403 or student restricted error
- **THEN** the controller SHALL set `hasAccessDenied: true` to surface the access restriction notice and lock the composer.

#### Scenario: Policy re-evaluation on resume
- **WHEN** canonical synchronization runs on application resume
- **THEN** the controller SHALL re-evaluate `policy.canGenerate` and map 403 response errors to `hasAccessDenied: true`.

### Requirement: Conversation Deletion Management
The controller SHALL coordinate with `LearnLensRepository` to delete conversations and reconcile in-memory state.

#### Scenario: Successfully delete conversation
- **WHEN** `deleteConversation(chatId)` is called
- **THEN** the controller SHALL invoke `repository.deleteConversation(chatId)` and remove the conversation from `state.conversations`.

#### Scenario: Deleting active conversation resets canvas
- **WHEN** the deleted conversation matches `state.activeConversationId`
- **THEN** the controller SHALL reset `activeConversationId` to null, clear loaded messages, and reset the state to a clean new chat.

#### Scenario: Deleting inactive conversation preserves active canvas
- **WHEN** the deleted conversation does not match `state.activeConversationId`
- **THEN** the controller SHALL remove the item from history while leaving the currently active conversation and messages intact.

#### Scenario: In-flight generation conflict handling
- **WHEN** conversation deletion is attempted while an AI response is actively generating for that conversation
- **THEN** the system SHALL reject the deletion attempt and prevent data inconsistencies.

#### Scenario: In-flight deletion concurrency guard
- **WHEN** `deleteConversation` is called while another deletion is already in-flight (`isDeletingConversation == true`)
- **THEN** the controller SHALL immediately return `false` without making redundant network calls.

### Requirement: Attachment State Tracking and Submission
The controller SHALL maintain staged attachment state, upload progress, and pass attachment IDs when dispatching conversation turns.

#### Scenario: Dispatching turn with attachment IDs
- **WHEN** sending turn in a new or existing conversation with staged attachments
- **THEN** controller SHALL include the uploaded `attachment_ids` in `startConversation` or `sendFollowUpMessage` payload.

#### Scenario: Gating staging by policy
- **WHEN** `stageAttachment` is invoked while policy specifies `imageAttachmentsEnabled == false`
- **THEN** the controller SHALL ignore the staging request.

### Requirement: Attachment Deletion and Cleanup Logging
The controller SHALL attempt to delete staged attachments from the server when removed or cleared, logging any deletion failure without breaking local state.

#### Scenario: Failed attachment deletion on remove
- **WHEN** `removeAttachment` or `clearStagedAttachments` fails to delete an attachment on the server
- **THEN** the failure SHALL be logged and the local staged state SHALL still be updated cleanly.

#### Scenario: Clean up in-flight attachment upload cancelled before completion
- **WHEN** an attachment upload completes after `clearStagedAttachments` or `removeAttachment` has removed the item from staged state
- **THEN** the controller SHALL immediately delete the uploaded attachment from the server and log any deletion failure.

### Requirement: Guard Message Send on Upload and Ready State
The controller SHALL block sending messages when any attachment is actively uploading or in an error state, and SHALL only submit attachments with valid server IDs.

#### Scenario: Blocking send while uploading or in error
- **WHEN** `sendMessage` is invoked while any staged attachment has `isUploading == true` or `hasError == true`
- **THEN** the controller SHALL return early without dispatching a network turn.

#### Scenario: Submitting only ready attachments
- **WHEN** all staged attachments are ready (`isUploading == false`, `hasError == false`, and `attachmentId != null`)
- **THEN** only valid `attachmentId` strings SHALL be passed to the turn submission and attached to the message.

### Requirement: Upload Content Type Header
The controller SHALL construct `MultipartFile` using `DioMediaType.parse(mimeType)` so image uploads carry their explicit content type header instead of generic binary stream.

#### Scenario: Setting explicit content type on multipart file
- **WHEN** staging an attachment with a given `mimeType`
- **THEN** the uploaded `MultipartFile` SHALL include `contentType` parsed from the specified `mimeType`.

### Requirement: Attachment Upload Retry
The controller SHALL allow retrying failed staged attachment uploads using stored local bytes and MIME type.

#### Scenario: Retrying failed staged attachment upload
- **WHEN** `retryAttachment` is invoked for a staged attachment with `hasError == true`
- **THEN** the controller SHALL reset the attachment state to `isUploading == true` and `hasError == false`, re-attempt the upload with stored bytes and MIME type, and update the attachment ID upon success.
- **AND** concurrent retry calls while `isUploading == true` SHALL be ignored.

#### Scenario: Retrying failed message with attachments
- **WHEN** `retryLastSend` or `retryGeneration` is invoked for a message containing attachments (including image-only messages)
- **THEN** the controller SHALL preserve and re-dispatch the existing attachments with the request.

### Requirement: Conversation Renaming Lifecycle Management
The system SHALL support renaming an existing conversation via `LearnLensRepository.renameConversation` and requesting inline rename when opening history.

#### Scenario: Successful conversation rename
- **WHEN** `renameConversation(chatId, newTitle)` is invoked with a valid non-empty trimmed title up to 80 characters
- **THEN** the system SHALL update `isRenamingConversation: true`, dispatch `PATCH /chats/{chat_id}/` via the repository, update the title in `conversationHistory` and `currentTitle` (if active), and reset `isRenamingConversation: false`.

#### Scenario: Short-circuiting unchanged conversation title
- **WHEN** `renameConversation(chatId, newTitle)` is called with a sanitized title identical to the existing title in `conversationHistory`
- **THEN** the system SHALL return `true` immediately without making a network request.

#### Scenario: Rejecting invalid or empty titles
- **WHEN** `renameConversation` is called with an empty title or title exceeding 80 characters
- **THEN** the system SHALL return `false` without making a network call.

#### Scenario: Guarding against renaming during in-flight generation
- **WHEN** `renameConversation` is called for a conversation that currently has an active AI generation in progress
- **THEN** the system SHALL reject the operation, return `false`, and not call the repository.

### Requirement: Progressive Streamed Turn Lifecycle
The system SHALL stream assistant answers progressively on Android and iOS while keeping the JSON turn path on Web.

#### Scenario: Immediate user message and provisional assistant message
- **WHEN** the user submits a message with streaming enabled
- **THEN** the user message SHALL appear immediately in a sending state, and on `accepted` the controller SHALL save `chat_id`, title, and `user_message_id` and insert a provisional assistant message in a streaming state.

#### Scenario: Appending deltas
- **WHEN** `delta` events arrive
- **THEN** the controller SHALL append each `text` piece to the provisional assistant message in arrival order.

#### Scenario: Completion replaces provisional text
- **WHEN** a `done` event arrives with status `completed`
- **THEN** the controller SHALL replace the provisional text with `done.answer`, assign the persisted assistant message ID, update the title, and clear the generating state without duplicating content.

#### Scenario: Completion with generation failure
- **WHEN** a `done` event arrives with status `failed`
- **THEN** the controller SHALL discard the provisional text, show the generation failure card with `error_message`, and keep the user's message visible.

#### Scenario: Completion still processing
- **WHEN** a `done` event arrives with status `processing`
- **THEN** the controller SHALL start conversation status polling and reconcile messages from history on completion.

#### Scenario: Web keeps JSON behavior
- **WHEN** the app runs on Web
- **THEN** the controller SHALL use the existing JSON turn routes and behavior without change.

### Requirement: Streamed Failure Recovery
The system SHALL recover uncertain streamed submissions without creating duplicate messages or new request IDs.

#### Scenario: Error event or disconnect with known conversation
- **WHEN** the stream emits `error`, ends without `done`, or fails with a timeout or connection error after `chat_id` is known
- **THEN** the controller SHALL read conversation status and reconcile from message history, show the failure card on `failed`, or start polling on `processing`.

#### Scenario: Uncertain outcome without a conversation ID
- **WHEN** the stream fails before `chat_id` is known or the recovery read fails
- **THEN** the controller SHALL mark the user message as a send error, preserve its original `request_id`, and NOT automatically resubmit.

#### Scenario: Retry keeps the original route
- **WHEN** the user retries an uncertain first-message submission after its `chat_id` was learned
- **THEN** the controller SHALL replay with the same `request_id` on the first-message route rather than the follow-up route.

#### Scenario: Pre-stream rejection
- **WHEN** the streaming route rejects the request before streaming starts (401, 409, 422, 429)
- **THEN** the controller SHALL apply the existing send-error and quota handling without exposing raw exceptions.

### Requirement: Stream Isolation Across Conversations
The system SHALL ensure streamed events cannot modify a conversation other than the one that started them.

#### Scenario: Switching conversation mid-stream
- **WHEN** the user selects another conversation or starts a new chat while a stream is active
- **THEN** subsequent events from the old stream SHALL be ignored and SHALL NOT alter the new conversation state.

#### Scenario: Duplicate submission guard
- **WHEN** a stream is active for the current conversation
- **THEN** further submissions SHALL be ignored until the stream completes or fails.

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

