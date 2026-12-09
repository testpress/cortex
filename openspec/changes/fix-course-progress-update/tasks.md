# Tasks

- [ ] Update `AppDatabase.updateLessonProgress` in `packages/core/lib/data/db/app_database.dart` to atomically update `coursesTable.completedLessons` and `coursesTable.progress` when a lesson transitions to/from `completed`.
- [ ] Add unit tests in `packages/core/test/data/db/lesson_progress_update_test.dart` covering initial completion, duplicate completion (no double-counting), fallback `courseId` resolution via `chaptersTable`, `totalContents == 0` guard, missing lesson/course no-op, and `watchAllCourses()` stream emission.
