# generic-ai-chat-history Specification

## Purpose
TBD - created by archiving change wire-generic-ai-chat-ui. Update Purpose after archive.
## Requirements
### Requirement: Conversation History Retrieval & Pagination
The system SHALL display the student's previous AI chat conversations and support infinite cursor-based pagination.

#### Scenario: Loading initial conversation list
- **WHEN** the user opens the conversation history drawer or sheet
- **THEN** the system SHALL call `repository.listConversations(limit: 20)` and display previous chats ordered by most recent activity.

#### Scenario: Paginating conversation history
- **WHEN** the user scrolls to the bottom of the history list and a `next_cursor` exists
- **THEN** the system SHALL fetch the next page of conversations using the cursor and append them to the list.

### Requirement: Conversation Switching & Canvas Reset
The system SHALL allow switching between previous conversations and starting a new chat.

#### Scenario: Selecting a previous conversation
- **WHEN** the user taps an existing conversation from the history list
- **THEN** the system SHALL set `currentChatId` to the selected conversation, fetch its message history via `repository.getMessages(chatId)`, and render the loaded messages ordered oldest to newest.

#### Scenario: Starting a new conversation from history
- **WHEN** the user taps the "New Chat" button in the history sheet or header
- **THEN** the system SHALL reset `currentChatId` to null, clear the message canvas, and present a clean empty conversation canvas.

### Requirement: Conversation Deletion Action and Confirmation
The history drawer SHALL provide a confirmation-gated delete action on conversation items.

#### Scenario: Display options action
- **WHEN** conversation history items are rendered in the history drawer
- **THEN** each item SHALL display an accessible options button (3 dots) with at least 48×48dp touch target.

#### Scenario: Opening conversation actions
- **WHEN** the user taps the options action on a conversation item
- **THEN** the system SHALL display an anchored contextual options menu positioned adjacent to the options button offering conversation options including deletion.

#### Scenario: Non-overlapping interactive semantics
- **WHEN** conversation history items are rendered with delete actions
- **THEN** the open-chat interaction and semantics SHALL be scoped to the title/timestamp area, preventing nested button semantics with the delete button.

#### Scenario: Confirming conversation deletion
- **WHEN** the user taps the delete action on a conversation item
- **THEN** the system SHALL display a confirmation dialog prompting the user with the conversation title and a destructive confirm action before dispatching the deletion.

#### Scenario: Deletion attempted during active generation
- **WHEN** the user taps the delete action on a conversation while a response is actively generating for it
- **THEN** the system SHALL immediately display a warning toast without prompting for confirmation.

#### Scenario: Cancelling conversation deletion
- **WHEN** the user cancels the confirmation dialog
- **THEN** the conversation SHALL remain in the history list without making any network call.

#### Scenario: Successful deletion updates drawer
- **WHEN** deletion completes successfully
- **THEN** the conversation item SHALL be removed from the history list.

### Requirement: Inline Conversation Renaming in History Drawer
The history drawer SHALL provide an inline rename flow on conversation items triggered from the options menu or on drawer opening.

#### Scenario: Opening rename action from options menu
- **WHEN** the user taps "Rename" in the anchored options menu of a conversation item
- **THEN** the system SHALL replace the conversation title display with an inline `EditableText` input focused on the existing title.

#### Scenario: Opening history drawer with target conversation in rename mode
- **WHEN** the history drawer is opened with a target conversation ID requested for rename (e.g. from the active chat header rename action)
- **THEN** the system SHALL immediately initialize that target conversation item in inline rename mode with its title focused and pre-selected, without requiring the user to tap rename again in the drawer.

#### Scenario: Accessible inline text input semantics
- **WHEN** the inline rename input is displayed
- **THEN** it SHALL provide an accessible semantic label for screen readers and apply design tokens from context for primary cursor and selection colors.

#### Scenario: Submitting inline rename
- **WHEN** the user submits the new title via keyboard Done or focus blur
- **THEN** the system SHALL sanitize the text and call the controller to rename the conversation, updating the displayed title upon success.

#### Scenario: Cancelling inline rename
- **WHEN** the user presses Escape or clears the title
- **THEN** the system SHALL revert the inline editing state without submitting.

#### Scenario: In-flight generation protection
- **WHEN** the user taps "Rename" for a conversation whose response is currently generating
- **THEN** the system SHALL disallow entering rename mode and display a warning toast message.

### Requirement: History Drawer Presentation
The system SHALL present conversation history as a start-side drawer over the dimmed chat screen.

#### Scenario: Opening the drawer
- **WHEN** the user opens conversation history
- **THEN** the system SHALL show a drawer with a "Chat History" title, a close button, a full-width "New Chat" button, and a divided list where each row shows the conversation title and its relative last-activity time.

#### Scenario: Dismissing the drawer
- **WHEN** the user taps the close button, taps the dimmed area outside the drawer, or uses system back
- **THEN** the system SHALL close the drawer and leave the current conversation unchanged.

#### Scenario: History rows omit unavailable metadata
- **WHEN** a conversation row is rendered
- **THEN** the system SHALL NOT show a subject chip or a message preview.

#### Scenario: Reduced motion
- **WHEN** the user has reduced motion enabled
- **THEN** the drawer SHALL appear and disappear without slide or fade animation.

