## 1. Defensive DTO Parsing and Debug Error Logging

- [x] 1.1 Update `CustomExamQuestionnaireDto.fromJson` and `CustomExamAttemptDto.fromJson` in `packages/core/lib/data/models/custom_exam_attempt_dto.dart` to safely parse `questionnaires` (`List`, non-empty single questionnaire `Map`, `{}` / `null` -> `[]`), `subjects` (`num`, numeric `String`, or `Map` with `pk`/`id`), and nested `difficulty_levels` / `question_types` lists.
- [x] 1.2 Add `if (kDebugMode) debugPrint(...)` logging in `CustomExamHistoryScreen` (`packages/exams/lib/screens/custom_exam_history_screen.dart`) when `customExamHistoryProvider` resolves to `error`.

## 2. Tests & Verification

- [x] 2.1 Add regression unit tests in `packages/core/test/data/models/custom_exam_attempt_dto_test.dart` covering `questionnaires: {}`, single-map `questionnaires`, serialized `subjects` objects (`pk`/`id`), and non-list nested fields.
- [x] 2.2 Run `dart format`, `flutter analyze`, and `flutter test` on `packages/core` and `packages/exams`.
