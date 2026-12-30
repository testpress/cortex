## 1. Core Read-Only PDF Cache & Viewer (`packages/core`)

- [x] 1.1 Create `ReadOnlyPdfCacheService` and `readOnlyPdfCacheServiceProvider` in `packages/core/lib/data/services/read_only_pdf_cache_service.dart` (canonical URL cache key, 1024-byte prefix reversal obfuscation, atomic internal storage in `ApplicationSupportDirectory/readonly_pdfs/`, in-flight deduplication, and `clearAll()`).
- [x] 1.2 Export `ReadOnlyPdfCacheService` from `packages/core/lib/core.dart` and `packages/core/lib/data/data.dart`, and invoke `clearAll()` inside `AppResetUseCase.purgeDownloads()`.
- [x] 1.3 Add `AppPdfViewer.readOnly` constructor and `PdfViewer.data` rendering path in `packages/core/lib/widgets/app_pdf_viewer.dart`.

## 2. Courses Integration (`packages/courses`)

- [x] 2.1 Update `PdfLessonViewer` in `packages/courses/lib/widgets/lesson_detail/pdf_lesson_viewer.dart` to render `AppPdfViewer.readOnly` when `!widget.lesson.allowDownload` and `contentUrl` is non-empty.

## 3. Tests & Verification

- [x] 3.1 Add unit tests for `ReadOnlyPdfCacheService` (obfuscation round-trip, canonical cache key stripping query params, offline cache hit, offline cache miss `noInternet`, online fetch + persist, corrupt cache recovery, `clearAll` on reset) and `AppPdfViewer.isSameResource` read-only resource checks.
- [x] 3.2 Add widget tests in `packages/courses/test/widgets/lesson_detail/pdf_lesson_viewer_test.dart` verifying `allowDownload == false` renders `AppPdfViewer.readOnly` while `allowDownload == true` uses `AppPdfViewer.network` (or `AppPdfViewer.file` when downloaded).
- [x] 3.3 Address PR review fixes: `try/finally` logout cleanup in `AppResetUseCase`, in-place prefix obfuscation, `maxCacheBytes` + `maxAge` cache eviction/refresh, `_cacheRoot()` and `_clearMemoryBytes()` helpers, debug cleanup logs, ADR 0011, and viewer-level offline unit/widget tests (`app_reset_use_case_test.dart`, `app_pdf_viewer_test.dart`).
- [ ] 3.4 Run `dart format`, `flutter analyze`, and `flutter test` across `packages/core` and `packages/courses`.
