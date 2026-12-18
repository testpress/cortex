## MODIFIED Requirements

### Requirement: Chronological Reply Thread
The system SHALL display all replies in ascending chronological order (oldest first, newest at the bottom above the reply composer), clearly distinguishing mentor replies with a "Mentor" badge and the mentor's avatar.
- **AI Bot Identification**: If a reply has a `source` of "Bot" (or equivalent AI source), the system SHALL override the author's display name to "AI Bot Response".
- **Bot Mentor Badge**: If a reply has a `source` of "Bot" AND `isMentor` is true, the system SHALL display a "Bot" badge instead of the standard "Mentor" badge.

#### Scenario: Viewing multiple replies in a doubt thread
- **WHEN** a doubt has multiple replies created at different timestamps
- **THEN** older replies appear higher in the thread and newer replies appear below them above the reply composer

#### Scenario: Sending a new reply
- **WHEN** the user submits a new reply while viewing a doubt thread
- **THEN** the new reply appends below existing replies and the thread scrolls to the bottom to reveal it even if the user had scrolled up or the keyboard is dismissing

#### Scenario: Receiving a reply while scrolled up
- **WHEN** new replies arrive via stream update while the user is scrolled up reading earlier messages (not near the bottom)
- **THEN** the thread stays at the user's current scroll position without jumping to the bottom; when already near the bottom, it scrolls to reveal the new reply
