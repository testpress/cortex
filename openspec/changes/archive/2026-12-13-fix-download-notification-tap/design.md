## Context

Attachment downloads are executed via `background_downloader` (`DownloadsService` in `packages/core/lib/data/services/downloads_service.dart`) and saved into app-private `ApplicationDocumentsDirectory` (`BaseDirectory.applicationDocuments`) using SHA-256 hashed filenames. Currently, `DownloadsService._initBackgroundDownloader()` sets `tapOpensFile: true` with no `taskNotificationTapCallback`.

Because the files live in app-private sandboxed storage without a `background_downloader` `FileProvider` configuration—and because watermarked PDFs (`pdf_*` tasks) go through a post-download watermarking step—tapping the "Download complete" OS notification fails when external apps try to open the file directly, while tapping in-progress or paused notifications simply foregrounds the app without navigating to `/downloads`. Meanwhile, opening files from `DownloadsScreen` or `AttachmentViewer` via `OpenFilex.open(path)` works reliably.

## Goals / Non-Goals

**Goals:**
- Route all `background_downloader` notification taps (running, paused, completed, and failed) into the in-app `DownloadsScreen` (`/downloads`), selecting the Attachments tab.
- Support notification taps both when the app is already running (foreground/background) and when the app is launched or resumed from a notification tap.
- Keep `packages/core` decoupled from `go_router` / `packages/testpress` navigation by exposing a stream or callback from `DownloadsService`.

**Non-Goals:**
- Moving downloaded attachments to public shared device storage (`Downloads` folder).
- Modifying `OpenFilex` file-opening behavior inside `DownloadsScreen` or `AttachmentViewer`.
- Changing TPStreams video download notification behavior (if any).

## Decisions

1. **Disable `tapOpensFile` and handle taps in Dart via `taskNotificationTapCallback`**
   - *Decision:* Set `tapOpensFile: false` in `DownloadsService._initBackgroundDownloader()` and register `bg.FileDownloader().registerCallbacks(taskNotificationTapCallback: ...)` inside `DownloadsService`.
   - *Rationale:* Gives full control over navigation in Flutter, works uniformly across all download states (running, paused, complete, error) and file types (regular attachments and watermarked PDFs), and lets the user open completed files via the proven `OpenFilex.open` flow inside `DownloadsScreen`.
   - *Alternative considered:* Configuring a custom Android `FileProvider` for `background_downloader`. Rejected because it still wouldn't navigate to `DownloadsScreen` for in-progress/paused/failed notifications, wouldn't handle watermarked PDFs cleanly, and bypasses the app's back stack.

2. **Decoupled tap stream in `DownloadsService` + router listener in `packages/testpress`**
   - *Decision:* `DownloadsService` exposes a broadcast `Stream<({bg.Task task, bg.NotificationType notificationType})>` (or `Stream<bg.NotificationType>`) for notification taps. The app shell / notification coordinator in `packages/testpress` subscribes to this stream (and initializes `downloadsServiceProvider` during authenticated bootstrap) to call `goRouterProvider.go('/downloads?tab=attachments')` (or `push('/downloads', extra: ...)`).
   - *Rationale:* Respects the SDK-first monorepo boundary (`packages/core` has no dependency on `packages/testpress` or `go_router`). Also ensures `DownloadsService` is initialized early enough on authenticated app startup to receive cold-start or background tap callbacks from `background_downloader`.
   - *Alternative considered:* Passing a `GlobalKey<NavigatorState>` into `packages/core`. Rejected to keep `packages/core` free of app-level navigation coupling.

3. **Optional `initialTab` support on `DownloadsScreen`**
   - *Decision:* Add an optional `initialTab` parameter (e.g., `DownloadType? initialTab`) to `DownloadsScreen` and wire `/downloads` in `GlobalRoutes` to read `?tab=attachments` (or `extra`), defaulting to `DownloadType.video` when omitted.
   - *Rationale:* Attachment download notifications come from `background_downloader`, so landing directly on the Attachments tab avoids an extra tap for the user while keeping sidebar navigation to `/downloads` unchanged.

## Risks / Trade-offs

- **[Cold-start timing]** → If a user taps a notification while the app is terminated, `background_downloader` may fire `taskNotificationTapCallback` before `goRouterProvider` is ready or before `DownloadsService` is constructed.
  - *Mitigation:* Buffer the latest pending tap event (or use a `BehaviorSubject` / pending flag) in `DownloadsService` until the router listener in `packages/testpress` subscribes after `BootstrapState.authenticated`.
- **[Unauthenticated state]** → If the user is logged out when tapping a stale notification, `/downloads` should not be opened before login.
  - *Mitigation:* Only dispatch the `/downloads` navigation when `bootstrapProvider == BootstrapState.authenticated` (matching `PushNotificationService` behavior), clearing any stale pending tap on logout.
