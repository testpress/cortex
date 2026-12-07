## 1. Core Download Notification Handling

- [x] 1.1 Update `DownloadsService._initBackgroundDownloader` in `packages/core/lib/data/services/downloads_service.dart` to set `tapOpensFile: false`.
- [x] 1.2 Register `bg.FileDownloader().registerCallbacks(taskNotificationTapCallback: ...)` in `DownloadsService`, buffering any pending tap event on cold start and exposing a stream + `consumePendingNotificationTap()` method for the app shell.

## 2. Downloads Screen & Routing

- [x] 2.1 Add an optional `initialTab` parameter (`DownloadType?`) to `DownloadsScreen` in `packages/courses/lib/screens/downloads_screen.dart` so it defaults to `DownloadType.video` when omitted or `DownloadType.attachment` when specified.
- [x] 2.2 Update the `/downloads` `GoRoute` in `packages/testpress/lib/navigation/routes/global_routes.dart` to pass `initialTab: DownloadType.attachment` when `?tab=attachments` is present.

## 3. App Shell Wiring

- [x] 3.1 Wire a listener in `packages/testpress` (on authenticated bootstrap) that initializes `downloadsServiceProvider`, consumes any buffered notification tap, and listens to the tap stream to navigate to `/downloads?tab=attachments` via `goRouterProvider`.

## 4. Verification

- [x] 4.1 Add unit/widget tests covering `DownloadsService` notification tap callback buffering/emission and `DownloadsScreen(initialTab: DownloadType.attachment)`.
- [x] 4.2 Run `flutter test` on the affected packages (`packages/core`, `packages/courses`, `packages/testpress`) and verify all tests pass.
