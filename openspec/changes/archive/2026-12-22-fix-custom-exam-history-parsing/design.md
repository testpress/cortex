## Context

`GET /api/v3/courses/<course_id>/custom-test/` returns an array of attempt records whose `questionnaires` `JSONField` on older or incomplete attempts can be serialized as `{}` (an empty JSON object) instead of `[]`. Legacy records can also store `subjects` as serialized Django objects (`{"model": "subjects.subject", "pk": 814, ...}`) instead of integer IDs. Currently `CustomExamAttemptDto.fromJson` casts `json['questionnaires'] as List<dynamic>?`, crashing deserialization for the entire history list, while `CustomExamHistoryScreen` renders `_buildErrorState()` without logging error details in debug mode.

## Goals / Non-Goals

**Goals:**
- Prevent `CustomExamAttemptDto.fromJson` and `CustomExamQuestionnaireDto.fromJson` from throwing `TypeError` on `{}` / non-list `questionnaires`, non-list nested arrays, or serialized subject objects, across all institutes.
- Preserve strict `String?` type checking on unrelated attempt scalar fields (`title`, `state`, `remaining_time`, `date`, `group`) so real type mismatches stay visible.
- Preserve subject IDs (`pk` / `id`) from serialized subject maps and single-value bare strings (`question_types` / `difficulty_level`) for Retake and display.
- Log unexpected `questionnaires` shapes and `CustomExamHistoryScreen` load errors in debug mode (`kDebugMode`) using `dart:developer` `dev.log`, matching `ExamRepository` and `QuizReviewResultDto`.

**Non-Goals:**
- Adding any institute-specific conditionals or UI changes.
- Changing backend serializers or database records.

## Decisions

1. **Coerce `questionnaires` and nested lists defensively in `packages/core`:**
   - Parse `questionnaires` via `_parseQuestionnaires`: `List` maps `Map` entries safely; `{}` returns `const []`; non-empty `Map` containing questionnaire keys returns a 1-element list; non-empty `Map` with unknown keys or unexpected non-null types logs via `dev.log` in `kDebugMode` and returns `const []`.
   - Parse `subjects` elements via `_parseSubjectId` supporting `num`, numeric `String`, and `Map` (`pk` or `id`).
   - Parse `difficulty_levels`/`difficulty_level` and `question_types`/`question_type` via `_toStringList` supporting `List` and non-empty bare `String` values while guarding non-list types safely.
   - Placing this in `packages/core` keeps behavior uniform across every institute using Cortex.

2. **Project-consistent debug logging (`dart:developer` `dev.log`):**
   - Use `dev.log(..., name: ..., error: ..., stackTrace: ...)` inside `if (kDebugMode)` (consistent with `ExamRepository` and `QuizReviewResultDto`, and compliant with PR review rules avoiding `debugPrint` in production paths).
