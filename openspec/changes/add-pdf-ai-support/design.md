# Design: PDF AI Chat and AI Quiz Support

## Reference
- Task / Design Reference: `https://app.basecamp.com/4160028/buckets/46403280/todos/10550469412`
- Cross-repo alignment:
  - `testpress_python`: `ChapterContent.can_enable_learnlens_ai()` (`is_ai_enabled and learnlens_asset_status == COMPLETED`) and `LearnLensAISessionCreateView` (`POST /api/v3/contents/<content_id>/ai-sessions/create/`).
  - `android-sdk`: `DocumentViewerFragment` + `AIChatPdfFragment` gating on `content.isAIEnabled` and `learnlensAssetId`.
  - `cortex`: `VideoLessonViewer`, `AITab`, `VideoMcqTab`, `VideoMcqFilterSheet`, `LearnLensRepository`, `LearnLensSessionManager`.

## Architecture
1. **Shared Gating (`LessonDto.isLearnlensAiAvailable`):**
   - Extract `isAiEnabled && canEnableLearnlensAi && learnlensAssetStatus?.toLowerCase() == 'completed'` into `LessonDto.isLearnlensAiAvailable` in `packages/core/lib/data/models/lesson_dto.dart` and reuse it in both `VideoLessonViewer` and `PdfLessonViewer`.
2. **Lesson-Type-Aware Copy in `AITab` & `VideoMcqTab`:**
   - When `lesson.type == LessonType.pdf`, `AITab` uses `pdfAiGreeting`, `VideoMcqInitialCard` uses `pdfMcqPracticeQuizSubtitle`, and `VideoMcqTab` empty state uses `pdfMcqNoQuestionsDesc`.
   - When `onSeek == null` (PDF lessons), `VideoMcqStepperCard` renders markdown without converting `mm:ss` patterns into clickable video timestamp links.
3. **`PdfLessonViewer` (`packages/courses/lib/widgets/lesson_detail/pdf_lesson_viewer.dart`):**
   - When `!lesson.isLearnlensAiAvailable`: renders `AppPdfViewer` (file or network) or `LessonDetailSkeleton` directly, preserving existing behavior and `stickyFooter: true`.
   - When `lesson.isLearnlensAiAvailable`: renders a `TabBar` (`PDF`, `Ask AI`, `MCQ`) and `TabBarView` (`NeverScrollableScrollPhysics` to avoid conflicting with PDF pan/zoom gestures) with `footerBuilder` inside each tab, matching `VideoLessonViewer` and allowing `AITab` to hide the footer when the keyboard opens.
4. **`LessonDetailOrchestrator` Integration:**
   - Sets `stickyFooter` to `false` when `lesson.type == LessonType.pdf && lesson.isLearnlensAiAvailable` (unless ended, locked, scheduled, or error).
   - Suppresses `AskDoubtFab` on PDF lessons when the active tab is `Ask AI` or `MCQ` so it does not overlap the chat send button or quiz actions.
   - Wires `onOpenMcqFilterSheet`, `mcqDifficulty`, and `mcqQuestionCount` to `PdfLessonViewer`.
