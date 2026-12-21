## 1. Defensive DTO Parsing and Debug Error Logging

- [x] 1.1 Update `CustomExamQuestionnaireDto.fromJson` and `CustomExamAttemptDto.fromJson` in `packages/core/lib/data/models/custom_exam_attempt_dto.dart` to safely parse `questionnaires` (`List`, non-empty single questionnaire `Map`, `{}` / `null` -> `[]`, logging unknown non-empty maps via `dev.log`), `subjects` (`num`, numeric `String`, or `Map` with `pk`/`id`), and `difficulty_levels` / `question_types` (`List` or bare non-empty `String`), while keeping strict `String?` casts on attempt scalar fields.
- [x] 1.2 Add `if (kDebugMode) dev.log(...)` logging in `CustomExamHistoryScreen` (`packages/exams/lib/screens/custom_exam_history_screen.dart`) when `customExamHistoryProvider` resolves to `error`.

## 2. Tests & Verification

- [x] 2.1 Add regression unit tests in `packages/core/test/data/models/custom_exam_attempt_dto_test.dart` covering `questionnaires: {}`, single-map `questionnaires`, unknown-key `questionnaires` maps, serialized `subjects` objects (`pk`/`id`), bare-string `question_types`/`difficulty_level`, and non-list nested fields.
- [x] 2.2 Verify formatting, analyzer, and full git diff without executing tests per strict workflow rules.
