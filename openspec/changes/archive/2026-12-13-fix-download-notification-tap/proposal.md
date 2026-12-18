## Why

Tapping a completed attachment download notification currently triggers `background_downloader`'s native `tapOpensFile: true` handler, which fails to open app-private `ApplicationDocumentsDirectory` files in external viewers (showing errors like "Can't open file" or "Download failed"), while tapping an in-progress/paused notification does not navigate to the Downloads screen. Routing all download notification taps to the in-app **Downloads** screen provides a consistent, reliable experience across all download states and file types.

## What Changes

- Disable `tapOpensFile` in `DownloadsService` (`background_downloader` notification configuration) so the OS notification does not attempt to launch external viewers directly against sandboxed files.
- Register a `taskNotificationTapCallback` on `background_downloader` in `DownloadsService` that emits a notification-tap event (or invokes a registered navigation callback).
- Wire the app router / bootstrap layer in `packages/testpress` to listen for download notification taps and navigate to `/downloads` (`DownloadsScreen`), defaulting to the **Attachments** tab when appropriate (including when the app is brought to the foreground or launched from a terminated state).

## Capabilities

### New Capabilities
- `download-notification-navigation`: Defines the behavior for handling user taps on background download notifications (in-progress, paused, completed, and failed) by routing to the in-app Downloads screen.

### Modified Capabilities
<!-- None: existing attachment-downloads requirements remain unchanged; this adds notification-tap navigation behavior. -->

## Impact

- `packages/core/lib/data/services/downloads_service.dart` — set `tapOpensFile: false`, register `taskNotificationTapCallback`, and expose a stream/callback for notification taps.
- `packages/courses/lib/screens/downloads_screen.dart` — optionally accept an initial tab query/parameter (e.g., `initialTab`) so tapping an attachment download notification lands directly on the Attachments tab.
- `packages/testpress/lib/navigation/routes/global_routes.dart` & app initialization (`packages/testpress`) — connect download notification tap events to `goRouterProvider` (`/downloads`) and handle cold-start/pending navigation if needed.
