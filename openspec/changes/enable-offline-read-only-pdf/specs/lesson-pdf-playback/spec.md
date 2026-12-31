## MODIFIED Requirements

### Requirement: Remote PDF Rendering
The system SHALL support rendering PDF lessons from a remote URL via a dedicated `LessonDetailOrchestrator`. The system MUST provide a full-screen viewer which supports zooming and basic navigation for the PDF content, isolated from other content types. The system SHALL rely on the internal cache for Read-Only Mode (`allow_download == false`) and SHALL NOT show a download progress bar during document initialization. The system SHALL conditionally present a download button to the user to save the PDF to their public device storage if `allow_download` is permitted.

#### Scenario: Rendering PDF content in isolated screen
- **WHEN** a lesson of type "pdf" is opened via the router-orchestrated `LessonDetailOrchestrator`
- **AND** the `contentUrl` is provided
- **THEN** the system SHALL initialize the `LessonDetailOrchestrator` and display the document in the specialized viewer.
- **AND** the system SHALL NOT show an explicit download progress bar, but only a simple loading state if the file is not yet cached.

#### Scenario: Rendering download action based on permission
- **WHEN** the `LessonDetailOrchestrator` is initialized
- **AND** the lesson metadata indicates `allow_download` is true
- **THEN** the system SHALL display a download button in the header.

### Requirement: Internal Storage Isolation
Read-Only Mode PDF lessons (`allow_download == false`) SHALL be cached in an obfuscated form in the internal Application Support directory (`readonly_pdfs/`) to enable offline in-app reading while preventing them from being visible or directly readable outside the app.

#### Scenario: Caching Read-Only PDF on first online view
- **WHEN** a student opens a PDF lesson where `allow_download` is `false` while online
- **THEN** the system SHALL download the PDF once, store an obfuscated copy (first 1024 bytes reversed) in `getApplicationSupportDirectory()/readonly_pdfs/` keyed by lesson ID and URL path (ignoring signed query parameters), and render it in-app without creating a `downloadsTable` record or showing a public download button.

#### Scenario: Reading cached Read-Only PDF offline
- **WHEN** the student reopens that Read-Only PDF lesson while offline (including when any cached pre-signed URL query parameters would otherwise be expired)
- **THEN** the system SHALL load and de-obfuscate the cached bytes in memory and display the document inside `AppPdfViewer` with screenshot protection and user watermark active.

#### Scenario: Opening uncached Read-Only PDF while offline
- **WHEN** a student opens a Read-Only PDF lesson offline that has never been cached
- **THEN** the system SHALL display the offline error view (`No Internet Connection`) with retry.

#### Scenario: Clearing Read-Only PDF cache on logout
- **WHEN** the user logs out (`AppResetUseCase.execute`)
- **THEN** the system SHALL delete all cached Read-Only PDF files from `getApplicationSupportDirectory()/readonly_pdfs/`.
