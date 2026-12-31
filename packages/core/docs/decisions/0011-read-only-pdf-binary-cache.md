# ADR 0011: Read-Only PDF Binary Cache Outside Drift/Repository

## Context
Read-Only Mode PDF lessons (`allowDownload == false`) must remain readable offline after a student's initial online view without exposing a user-facing download button, without inserting `DownloadsTable` records in Drift, and without storing raw `.pdf` files where external tools can open them.

Cortex's standard 3-layer data pipeline (`DataSource -> Repository -> Drift -> @riverpod`) is designed for structured JSON models and relational queries, whereas Read-Only PDFs are variable-size binary payloads fetched directly from pre-signed CDN URLs whose query-string tokens rotate on subsequent API responses.

## Decision
- **Dedicated binary cache service in `packages/core`:** `ReadOnlyPdfCacheService` (`packages/core/lib/data/services/read_only_pdf_cache_service.dart`) stores obfuscated binary blobs under `ApplicationSupportDirectory/readonly_pdfs/` keyed by `SHA-256(lessonId|scheme://host/path)`, ignoring signed query parameters.
- **Explicit trade-off (bypassing Repository/Drift):** Storing binary PDF payloads as files on disk avoids SQLite/Drift BLOB bloat and fits `FileDownloader.downloadToPath`, while keeping `AppPdfViewer.readOnly` decoupled from `packages/courses` repositories. Eviction (bounded total cache size and online `maxAge` refresh) and logout cleanup (`AppResetUseCase.purgeDownloads()` via `finally`) remain self-contained in `packages/core`.
- **Obfuscation boundary:** Reversing the first 1024 bytes in place (`reversePrefixInPlace`) mirrors legacy `FileEncryptAndDecryptUtil` solely to deter casual external file opening. **It is obfuscation only — not cryptographic encryption and not a security boundary** against a rooted/compromised device. Viewing still relies on runtime user watermarks (`WatermarkOverlay`), screenshot blocking, and prompt deletion on logout.

## Consequences
- **Benefit:** Read-Only PDFs load identically online and offline across refreshed CDN tokens with bounded disk usage and no Drift database growth.
- **Benefit:** In-place prefix reversal avoids duplicating large PDFs in memory during cache reads and writes.
- **Tradeoff:** Cache state lives outside Drift and must be explicitly maintained by `ReadOnlyPdfCacheService` eviction policies and `AppResetUseCase` logout cleanup.
