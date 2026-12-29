## Why

Testpress's `AIChatConfig` represents "No limit" for per-conversation, per-hour, and per-day usage limits as `null` in the session `policy` JSON, but Cortex's `AiChatPolicyDto` currently coerces `null` to `20`/`20`/`10`. Additionally, Cortex only displays quota banners and blocks input when an error includes a `retry_at` timestamp, leaving per-conversation message limits (`max_messages_per_conversation`, which do not reset over time) unhandled in both the controller and screen UI.

## What Changes

- Preserve `null` ("No limit") for `maxMessagesPerConversation`, `maxMessagesPerHour`, and `maxNewConversationsPerDay` in `AiChatPolicyDto` instead of defaulting `null` to `20`/`10`.
- Enforce `maxMessagesPerConversation` (when non-null) proactively in `GenericAiChatNotifier` and handle backend per-conversation / non-timed quota errors even when `retry_at` is `null`.
- Update `AiScreen` to disable the composer and show a localized limit banner (prompting the user to start a new chat) when a conversation reaches its message limit.

## Capabilities

### New Capabilities
<!-- None -->

### Modified Capabilities
- `learnlens-data-network`: Preserve `null` (unlimited) values for `max_messages_per_conversation`, `max_messages_per_hour`, and `max_new_conversations_per_day` in `AiChatPolicyDto`.
- `generic-ai-chat-controller`: Track conversation message limit state against `maxMessagesPerConversation` and surface non-timed quota errors without `retry_at`.
- `generic-ai-chat-screen`: Block composer input and display the quota/conversation-limit banner when a conversation reaches its message limit or receives a non-timed quota error.

## Impact

- Models: `packages/core/lib/data/models/learnlens_dto.dart` (`AiChatPolicyDto`)
- Providers: `packages/core/lib/data/providers/generic_ai_chat_provider.dart` (`GenericAiChatState`, `GenericAiChatNotifier`)
- UI & Localization: `packages/core/lib/screens/ai_screen.dart`, `packages/core/lib/l10n/app_*.arb`
- Tests: `packages/core/test/data/models/learnlens_dto_test.dart`, `packages/core/test/data/providers/generic_ai_chat_provider_test.dart`, `packages/core/test/screens/ai_screen_test.dart`
