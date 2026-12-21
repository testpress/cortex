## Why

Custom Exam History fails to load on institutes (such as Brilliant Pala) whose `/api/v3/courses/<course_id>/custom-test/` payload includes legacy or empty attempts returning `"questionnaires": {}` (an object instead of a JSON array). `CustomExamAttemptDto.fromJson` casts `json['questionnaires'] as List<dynamic>?`, throwing a `TypeError` that puts the entire screen into the error state (`"Couldn't load your attempts"`). Additionally, some attempts return `subjects` entries as serialized model objects (`{"model": "subjects.subject", "pk": 814, ...}`) rather than plain integers, causing `CustomExamQuestionnaireDto.fromJson` to drop subject IDs needed for Retake, and `CustomExamHistoryScreen` discards `(error, stack)` without any debug log output.

## What Changes

- Update `CustomExamAttemptDto.fromJson` and `CustomExamQuestionnaireDto.fromJson` in `packages/core/lib/data/models/custom_exam_attempt_dto.dart` to safely parse `questionnaires` across `List`, `{}` / single `Map`, and `null` shapes (logging unexpected `Map`/non-collection shapes in `kDebugMode` via `dart:developer` `dev.log`), safely extract subject IDs from ints, numeric strings, or `{pk, id}` maps, and coerce bare non-empty string values for `question_types`/`difficulty_levels` into single-element lists.
- Add `if (kDebugMode) dev.log(...)` logging in `CustomExamHistoryScreen`'s `AsyncValue.error` branch (`packages/exams/lib/screens/custom_exam_history_screen.dart`) consistent with `ExamRepository` and `QuizReviewResultDto`.
- Add unit tests in `packages/core/test/data/models/custom_exam_attempt_dto_test.dart` covering `"questionnaires": {}`, single-map `questionnaires`, unknown-key `questionnaires` maps, serialized `subjects` objects, bare-string `question_types`/`difficulty_level`, and non-list field fallbacks.

## Capabilities

### Modified Capabilities
- `custom-exam-history`: Handle `{}` / non-list `questionnaires` payloads, serialized `subjects` objects, bare-string list fields, and debug-mode `dev.log` error visibility cleanly for all institutes.

## Impact

- `packages/core/lib/data/models/custom_exam_attempt_dto.dart`: Defensive JSON parsing for `questionnaires`, `subjects`, `difficulty_levels`, and `question_types`, plus `dev.log` on unexpected questionnaire shapes.
- `packages/exams/lib/screens/custom_exam_history_screen.dart`: Debug-mode `dev.log` error logging on failure state.
- `packages/core/test/data/models/custom_exam_attempt_dto_test.dart`: Regression unit tests for legacy/object payload shapes.
