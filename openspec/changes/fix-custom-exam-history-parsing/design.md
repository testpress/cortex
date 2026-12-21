## Context

`GET /api/v3/courses/<course_id>/custom-test/` returns an array of attempt records whose `questionnaires` `JSONField` on older or incomplete attempts can be serialized as `{}` (an empty JSON object) instead of `[]`. Legacy records can also store `subjects` as serialized Django objects (`{"model": "subjects.subject", "pk": 814, ...}`) instead of integer IDs. Currently `CustomExamAttemptDto.fromJson` casts `json['questionnaires'] as List<dynamic>?`, crashing deserialization for the entire history list, while `CustomExamHistoryScreen` renders `_buildErrorState()` without printing the error details in debug mode.

## Goals / Non-Goals

**Goals:**
- Prevent `CustomExamAttemptDto.fromJson` and `CustomExamQuestionnaireDto.fromJson` from throwing `TypeError` on `{}` / non-list `questionnaires`, non-list nested arrays, or serialized subject objects, across all institutes.
- Preserve subject IDs (`pk` / `id`) from serialized subject maps so Retake works on legacy attempts.
- Log the exact error and stack trace via `debugPrint` in debug mode (`kDebugMode`) when `CustomExamHistoryScreen` enters its error state.

**Non-Goals:**
- Adding any institute-specific conditionals or UI changes.
- Changing backend serializers or database records.

## Decisions

1. **Coerce `questionnaires` and nested lists defensively in `packages/core`:**
   - Parse `questionnaires` via a small helper: `List` maps `Map` entries safely; non-empty `Map` containing questionnaire keys (`no_of_questions`, `subjects`, `difficulty_levels`, `difficulty_level`, `question_types`, `question_type`) becomes a 1-element list; `{}` (empty `Map`), `null`, or other non-list values return `const []`.
   - Parse `subjects` elements via a helper supporting `num`, numeric `String`, and `Map` (`pk` or `id`).
   - Guard `difficulty_levels`/`difficulty_level` and `question_types`/`question_type` with `is List` checks instead of hard casts.
   - Placing this in `packages/core` keeps behavior uniform across every institute using Cortex.

2. **Debug-mode logging on `CustomExamHistoryScreen` error branch:**
   - Log `error` and `stack` guarded by `kDebugMode` when `customExamHistoryProvider` emits an error so developers diagnosing institute payload issues can inspect the root cause immediately in console logs without affecting release logs.
