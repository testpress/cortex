# Tasks

- [x] 1. Add `isLearnlensAiAvailable` getter on `LessonDto` in `packages/core` and reuse it in `VideoLessonViewer`.
- [x] 2. Add PDF AI/MCQ localization strings in `packages/core/lib/l10n/app_en.arb` (and locale ARB files) and regenerate `AppLocalizations`.
- [x] 3. Update `AITab`, `VideoMcqTab`, `VideoMcqInitialCard`, and `VideoMcqStepperCard` to support `LessonType.pdf` copy and null `onSeek`.
- [x] 4. Create `PdfLessonViewer` in `packages/courses/lib/widgets/lesson_detail/pdf_lesson_viewer.dart` with `PDF`, `Ask AI`, and `MCQ` tabs when AI is available.
- [x] 5. Wire `PdfLessonViewer` into `LessonDetailOrchestrator` (footer, MCQ filter sheet, `AskDoubtFab` suppression).
- [x] 6. Add unit and widget tests for PDF AI gating, tabs, and `LessonDetailOrchestrator` integration (without executing tests).
- [x] 7. Complete code-review workflow and final `git diff` inspection.
