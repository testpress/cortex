## Context

Learners create custom exams per course in Cortex. To track their learning progress, resume ongoing attempts, and review or retake past tests, a dedicated Custom Exam History screen is required. The HTML prototype (`openspec/changes/custom-exam-history/design.html`) specifies the exact visual presentation, states (loading, empty, error, content), action sheets, and dialogs.

## Goals / Non-Goals

**Goals:**
- Implement `CustomExamHistoryScreen` following the approved HTML design and Cortex design token rules (defined in `packages/core/docs/ai_context.md`).
- Implement data integration with `GET /api/v3/courses/<course_id>/custom-test/`.
- Handle attempt grouping ("In progress", "This week", "Earlier in <Month>", etc.).
- Support running attempts (remaining time, start time, Resume action) and completed attempts (accuracy %, correct/total, review navigation).
- Support attempt action sheet with Resume/Review, Retake confirmation dialog, and Rename dialog.
- Follow the two-commit flow in `openspec-apply-change` as mandated by `.agent/rules/design-implementation.md`.

**Non-Goals:**
- Modifying general exam review or taking engines.
- Modifying server-side API implementations.

## Decisions

### 1. Architectural Placement in `packages/exams`
- **Decision:** Place the new screen `custom_exam_history_screen.dart` and related widgets in `packages/exams/lib/screens/` and `packages/exams/lib/widgets/`.
- **Rationale:** Custom exam configuration and building live in `packages/exams`. History directly relates to custom exams within a course.

### 2. Design System Alignment (`packages/core`)
- **Decision:** Use only platform SDK primitives (`AppHeader`, `AppText`, `AppButton`, `AppBottomSheet`, `AppDialog` / confirmation dialog, `Design.of(context)`). No Material `Scaffold` or hardcoded colors.
- **Rationale:** Strict mandate from `packages/core/docs/ai_context.md`.

### 3. State Management with Riverpod
- **Decision:** Introduce `customExamHistoryProvider(courseId)` in `packages/exams/lib/providers/` utilizing `customExamRepository`.
- **Rationale:** Aligns with existing `customExamBuilderProvider` and Riverpod code-gen patterns in `packages/exams`.

### 4. Grouping & Formatting Logic
- **Decision:** A pure helper function partitions attempts into "In progress" (Running attempts), "This week", "Earlier in <Month>", and older month groups based on timestamps.
- **Accuracy calculation:** `(correct_count / (correct_count + incorrect_count) * 100).round()%`, or `–` if nothing was attempted.

## Risks / Trade-offs

- [Risk] Rename API or endpoint specifics: The design prototype updates the local title and triggers a toast.
  → Mitigation: Update local state immediately, and call repository rename method if backend endpoint is supported; gracefully handle without breaking UI flow.
- [Risk] Date formatting differences across locales:
  → Mitigation: Use standardized date formatters adhering to Cortex date utilities.
