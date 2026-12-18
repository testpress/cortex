## MODIFIED Requirements

### Requirement: Foreground Local Notification Display
The system SHALL display local notification alerts for eligible incoming FCM payloads when the application is running in the foreground, including rich image attachments when provided.

#### Scenario: Receiving a notification in foreground with plain text
- **WHEN** an eligible message payload without an image is received while the application is in the foreground
- **THEN** the system MUST render a standard local notification alert with the message's title and body/description.

#### Scenario: Receiving a notification in foreground with an image
- **WHEN** an eligible message payload with a valid image URL is received while the application is in the foreground
- **THEN** the system MUST download the image and display it as a rich big-picture notification in the notification panel.

#### Scenario: Graceful fallback when image download fails
- **WHEN** an image URL in an eligible notification payload fails to download or times out
- **THEN** the system MUST gracefully fall back to rendering the notification with title and body without suppressing or dropping the notification.

### Requirement: Background Rich Notification Display
The system SHALL support displaying rich big-picture notifications from eligible backend data-only FCM messages when the application is backgrounded or terminated on supported platforms.

#### Scenario: Receiving a background notification with an image
- **WHEN** an eligible background data-only FCM message is received containing an image URL
- **THEN** the background messaging handler MUST download the image to temporary storage and display a rich notification with the image in the system notification panel.

#### Scenario: Receiving a push with a system notification payload
- **WHEN** a background push contains a notification that the operating system can display directly
- **THEN** Cortex MUST skip local display of a duplicate alert.
