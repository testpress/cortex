## Why

Profile notification settings reset on restart. Foreground pushes use incomplete category checks, while background pushes displayed by Cortex bypass the settings.

## What Changes

- Save all four preferences on this installation and load them before showing the switches.
- Use the same category policy for foreground and background alerts displayed by Cortex.
- Recognize existing Testpress payloads where their fields identify a category. Define category metadata for senders whose payloads are ambiguous.
- Document the sender dependency for alerts displayed directly by the operating system.

## Capabilities

### Modified Capabilities

- `lms-notifications` covers persistent preferences and category-based suppression.
- `profile-foundation` records persistence in the Profile settings flow.
- `fcm-integration` applies the preference to Cortex-rendered foreground and background alerts.

## Impact

Profile preference storage and the Testpress SDK's FCM handlers change. Full coverage of OS-rendered alerts and events without category metadata requires changes in the Testpress push sender.
