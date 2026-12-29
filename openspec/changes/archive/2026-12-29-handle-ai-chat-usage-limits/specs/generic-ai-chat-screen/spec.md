## ADDED Requirements

### Requirement: Conversation Limit Notice and Composer Locking
The system SHALL block new message input and display a limit notice when the active conversation reaches its message limit or receives a non-timed quota error.

#### Scenario: Per-conversation limit reached in UI
- **WHEN** the active conversation reaches `maxMessagesPerConversation` or receives a non-timed quota error
- **THEN** `AiScreen` SHALL disable the `AiComposer` and render a notice banner instructing the user to start a new chat.

#### Scenario: Starting a new chat clears the conversation limit banner
- **WHEN** the user taps the new-chat action while the conversation limit banner is displayed
- **THEN** `AiScreen` SHALL reset to an empty new chat with the composer enabled and the limit banner cleared.
