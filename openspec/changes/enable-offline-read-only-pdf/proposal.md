## Why

In the legacy Testpress Android app (`DocumentViewerFragment` + `PDFDownloadManager` + `FileEncryptAndDecryptUtil`), PDFs in Read-Only Mode (`allow_download == false`) have no public export/download button, yet opening a PDF once online caches an encrypted copy in app-private storage so students can still read it offline inside the protected viewer.

In Cortex today, `make-pdf-viewing-ephemeral` removed all internal PDF caching, and explicit PDF downloads (`pdf-downloads`) are gated on `allowDownload == true`. As a result, students cannot read Read-Only PDFs offline even after viewing them online.

## What Changes

- **Add `ReadOnlyPdfCacheService` (`packages/core`)**:
  - Store Read-Only PDFs (`allowDownload == false`) inside `getApplicationSupportDirectory()/readonly_pdfs/` (`StorageType.internalCache`), isolated from public storage and excluded from `DownloadsScreen` / `downloadsTable`.
  - Obfuscate cached bytes on disk using the legacy app's 1024-byte prefix reversal (`FileEncryptAndDecryptUtil` parity), decrypting in memory only during viewing (never writing an unencrypted PDF file to temp disk).
  - Key cache files by SHA-256 of `lessonId` + canonical URL (`scheme://host/path`, stripping CloudFront signed query params) so expired/refreshed signed URLs still resolve the offline cache.
  - Purge cached Read-Only PDFs on logout via `AppResetUseCase`.
- **Extend `AppPdfViewer` (`packages/core`)**:
  - Add `AppPdfViewer.readOnly(url:, readOnlyLessonId:)` which loads decrypted bytes via `ReadOnlyPdfCacheService` (without failing on `hasInternetConnection()` when already cached offline) and renders them via `pdfrx`'s `PdfViewer.data(...)` with existing watermark, scroll thumb, password prompt, and memory bounds.
- **Wire `PdfLessonViewer` (`packages/courses`)**:
  - When a PDF lesson is not explicitly downloaded (`!isDownloaded`) and `allowDownload == false` (Read-Only Mode), render `AppPdfViewer.readOnly(...)`.

## Capabilities

### Modified Capabilities
- `lesson-pdf-playback`: Enable app-private encrypted caching and offline in-memory rendering for Read-Only Mode PDFs (`allowDownload == false`), matching legacy app behavior while retaining `make-pdf-viewing-ephemeral` streaming for un-downloaded `allowDownload == true` PDFs.
