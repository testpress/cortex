# Proposal: Add AI Chat and AI Quiz Support for PDF Lessons

## Summary
Enable students to interact with LearnLens AI directly while viewing a PDF lesson in `LessonDetailOrchestrator`, providing both **AI Chat** (`Ask AI`) and **AI Quiz** (`MCQ`) when AI is enabled and the PDF asset is processed.

## Motivation
Video lessons already support LearnLens AI Chat (`AITab`) and AI Practice Quiz (`VideoMcqTab`) gated by `is_ai_enabled`, `can_enable_learnlens_ai`, and `learnlens_asset_status == "Completed"`. Backend (`testpress_python`) and `android-sdk` (`DocumentViewerFragment` + `AIChatPdfFragment`) already support LearnLens AI for PDF (`Attachment`) chapter contents using the exact same session and asset endpoints. Exposing AI Chat and AI Quiz in `cortex`'s PDF lesson viewer brings parity for Brilliant Pala students.

## Scope
- **In Scope:**
  - Shared `LessonDto.isLearnlensAiAvailable` getter in `packages/core` reused by both video and PDF lesson viewers.
  - Localized PDF-specific strings in `packages/core/lib/l10n/` (`pdfLessonTabDocument`, `pdfAiGreeting`, `pdfMcqPracticeQuizSubtitle`, `pdfMcqNoQuestionsDesc`) and regenerated `AppLocalizations`.
  - `PdfLessonViewer` in `packages/courses` exposing `PDF`, `Ask AI` (`AITab`), and `MCQ` (`VideoMcqTab`) tabs when `lesson.isLearnlensAiAvailable` is true, and rendering `AppPdfViewer` directly without tabs when AI is unavailable.
  - `LessonDetailOrchestrator` integration: pass `footerBuilder`, MCQ filter sheet callbacks/options, and suppress `AskDoubtFab` while `Ask AI` or `MCQ` tabs are active on PDF lessons.
  - Unit and widget tests covering gating states, tab visibility, AI Chat/Quiz entry points, and `AskDoubtFab` suppression.
- **Out of Scope:**
  - Modifying LearnLens backend APIs or Drift database schema (all required fields already exist on `LessonDto` and `LessonsTable`).
  - Adding PDF page citation seeking (LearnLens quiz/chat endpoints for PDF do not require `onSeek`).
