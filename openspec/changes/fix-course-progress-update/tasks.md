# Tasks

- [x] Update `AppDatabase.updateLessonProgress` in `packages/core/lib/data/db/app_database.dart` to atomically update `coursesTable.completedLessons` and `coursesTable.progress` when a lesson transitions to/from `completed`.
- [x] Verify backend progress scale (`0–100`) against `/api/v3/courses/` (`course_completion_percentage`) and document the lazy-cache delta assumption inline.
- [x] Add unit tests in `packages/core/test/data/db/lesson_progress_update_test.dart` covering initial completion, duplicate completion (no double-counting), `-1` delta reversion, fallback `courseId` resolution via `chaptersTable`, `totalContents == 0` guard, missing lesson/course no-op, and `watchAllCourses()` stream emission.
- [x] Add exam completion course progress test coverage in `packages/exams/test/repositories/offline_exam_repository_test.dart`.
