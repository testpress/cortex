## Context

The app already loads SharedPreferences before the root ProviderScope. The Firebase background callback can run without that scope and requires a fresh storage read. The existing design has four switches with independent defaults.

## Decisions

- Persist each category under its own device-local key in the existing preference store. Serialize switch writes and publish the committed value to Riverpod. Load the same keys in the background handler after reloading the preferences cache.
- Use one category policy for both handlers. Explicit metadata takes precedence. The legacy Testpress post and content routes remain supported. A custom notification with `html_body` is an announcement even when its destination is arbitrary. The backend's default reminder title and known content URL identify legacy live reminders. Ambiguous or customized events need explicit sender metadata.
- Keep classification independent of tap routing and Android channel selection. The same deep link can serve several categories.
- Preserve Firebase initialization in the background handler before applying the notification preferences.
- Check the background preference before downloading the optional image and again just before display so a switch change during setup takes effect.
- Keep the approved Profile screen layout and switch interactions. This change wires its existing state provider.

## Risks / Trade-offs

- The current Testpress FCM sender includes an APNs alert even for custom-data messages. iOS can show that alert directly while the app is backgrounded. Reliable category opt-outs for system-rendered alerts need sender-side filtering with per-device preferences. The mobile handler can filter alerts it renders itself. [Testpress FCM sender](https://github.com/testpress/testpress_python/blob/master/testpress/apps/notifications/fcm.py)
- Legacy live reminders can share a chapter URL with other content. The current backend's default reminder format can be recognized. Customized reminders and achievement events need a stable category from their sender. [Testpress course payload](https://github.com/testpress/testpress_python/blob/master/testpress/apps/courses/models.py)

## Migration Plan

Existing installations pick up the established defaults wherever no saved value exists. The app accepts category metadata when it becomes available. Sender support can be rolled out independently.
