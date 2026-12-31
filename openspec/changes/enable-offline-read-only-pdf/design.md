# Design: Offline PDF Reading in Read-Only Mode

## Context
Legacy `testpress/android-sdk` (`DocumentViewerFragment` + `PDFDownloadManager` + `FileEncryptAndDecryptUtil`) hides the public download action when `allow_download == false`, but automatically caches an obfuscated copy (first 1024 bytes reversed) in app-private storage keyed by content path hash so the student can re-open and read the PDF offline inside the protected viewer.

In Cortex:
- `AppPdfViewer` renders via `pdfrx` (`PdfViewer.uri`, `PdfViewer.file`, and `PdfViewer.data`).
- `FileDownloader` already manages `StorageType.internalCache` (`getApplicationSupportDirectory()`) and plain `Dio` downloads (`requireAuth: false`, required for pre-signed S3/CloudFront URLs).
- `AppResetUseCase.execute()` clears downloaded media and database tables on logout.
- See [ADR 0011](../../../packages/core/docs/decisions/0011-read-only-pdf-binary-cache.md) for why this binary cache intentionally sits outside the Drift/Repository layer.

## Architecture Decisions
1. **`ReadOnlyPdfCacheService` (`packages/core/lib/data/services/read_only_pdf_cache_service.dart`)**:
   - Deterministic key: SHA-256 of `"$lessonId|${uri.scheme}://${uri.host}${uri.path}"` (falls back to `"$lessonId|$url"` if unparseable). Stripping query parameters ensures CloudFront signature rotations match the cached file both online and offline.
   - **In-place prefix obfuscation (not a security boundary):** `reversePrefixInPlace` reverses the first `min(1024, bytes.length)` bytes in place, matching Android's `FileEncryptAndDecryptUtil` without allocating a duplicate copy in memory. This is obfuscation only to prevent external apps from treating the file as a plain PDF — it is **not** cryptographic encryption or a security boundary.
   - **Reads, online freshness (`maxAge`), and size-bounded eviction (`maxCacheBytes`):**
     - Reads the cached file first; if present, non-empty, and within `maxAge` (7 days default), returns de-obfuscated `Uint8List` with zero network calls.
     - If missing, empty/corrupt, or older than `maxAge` while online, checks `hasInternetConnection()`, downloads to a temporary file via `FileDownloader.downloadToPath(..., requireAuth: false)` (deduplicating concurrent in-flight requests per key), persists atomically via in-place prefix reversal (`*.tmp` rename), and evicts expired/oldest entries whenever total cache size exceeds `maxCacheBytes` (`200 MB` default).
     - If an entry is older than `maxAge` while offline (or if a refresh download fails), falls back to the cached copy so offline reading stays available.
   - If disk persistence fails after a successful download, restores the in-place prefix, logs to `SentryService`, and still returns the downloaded bytes so viewing is not blocked.
   - `clearAll()` deletes `ApplicationSupportDirectory/readonly_pdfs/`, wired into `AppResetUseCase.purgeDownloads()` inside a `finally` block so Read-Only PDFs are always wiped on logout even if `purgeAllDownloads()` throws.

2. **`AppPdfViewer.readOnly` (`packages/core/lib/widgets/app_pdf_viewer.dart`)**:
   - Adds `AppPdfViewer.readOnly({required String url, required String readOnlyLessonId, onProgressChanged})`.
   - `_load()` calls `ReadOnlyPdfCacheService.getOrFetchPdfBytes(...)` without invoking `hasInternetConnection()` directly, stores `_memoryBytes` for the active request, and releases it via `_clearMemoryBytes()` on `_resetViewer()`, `_handleError()`, `_prepareState()`, and `dispose()`.
   - `_setupViewer()` renders `PdfViewer.data(_memoryBytes!, sourceName: 'readonly_${widget.readOnlyLessonId}', ...)` using the exact same `PdfViewerParams` (watermark, scroll pill, password prompt, bounded raster cache).
   - `isSameResource` checks `readOnlyLessonId` equality alongside scheme/host/path comparison so signed URL refreshes do not reload the viewer.

3. **`PdfLessonViewer` (`packages/courses/lib/widgets/lesson_detail/pdf_lesson_viewer.dart`)**:
   - Keeps `AppPdfViewer.file` when an explicit download exists in `watchDownloadItemProvider(lesson.id)`.
   - Uses `AppPdfViewer.readOnly` when `!widget.lesson.allowDownload` and `contentUrl` is non-empty.
   - Keeps `AppPdfViewer.network` when `widget.lesson.allowDownload` is `true` and not yet downloaded.
