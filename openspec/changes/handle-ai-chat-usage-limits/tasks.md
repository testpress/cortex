## 1. Policy DTO Updates

- [x] 1.1 Update `AiChatPolicyDto` in `packages/core/lib/data/models/learnlens_dto.dart` so `maxMessagesPerConversation`, `maxMessagesPerHour`, and `maxNewConversationsPerDay` are nullable (`int?`) and default to `null` when omitted or `null` in JSON.
- [x] 1.2 Update `packages/core/test/data/models/learnlens_dto_test.dart` to verify `null` ("No limit") preservation and non-null parsing for `AiChatPolicyDto`.

## 2. Controller & State Enforcement

- [x] 2.1 Update `GenericAiChatState` in `packages/core/lib/data/providers/generic_ai_chat_provider.dart` to track `maxMessagesPerConversation` (when non-null) and non-timed quota errors (`retryAt == null`).
- [x] 2.2 Update `GenericAiChatNotifier` to block `sendMessage` and `retryLastSend` when the conversation limit is reached, surface non-timed quota errors in `_handleSendError`, and clear conversation-limit error state on `startNewChat` and `selectConversation`.
- [x] 2.3 Add unit tests in `packages/core/test/data/providers/generic_ai_chat_provider_test.dart` covering unlimited (`null`) policies, proactive `maxMessagesPerConversation` enforcement, non-timed quota error handling, and reset on new/switched chats.

## 3. UI & Localization

- [x] 3.1 Add localized copy for conversation message limit reached in `packages/core/lib/l10n/` ARB files and regenerate localization files.
- [x] 3.2 Update `AiScreen` in `packages/core/lib/screens/ai_screen.dart` to include the conversation-limit / non-timed quota state in `isInputBlocked` and `noticeBanner`.
- [x] 3.3 Add widget tests in `packages/core/test/screens/ai_screen_test.dart` verifying composer locking, limit notice display, and clearing when starting a new chat.
