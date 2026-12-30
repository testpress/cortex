# Design: Offline PDF Reading in Read-Only Mode

## Context
Legacy `testpress/android-sdk` (`DocumentViewerFragment` + `PDFDownloadManager` + `FileEncryptAndDecryptUtil`) hides the public download action when `allow_download == false`, but automatically caches an obfuscated copy (first 1024 bytes reversed) in app-private storage keyed by content path hash so the student can re-open and read the PDF offline inside the protected viewer.

In Cortex:
- `AppPdfViewer` renders via `pdfrx` (`PdfViewer.uri`, `PdfViewer.file`, and `PdfViewer.data`).
- `FileDownloader` already manages `StorageType.internalCache` (`getApplicationSupportDirectory()`) and plain `Dio` downloads (`requireAuth: false`, required for pre-signed S3/CloudFront URLs).
- `AppResetUseCase.execute()` clears downloaded media and database tables on logout.

## Architecture Decisions
1. **`ReadOnlyPdfCacheService` (`packages/core/lib/data/services/read_only_pdf_cache_service.dart`)**:
   - Deterministic key: SHA-256 of `"$lessonId|${uri.scheme}://${uri.host}${uri.path}"` (falls back to `"$lessonId|$url"` if unparseable). Stripping query parameters ensures CloudFront signature rotations match the cached file both online and offline.
   - Symmetric obfuscation (`transformPrefixBytes`): reverses the first `min(1024, bytes.length)` bytes, matching Android's `FileEncryptAndDecryptUtil`.
   - Reads cached file first; if present and non-empty, returns de-obfuscated `Uint8List` without checking network connectivity.
   - If missing or empty/corrupt, checks `hasInternetConnection()`, downloads to a temporary file via `FileDownloader.downloadToPath(..., requireAuth: false)` (deduplicating concurrent in-flight requests per key), writes the obfuscated cache file atomically (`*.tmp` rename), deletes the temp file, and returns `Uint8List`.
   - If disk persistence fails after a successful download, logs to `SentryService` and still returns the downloaded bytes so viewing is not blocked.
   - `clearAll()` deletes `ApplicationSupportDirectory/readonly_pdfs/`, wired into `AppResetUseCase.purgeDownloads()`.

2. **`AppPdfViewer.readOnly` (`packages/core/lib/widgets/app_pdf_viewer.dart`)**:
   - Adds `AppPdfViewer.readOnly({required String url, required String readOnlyLessonId, onProgressChanged})`.
   - `_load()` calls `ReadOnlyPdfCacheService.getOrFetchPdfBytes(...)` and stores `_memoryBytes` for the active request, clearing it on `_resetViewer()` and `dispose()`.
   - `_setupViewer()` renders `PdfViewer.data(_memoryBytes!, sourceName: 'readonly_${widget.readOnlyLessonId}', ...)` using the exact same `PdfViewerParams` (watermark, scroll pill, password prompt, bounded raster cache).
   - `isSameResource` checks `readOnlyLessonId` equality alongside scheme/host/path comparison so signed URL refreshes do not reload the viewer.

3. **`PdfLessonViewer` (`packages/courses/lib/widgets/lesson_detail/pdf_lesson_viewer.dart`)**:
   - Keeps `AppPdfViewer.file` when an explicit download exists in `watchDownloadItemProvider(lesson.id)`.
   - Uses `AppPdfViewer.readOnly` when `!widget.lesson.allowDownload` and `contentUrl` is non-empty.
   - Keeps `AppPdfViewer.network` when `widget.lesson.allowDownload` is `true` and not yet downloaded.
