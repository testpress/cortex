# generic-ai-chat-screen Specification

## Purpose
TBD - created by archiving change generic-ai-chat-screen. Update Purpose after archive.
## Requirements
### Requirement: Chat Header Navigation
The system SHALL provide a dedicated header on the chat canvas with back navigation and conversation history access.

#### Scenario: User navigates back
- **WHEN** the user taps the back button in the header
- **THEN** the system navigates back to the previous screen or tab.

#### Scenario: User opens history menu
- **WHEN** the user taps the hamburger menu icon in the header
- **THEN** the system dismisses the keyboard and opens the conversation history drawer.

### Requirement: Empty Canvas State
The system SHALL render a guided empty state when no conversation messages exist.

#### Scenario: Viewing initial chat screen
- **WHEN** the user opens the AI chat screen with no active messages
- **THEN** the system displays a centered "What can I help with?" heading, four suggestion cards (Explain concept, Solve problem, Practice questions, Study tips), and the composer directly below the cards without a new-chat action.

#### Scenario: Choosing a suggestion
- **WHEN** the user taps a suggestion card
- **THEN** the system prefills the composer with that card's starter prompt, places the caret at the end, and focuses the composer without sending a message.

#### Scenario: Keyboard open on a small screen
- **WHEN** the keyboard reduces the available height below the empty state's content height
- **THEN** the empty state SHALL scroll and keep the composer visible above the keyboard.

### Requirement: Message Bubble Layout and Actions
The system SHALL display user messages and assistant responses with formatted timestamps and action controls, rendering user image attachments as standalone cards above the text prompt.

#### Scenario: Rendering user message
- **WHEN** a user message is present in the thread
- **THEN** the system renders a right-aligned bubble no wider than 75% of the chat column, with a tightened top-end corner and a right-aligned timestamp below it.

#### Scenario: Rendering assistant message
- **WHEN** an assistant message is present in the thread
- **THEN** the system renders a left-aligned bordered card no wider than 75% of the chat column, with a tightened top-start corner and rendered Markdown, followed by a copy action and the timestamp on its own line below it.

#### Scenario: Assistant actions are limited to copy
- **WHEN** a completed assistant message is rendered
- **THEN** the system SHALL NOT show thumbs up, thumbs down, read aloud, share, or more actions.

#### Scenario: Rendering user message with image and text
- **WHEN** a user message contains image attachments and text
- **THEN** the screen renders the image preview card on top and a separate text bubble directly below it, without a single enclosing background container around both.

#### Scenario: Rendering user message with only image
- **WHEN** a user message contains image attachments without accompanying text
- **THEN** the screen renders only the standalone image preview card without an empty text bubble.

### Requirement: Inline Send Error Recovery
The system SHALL display an inline retry indicator when sending a message fails, preserving the user message bubble.

#### Scenario: Message send failure
- **WHEN** submitting a user query encounters a transport failure
- **THEN** the user bubble remains visible, and the system displays "Couldn't send message. Tap to retry" in red below the bubble.

### Requirement: Generation Error Recovery
The system SHALL display an actionable error card when AI response generation fails on the service.

#### Scenario: Generation failure response
- **WHEN** AI generation fails for an accepted message
- **THEN** the system renders an "AI Assistant" card containing "Couldn't generate a response. Please try again." and a "Try again" action button below the card.

#### Scenario: Retrying failed generation
- **WHEN** the user triggers retry on a failed assistant generation card
- **THEN** the system retrieves the preceding user prompt and regenerates the response using that prompt.

#### Scenario: Retrying while generation is in flight
- **WHEN** AI response generation is already in flight
- **THEN** the system ignores retry triggers to prevent race conditions and interleaved responses.

### Requirement: Bottom Composer Bar
The system SHALL provide a pill-shaped input bar with a "Message" placeholder and an adaptive circular send button.

#### Scenario: Composer input state
- **WHEN** the user types text into the input field
- **THEN** the up-arrow send button switches from an inactive/muted visual state to an active visual state.

#### Scenario: Composer docked in a conversation
- **WHEN** the thread has messages, is loading, or failed to load
- **THEN** the composer SHALL be docked at the bottom above a divider with a leading circular new-chat action.

#### Scenario: Starting a new chat from the composer
- **WHEN** the user taps the new-chat action next to the composer
- **THEN** the system SHALL reset to a new conversation and show the empty state.

### Requirement: App Lifecycle Resumption Sync
The system SHALL monitor application lifecycle state changes and trigger canonical conversation state synchronization when returning to the foreground.

#### Scenario: App returns to foreground with active chat
- **WHEN** the host application lifecycle changes to `AppLifecycleState.resumed` while `AiScreen` is mounted
- **THEN** the screen SHALL request the controller to refresh the canonical conversation status and messages.

### Requirement: Stopped Generation Message Display
The system SHALL display an assistant response that was stopped with its retained partial text and clear non-error stopped visual indicator.

#### Scenario: Rendering a stopped response
- **WHEN** an assistant message has generation status `stopped`
- **THEN** the system SHALL render the partial answer Markdown and display a subtle "Stopped" label below the card, omitting error cards and retry prompts.

### Requirement: Assistant Message Card State Modeling
The system SHALL model assistant message visual states using an explicit enum status to prevent conflicting state representations.

#### Scenario: Visual status resolution
- **WHEN** an assistant card renders
- **THEN** it SHALL resolve its rendering mode from an explicit `AiAssistantStatus` (completed, generating, failed, stopped).

### Requirement: Access Restriction Notice Display
The system SHALL display a prominent access restriction card when the learner's policy disallows generation.

#### Scenario: Displaying restricted access card
- **WHEN** learner access policy indicates `can_generate == false`
- **THEN** the system SHALL render a dedicated access card with a lock icon, bold title ("AI chat not available"), explanatory text directing them to contact their administrator, and lock the composer.

### Requirement: Attachment Source Selection Popover
The AI chat screen SHALL present a compact anchored popover above the attachment action when tapped, offering camera and gallery sources, and invoke `AppImageCropper` prior to staging.

#### Scenario: Present camera and gallery source options with cropping
- **WHEN** the user taps the composer attachment action
- **THEN** a floating popover is displayed anchored above the attachment button with Gallery on top ("Upload an image") and Camera on the bottom ("Take a photo"), encapsulated in `AiAttachmentPickerSheet`.
- **AND** selecting an image from either source invokes `AppImageCropper` for freeform cropping and rotation.
- **AND** confirming the crop stages the cropped image attachment.
- **AND** cancelling the crop discards the selection without staging.

#### Scenario: Attachment source permission denied or error
- **WHEN** camera or photo library permission is denied when picking an image
- **THEN** the screen SHALL display a localized permission toast informing the user.
- **AND** unexpected failures SHALL be captured to Sentry and surface an error toast.
- **AND** user cancellation SHALL remain silent without toasts.

#### Scenario: Gating attachment action by policy
- **WHEN** the session policy specifies `imageAttachmentsEnabled == false`
- **THEN** the screen SHALL pass `null` for `onAttachImage`, hiding the attachment trigger from the composer.
- **AND** when `imageAttachmentsEnabled == true`, the attachment trigger SHALL be enabled.

### Requirement: Attachment Size Limits and Compression
The AI chat screen SHALL enforce image dimension downscaling (1920x1920 max) and a 5 MB file size cap using cross-platform web-safe APIs (`XFile`).

#### Scenario: Image exceeds file size limit
- **WHEN** a picked and cropped image exceeds 5 MB
- **THEN** the screen SHALL display a localized size exceeded toast (`aiChatAttachmentSizeExceeded`) and discard the attachment without staging.

#### Scenario: Web-safe file reading
- **WHEN** reading cropped image bytes
- **THEN** the screen SHALL use `XFile.readAsBytes()` without importing or relying on `dart:io File`.

### Requirement: Supported Image Format Filtering and MIME Type Derivation
The AI chat screen SHALL validate that picked images (pre-crop) and cropped images match supported formats (`JPEG`, `JPG`, `PNG`, `WebP`), derive the MIME type from the cropped file extension, and reject unsupported formats before opening the cropper.

#### Scenario: Deriving MIME type from cropped image extension
- **WHEN** an image is cropped
- **THEN** the screen SHALL derive the MIME type from the cropped file (`image/jpeg`, `image/png`, or `image/webp`) and pass it to the controller.

#### Scenario: Rejecting unsupported image formats
- **WHEN** a selected image has an unsupported format (e.g. GIF, HEIC, BMP) either before cropping or after cropping
- **THEN** the screen SHALL display a localized toast (`aiChatUnsupportedImageFormat`) and discard the attachment without staging or launching the cropper.

### Requirement: Attachment Loading Feedback and Failure Toast
The AI chat screen SHALL provide visual loading feedback during cropping transitions and surface error toasts when staged attachment uploads fail.

#### Scenario: Visual indicator during image cropping preparation
- **WHEN** the user initiates image attachment selection
- **THEN** the screen SHALL display an `AppLoadingIndicator` overlay while cropping preparation is in progress.

#### Scenario: Toast notification on attachment upload failure
- **WHEN** an attachment upload fails in the generic AI chat state
- **THEN** the screen SHALL display an error toast (`aiComposerAttachmentUploadFailed`) positioned above the bottom navigation bar.

### Requirement: Streamed Answer Scroll Following
The chat SHALL preserve the student's reading position while streamed answers grow.

#### Scenario: Following the newest answer
- **WHEN** streamed text grows and the viewport is less than 96 logical pixels from the bottom
- **THEN** the chat SHALL follow the new text without an animated transition.

#### Scenario: Reading earlier content
- **WHEN** streamed text grows while the student is farther from the bottom
- **THEN** the chat SHALL preserve the scroll position rather than jump to the newest text.

### Requirement: Assistant Generating Indicator
The system SHALL show a generating indicator inside the assistant card while a streamed answer has not yet produced text.

#### Scenario: Waiting for the first delta
- **WHEN** a provisional assistant message exists with no text
- **THEN** the assistant card SHALL render an animated typing indicator with an accessible "Generating response" label instead of an empty card.

#### Scenario: Streaming text in progress
- **WHEN** a provisional assistant message has partial text
- **THEN** the assistant card SHALL render the partial Markdown and hide the copy and timestamp actions until completion.

#### Scenario: Runtime motion and accessible status
- **WHEN** motion preferences or design tokens change while waiting for text
- **THEN** the indicator SHALL stop or resume its ticker accordingly, use design motion and spacing tokens, and expose the generating status once to assistive technology.

### Requirement: Conversation Limit Notice and Composer Locking
The system SHALL block new message input and display a limit notice when the active conversation reaches its message limit or receives a non-timed quota error.

#### Scenario: Per-conversation limit reached in UI
- **WHEN** the active conversation reaches `maxMessagesPerConversation` or receives a non-timed quota error
- **THEN** `AiScreen` SHALL disable the `AiComposer` and render a notice banner instructing the user to start a new chat.

#### Scenario: Starting a new chat clears the conversation limit banner
- **WHEN** the user taps the new-chat action while the conversation limit banner is displayed
- **THEN** `AiScreen` SHALL reset to an empty new chat with the composer enabled and the limit banner cleared.

