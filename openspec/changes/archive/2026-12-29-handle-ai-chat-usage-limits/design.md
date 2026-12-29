## Context

Testpress's `AIChatConfig` stores usage limits (`max_messages_per_conversation`, `max_messages_per_hour`, `max_new_conversations_per_day`) as nullable integers where `null` means "No limit" (Unlimited). Testpress forwards this `policy` payload to LearnLens when minting a session and returns it to Cortex.

Currently in Cortex:
- `AiChatPolicyDto` defaults `null` values for those three fields to `20`, `20`, and `10`.
- `GenericAiChatState.hasActiveRateLimit` only evaluates to `true` when `retryAt != null` and `DateTime.now().toUtc().isBefore(retryAt!)`.
- `AiScreen` only renders the quota notice banner when `hasActiveRateLimit` is `true`.

When a conversation reaches `max_messages_per_conversation`, it does not reset on a timer, so LearnLens may reject further messages without a `retry_at` timestamp, and Cortex does not proactively block the composer or display a conversation-limit notice.

## Goals / Non-Goals

**Goals:**
- Preserve `null` ("No limit") for `maxMessagesPerConversation`, `maxMessagesPerHour`, and `maxNewConversationsPerDay` in `AiChatPolicyDto`.
- Enforce `maxMessagesPerConversation` proactively in `GenericAiChatNotifier` when non-null, and surface non-timed quota errors (`retryAt == null`) in `GenericAiChatState`.
- Disable the composer and display a clear limit banner in `AiScreen` when a conversation reaches its message limit or receives a non-timed quota error.

**Non-Goals:**
- Counting `maxMessagesPerHour` or `maxNewConversationsPerDay` locally on the client (LearnLens enforces rolling-hour and institute-local-day counters across sessions/devices and returns HTTP 429 with `retry_at`).
- Adding a live character counter to `AiComposer` (character length is already validated in `LearnLensRepository._validateTurn`).

## Decisions

1. **Make limit fields `int?` with `null` default in `AiChatPolicyDto`**
   - *Choice*: Change `maxMessagesPerConversation`, `maxMessagesPerHour`, and `maxNewConversationsPerDay` to `int?` with `null` defaults; keep `maxMessageCharacters` as `int` defaulting to `4000` (matching Testpress's `effective_max_message_characters`).
   - *Alternative*: Sentinel values like `-1` or `0`. Rejected because `null` directly matches the backend JSON contract (`None` in Django).

2. **Derive per-conversation limit proactively from user messages + policy, plus a non-timed quota flag**
   - *Choice*: Count non-error user messages in the active conversation (`messages.where((m) => m.isUser && !m.hasSendError).length`) against `policy.maxMessagesPerConversation` when non-null, and add a `hasConversationLimitError` (or non-timed `quotaError` display) flag for backend quota errors without `retryAt`. Clear the error state on `startNewChat()` and `selectConversation()`.
   - *Rationale*: Counting user messages matches Testpress's definition ("Maximum user messages per conversation"), while keeping the reactive error flag ensures backend rejections are still surfaced even if local state was out of sync (e.g. after resuming).

3. **Reuse `_AiNoticeCard` in `AiScreen` for conversation limit**
   - *Choice*: Show `_AiNoticeCard` above the docked composer and include the conversation-limit state in `isInputBlocked`, prompting the user to start a new chat (using the existing new-chat button next to the composer).

## Risks / Trade-offs

- **[Risk] Existing unit tests or callers expect non-null `int` on `AiChatPolicyDto`** → Update `learnlens_dto_test.dart` and check all callers of `maxMessagesPerConversation`, `maxMessagesPerHour`, and `maxNewConversationsPerDay` across `packages/`.
- **[Risk] User-message count includes an in-flight sending message** → Exclude failed send-error messages (`!m.hasSendError`) so a failed network send does not permanently lock the user out of retrying.
