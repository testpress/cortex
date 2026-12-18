import 'package:core/data/data.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedCourse({
    String id = 'course-1',
    int totalContents = 4,
    int completedLessons = 1,
    double progress = 25.0,
  }) async {
    await db.upsertCourses([
      CoursesTableCompanion.insert(
        id: id,
        title: 'Test Course',
        colorIndex: 0,
        chapterCount: 1,
        totalContents: Value(totalContents),
        completedLessons: Value(completedLessons),
        progress: Value(progress),
      ),
    ]);
  }

  Future<void> seedLesson({
    String id = 'lesson-1',
    String chapterId = 'chapter-1',
    String? courseId = 'course-1',
    LessonProgressStatus status = LessonProgressStatus.notStarted,
  }) async {
    await db.upsertLessons([
      LessonsTableCompanion.insert(
        id: id,
        chapterId: chapterId,
        courseId: Value(courseId),
        title: 'Lesson $id',
        type: LessonType.video.name,
        duration: '5m',
        orderIndex: 0,
        progressStatus: Value(status.name),
      ),
    ]);
  }

  group('AppDatabase.updateLessonProgress', () {
    test(
      'updates course completedLessons, progress, and stream immediately',
      () async {
        await seedCourse(totalContents: 4, completedLessons: 1, progress: 25.0);
        await seedLesson(id: 'lesson-2');

        final emitted = <CoursesTableData>[];
        final sub = db.watchAllCourses().listen((rows) {
          if (rows.isNotEmpty) emitted.add(rows.first);
        });

        await db.updateLessonProgress(
          'lesson-2',
          LessonProgressStatus.completed,
        );
        await Future<void>.delayed(Duration.zero);

        final lesson = await db.getLessonById('lesson-2');
        expect(lesson?.progressStatus, LessonProgressStatus.completed.name);
        expect(lesson?.hasAttempts, isTrue);

        final courses = await db.watchAllCourses().first;
        expect(courses.single.completedLessons, 2);
        expect(courses.single.progress, 50.0);
        expect(emitted.last.completedLessons, 2);
        expect(emitted.last.progress, 50.0);

        await sub.cancel();
      },
    );

    test(
      'does not double-count when already-completed lesson is completed again',
      () async {
        await seedCourse(totalContents: 4, completedLessons: 2, progress: 50.0);
        await seedLesson(
          id: 'lesson-2',
          status: LessonProgressStatus.completed,
        );

        await db.updateLessonProgress(
          'lesson-2',
          LessonProgressStatus.completed,
        );

        final courses = await db.watchAllCourses().first;
        expect(courses.single.completedLessons, 2);
        expect(courses.single.progress, 50.0);
      },
    );

    test(
      'decrements course progress (-1 delta) when reverting from completed',
      () async {
        await seedCourse(totalContents: 4, completedLessons: 2, progress: 50.0);
        await seedLesson(
          id: 'lesson-2',
          status: LessonProgressStatus.completed,
        );

        await db.updateLessonProgress(
          'lesson-2',
          LessonProgressStatus.inProgress,
        );

        final lesson = await db.getLessonById('lesson-2');
        expect(lesson?.progressStatus, LessonProgressStatus.inProgress.name);

        final courses = await db.watchAllCourses().first;
        expect(courses.single.completedLessons, 1);
        expect(courses.single.progress, 25.0);
      },
    );

    test('does not change course progress for non-completion status', () async {
      await seedCourse(totalContents: 4, completedLessons: 1, progress: 25.0);
      await seedLesson(id: 'lesson-2');

      await db.updateLessonProgress(
        'lesson-2',
        LessonProgressStatus.inProgress,
      );

      final lesson = await db.getLessonById('lesson-2');
      expect(lesson?.progressStatus, LessonProgressStatus.inProgress.name);

      final courses = await db.watchAllCourses().first;
      expect(courses.single.completedLessons, 1);
      expect(courses.single.progress, 25.0);
    });

    test(
      'resolves courseId from chaptersTable when lesson.courseId is null',
      () async {
        await seedCourse(totalContents: 2, completedLessons: 0, progress: 0.0);
        await db.upsertChapters([
          ChaptersTableCompanion.insert(
            id: 'chapter-1',
            courseId: 'course-1',
            title: 'Chapter 1',
            lessonCount: 2,
            assessmentCount: 0,
            orderIndex: 0,
          ),
        ]);
        await seedLesson(
          id: 'lesson-1',
          chapterId: 'chapter-1',
          courseId: null,
        );

        await db.updateLessonProgress(
          'lesson-1',
          LessonProgressStatus.completed,
        );

        final courses = await db.watchAllCourses().first;
        expect(courses.single.completedLessons, 1);
        expect(courses.single.progress, 50.0);
      },
    );

    test(
      'preserves progress without division by zero when totalContents is 0',
      () async {
        await seedCourse(totalContents: 0, completedLessons: 0, progress: 0.0);
        await seedLesson(id: 'lesson-1');

        await db.updateLessonProgress(
          'lesson-1',
          LessonProgressStatus.completed,
        );

        final courses = await db.watchAllCourses().first;
        expect(courses.single.completedLessons, 1);
        expect(courses.single.progress, 0.0);
      },
    );

    test('is a safe no-op when lesson does not exist', () async {
      await seedCourse(totalContents: 4, completedLessons: 1, progress: 25.0);

      await db.updateLessonProgress(
        'missing-lesson',
        LessonProgressStatus.completed,
      );

      final courses = await db.watchAllCourses().first;
      expect(courses.single.completedLessons, 1);
      expect(courses.single.progress, 25.0);
    });
  });
}
