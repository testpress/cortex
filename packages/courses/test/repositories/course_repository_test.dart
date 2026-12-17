import 'dart:async';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/data/data.dart';
import 'package:courses/repositories/course_repository.dart';

class MockSentryService extends SentryService {
  @override
  Future<void> captureException(dynamic exception,
      {Map<String, dynamic>? contexts,
      AppErrorLevel? level,
      dynamic stackTrace,
      Map<String, String>? tags,
      bool bypassFilter = false}) async {}
}

class TestableCourseRepository extends CourseRepository {
  TestableCourseRepository()
      : super(AppDatabase(NativeDatabase.memory()), MockDataSource(),
            MockSentryService());

  final watchController = StreamController<List<LessonDto>>.broadcast();
  final apiController = StreamController<List<LessonDto>>.broadcast();
  final searchController = StreamController<List<LessonDto>>.broadcast();

  int apiStreamCallCount = 0;
  int searchStreamCallCount = 0;
  String? lastSearchQuery;

  @override
  Stream<List<LessonDto>> watchFilteredLessonsLocal(
    String courseId, {
    String? chapterId,
    String? type,
  }) {
    return watchController.stream;
  }

  @override
  Stream<List<LessonDto>> streamFilteredContents(
    String courseId, {
    String? chapterId,
    String? type,
  }) {
    apiStreamCallCount++;
    return apiController.stream;
  }

  @override
  Stream<List<LessonDto>> searchCourseContents(
    String courseId, {
    String? chapterId,
    String? type,
    required String query,
  }) {
    searchStreamCallCount++;
    lastSearchQuery = query;
    return searchController.stream;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  group('CourseRepository getFilteredLessonsController', () {
    late TestableCourseRepository repo;

    setUp(() {
      repo = TestableCourseRepository();
    });

    tearDown(() {
      repo.watchController.close();
      repo.apiController.close();
      repo.searchController.close();
    });

    test('startApiSync cancels existing stream and starts a new one', () async {
      final controller = repo.getFilteredLessonsController('course-1');

      // startApiSync is called in a microtask automatically on creation
      await Future.microtask(() {});
      expect(repo.apiStreamCallCount, 1);

      // Call refresh to trigger startApiSync again
      final refreshFuture = controller.refresh();

      // startApiSync awaits apiSub?.cancel(), which yields the event loop.
      // We must wait for the event loop to flush before the stream count increments.
      await pumpEventQueue();

      // Should immediately increment count after the cancel completes
      expect(repo.apiStreamCallCount, 2);

      // Simulate API stream completing
      repo.apiController.add([]);
      repo.apiController.close();

      await refreshFuture;

      controller.dispose();
    });

    test('fetchNextPage resumes api sub if it was paused', () async {
      final controller = repo.getFilteredLessonsController('course-1');

      await Future.microtask(() {});
      expect(repo.apiStreamCallCount, 1);

      // The api sub pauses when it receives data
      repo.apiController.add([
        const LessonDto(
            id: '1',
            title: 'Test',
            chapterId: '1',
            type: LessonType.video,
            orderIndex: 1,
            isLocked: false,
            hasAttempts: false,
            isRunning: false,
            isUpcoming: false,
            hasEnded: false,
            allowDownload: false,
            watermarkBeforeDownload: false,
            duration: '0',
            progressStatus: LessonProgressStatus.notStarted)
      ]);

      await Future.delayed(Duration.zero);

      bool isLoadingMore = false;
      final sub = controller.isLoadingMoreStream.listen((val) {
        isLoadingMore = val;
      });

      // It should not be loading more now
      expect(isLoadingMore, false);

      // Now fetch next page
      controller.fetchNextPage();

      await Future.microtask(() {});

      expect(isLoadingMore, true);

      sub.cancel();
      controller.dispose();
    });

    test('getSearchLessonsController emits pages and clears empty stream',
        () async {
      final controller = repo.getSearchLessonsController(
        'course-1',
        chapterId: 'chap-1',
        type: 'video',
        query: 'newton',
      );
      final emitted = <List<LessonDto>>[];
      final sub = controller.lessonsStream.listen(emitted.add);

      await Future.microtask(() {});
      expect(repo.searchStreamCallCount, 1);
      expect(repo.lastSearchQuery, 'newton');

      const lesson = LessonDto(
        id: '1',
        title: 'Newton Video',
        chapterId: 'chap-1',
        type: LessonType.video,
        duration: '10 min',
        orderIndex: 0,
        progressStatus: LessonProgressStatus.notStarted,
        isLocked: false,
      );
      repo.searchController.add([lesson]);
      await pumpEventQueue();
      expect(emitted.last, hasLength(1));

      // Completing stream after page 1 (on page 2 fetch) must not wipe page 1 items
      controller.fetchNextPage();
      await repo.searchController.close();
      await pumpEventQueue();
      expect(emitted.last, hasLength(1));

      await sub.cancel();
      controller.dispose();
    });

    test('getSearchLessonsController emits error without wiping to empty list',
        () async {
      final controller = repo.getSearchLessonsController(
        'course-1',
        chapterId: 'chap-1',
        query: 'newton',
      );
      final emittedLessons = <List<LessonDto>>[];
      final emittedErrors = <Object?>[];
      final lessonsSub = controller.lessonsStream.listen(emittedLessons.add);
      final errorSub = controller.errorStream?.listen(emittedErrors.add);

      await Future.microtask(() {});
      repo.searchController.addError(Exception('network failure'));
      await pumpEventQueue();

      expect(emittedLessons, isEmpty);
      expect(emittedErrors.whereType<Exception>(), hasLength(1));

      await lessonsSub.cancel();
      await errorSub?.cancel();
      controller.dispose();
    });

    test(
        'enrichContentStatuses correctly applies attempts to video, stream, and non-video lessons',
        () {
      final List<LessonDto> localLessons = [
        const LessonDto(
          id: 'vid-1',
          title: 'Video 1',
          chapterId: 'c1',
          type: LessonType.video,
          orderIndex: 1,
          duration: '10 min',
          isLocked: false,
          hasAttempts: false,
          progressStatus: LessonProgressStatus.notStarted,
        ),
        const LessonDto(
          id: 'exam-1',
          title: 'Exam 1',
          chapterId: 'c1',
          type: LessonType.test,
          orderIndex: 2,
          duration: '60 min',
          isLocked: false,
          hasAttempts: false,
          progressStatus: LessonProgressStatus.notStarted,
        ),
        const LessonDto(
          id: 'attach-1',
          title: 'PDF 1',
          chapterId: 'c1',
          type: LessonType.attachment,
          orderIndex: 3,
          duration: '',
          isLocked: false,
          hasAttempts: true,
          progressStatus: LessonProgressStatus.completed,
        ),
      ];

      final remoteAttempts = CourseCurriculumDto(
        lessons: [
          const LessonDto(
            id: 'vid-1',
            title: 'Video 1',
            chapterId: 'c1',
            type: LessonType.video,
            orderIndex: 1,
            duration: '10 min',
            isLocked: false,
            hasAttempts: true,
            progressStatus: LessonProgressStatus.inProgress,
          ),
          const LessonDto(
            id: 'exam-1',
            title: 'Exam 1',
            chapterId: 'c1',
            type: LessonType.test,
            orderIndex: 2,
            duration: '60 min',
            isLocked: false,
            hasAttempts: true,
            progressStatus: LessonProgressStatus.completed,
          ),
        ],
        chapters: const [],
      );

      final emptyCurriculum =
          const CourseCurriculumDto(lessons: [], chapters: []);

      final enriched = repo.applyContentStatusesForTest(
        localLessons,
        (
          all: emptyCurriculum,
          running: emptyCurriculum,
          upcoming: emptyCurriculum,
          attempts: remoteAttempts,
        ),
      );

      expect(enriched.length, 3);

      // Video 1 should have attempts synced from remoteAttempts
      final vid = enriched.firstWhere((c) => c.id.value == 'vid-1');
      expect(vid.hasAttempts.value, true);
      expect(vid.progressStatus.value, 'inProgress');

      // Exam 1 should have attempts synced from remoteAttempts
      final exam = enriched.firstWhere((c) => c.id.value == 'exam-1');
      expect(exam.hasAttempts.value, true);
      expect(exam.progressStatus.value, 'completed');

      // PDF 1 is NOT in remoteAttempts, so non-video gets reset to notStarted
      final pdf = enriched.firstWhere((c) => c.id.value == 'attach-1');
      expect(pdf.hasAttempts.value, false);
      expect(pdf.progressStatus.value, 'notStarted');
    });

    test('refreshCourseDetail preserves existing progress and completedLessons',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeSource = FakeProgressDataSource();
      final repository = CourseRepository(db, fakeSource, MockSentryService());

      // Seed database with a course having 60% progress and 6 completed lessons
      await db.upsertCourses([
        const CoursesTableCompanion(
          id: Value('course-101'),
          title: Value('Flutter Mastery'),
          colorIndex: Value(1),
          chapterCount: Value(5),
          totalContents: Value(10),
          progress: Value(60.0),
          completedLessons: Value(6),
        ),
      ]);

      // 1. Server returns course detail WITHOUT progress (null)
      fakeSource.detailToReturn = const CourseDto(
        id: 'course-101',
        title: 'Flutter Mastery Updated Title',
        colorIndex: 1,
        chapterCount: 5,
        totalContents: 10,
        progress: null,
        completedLessons: null,
      );

      final result = await repository.refreshCourseDetail('course-101');

      expect(result?.title, 'Flutter Mastery Updated Title');
      expect(result?.progress, 60.0);
      expect(result?.completedLessons, 6);

      // Verify the database row retained the progress
      final updatedCourse = await repository.getCourse('course-101');
      expect(updatedCourse?.progress, 60.0);
      expect(updatedCourse?.completedLessons, 6);
      expect(updatedCourse?.title, 'Flutter Mastery Updated Title');

      // 2. Server genuinely returns progress: 0.0 (e.g. course reset)
      fakeSource.detailToReturn = const CourseDto(
        id: 'course-101',
        title: 'Flutter Mastery Reset',
        colorIndex: 1,
        chapterCount: 5,
        totalContents: 10,
        progress: 0.0,
        completedLessons: 0,
      );

      final resetResult = await repository.refreshCourseDetail('course-101');
      expect(resetResult?.progress, 0.0);
      expect(resetResult?.completedLessons, 0);

      final resetDbCourse = await repository.getCourse('course-101');
      expect(resetDbCourse?.progress, 0.0);
      expect(resetDbCourse?.completedLessons, 0);

      // 3. Server updates metadata (e.g. order set to 0, tags cleared)
      fakeSource.detailToReturn = const CourseDto(
        id: 'course-101',
        title: 'Flutter Mastery Top Order',
        colorIndex: 2,
        chapterCount: 5,
        totalContents: 10,
        order: 0,
        tags: [],
        progress: null,
        completedLessons: null,
      );

      final metadataResult = await repository.refreshCourseDetail('course-101');
      expect(metadataResult?.title, 'Flutter Mastery Top Order');
      expect(metadataResult?.colorIndex, 2);
      expect(metadataResult?.order, 0);
      expect(metadataResult?.tags, isEmpty);
    });

    test(
        'refreshLesson skips parent hydration if course and chapters already synced',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeSource = FakeProgressDataSource();
      final repository = CourseRepository(db, fakeSource, MockSentryService());

      // Seed database with course (isChaptersSynced: true)
      await db.upsertCourses([
        const CoursesTableCompanion(
          id: Value('course-101'),
          title: Value('Flutter Mastery'),
          colorIndex: Value(1),
          chapterCount: Value(5),
          totalContents: Value(10),
          isChaptersSynced: Value(true),
        ),
      ]);

      fakeSource.lessonToReturn = const LessonDto(
        id: 'lesson-1',
        title: 'Intro Lesson',
        chapterId: 'chap-1',
        courseId: 'course-101',
        type: LessonType.notes,
        orderIndex: 1,
        duration: '10 min',
        isLocked: false,
        progressStatus: LessonProgressStatus.notStarted,
      );

      await repository.refreshLesson('lesson-1');
      await pumpEventQueue();

      // Should have fetched the lesson, but NOT course detail or chapters
      expect(fakeSource.getLessonDetailCallCount, 1);
      expect(fakeSource.getCourseDetailCallCount, 0);
      expect(fakeSource.getChaptersCallCount, 0);
    });

    test('persists and reads back externalContentLink and externalLinkLabel',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeSource = FakeProgressDataSource();
      final repository = CourseRepository(db, fakeSource, MockSentryService());

      // 1. Refresh course detail with external link fields from DataSource
      fakeSource.detailToReturn = const CourseDto(
        id: 'course-approval-1',
        title: 'Approval Required Course',
        colorIndex: 1,
        chapterCount: 2,
        totalContents: 5,
        externalContentLink: 'https://example.com/sso/register?course=1',
        externalLinkLabel: 'REQUEST PACKAGE',
      );

      final refreshed =
          await repository.refreshCourseDetail('course-approval-1');
      expect(
        refreshed?.externalContentLink,
        'https://example.com/sso/register?course=1',
      );
      expect(refreshed?.externalLinkLabel, 'REQUEST PACKAGE');

      // 2. Read back using getCourse (which queries local DB)
      final localCourse = await repository.getCourse('course-approval-1');
      expect(
        localCourse?.externalContentLink,
        'https://example.com/sso/register?course=1',
      );
      expect(localCourse?.externalLinkLabel, 'REQUEST PACKAGE');

      // 3. Read back using watchCourses stream
      final coursesList = await repository.watchCourses().first;
      final courseInDb =
          coursesList.firstWhere((c) => c.id == 'course-approval-1');
      expect(
        courseInDb.externalContentLink,
        'https://example.com/sso/register?course=1',
      );
      expect(courseInDb.externalLinkLabel, 'REQUEST PACKAGE');

      // 4. Update when access is approved (link fields become null)
      fakeSource.detailToReturn = const CourseDto(
        id: 'course-approval-1',
        title: 'Approval Required Course',
        colorIndex: 1,
        chapterCount: 2,
        totalContents: 5,
        externalContentLink: null,
        externalLinkLabel: null,
      );

      await repository.refreshCourseDetail('course-approval-1');
      final approvedCourse = await repository.getCourse('course-approval-1');
      expect(approvedCourse?.externalContentLink, isNull);
      expect(approvedCourse?.externalLinkLabel, isNull);

      await db.close();
    });
  });

  group('CoursesTableDataX', () {
    CoursesTableData createData(String tags) {
      return CoursesTableData(
        id: '1',
        title: 'Course',
        colorIndex: 0,
        chapterCount: 0,
        totalContents: 0,
        progress: 0,
        completedLessons: 0,
        tags: tags,
        examsCount: 0,
        orderIndex: 0,
        isChaptersSynced: false,
      );
    }

    test(
        'isExamCourse matches exam and exams case-insensitively with or without spaces',
        () {
      expect(createData('["exams"]').isExamCourse, isTrue);
      expect(createData('["exam"]').isExamCourse, isTrue);
      expect(createData('["Exams"]').isExamCourse, isTrue);
      expect(createData('[" Exams "]').isExamCourse, isTrue);
      expect(createData('[" exam "]').isExamCourse, isTrue);
      expect(createData('["study", "Exams"]').isExamCourse, isTrue);
      expect(createData('["study"]').isExamCourse, isFalse);
      expect(createData('[]').isExamCourse, isFalse);
      expect(createData('').isExamCourse, isFalse);
    });

    test('isInfoCourse matches info case-insensitively with or without spaces',
        () {
      expect(createData('["info"]').isInfoCourse, isTrue);
      expect(createData('["Info"]').isInfoCourse, isTrue);
      expect(createData('[" info "]').isInfoCourse, isTrue);
      expect(createData('["study"]').isInfoCourse, isFalse);
    });

    test(
        'refreshLiveClass hydrates content detail in background when isChapterContent is true',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeSource = FakeProgressDataSource();
      final repository = CourseRepository(db, fakeSource, MockSentryService());

      fakeSource.liveClassToReturn = const LessonDto(
        id: '251197',
        chapterId: '',
        title: 'BINOMIAL THEOREM LIVE PART-04',
        type: LessonType.liveStream,
        duration: '180 min',
        progressStatus: LessonProgressStatus.notStarted,
        isLocked: false,
        orderIndex: 0,
        uuid: '7TzkZaA2AYm',
        liveStreamProvider: 'TpStreams',
        streamStatus: 'live',
        isChapterContent: true,
      );

      fakeSource.lessonToReturn = const LessonDto(
        id: '251197',
        chapterId: 'ch-971-1',
        chapterTitle: 'Binomial Theorem',
        title: 'BINOMIAL THEOREM LIVE PART-04',
        type: LessonType.liveStream,
        duration: '180 min',
        progressStatus: LessonProgressStatus.notStarted,
        isLocked: false,
        orderIndex: 4,
        chatEmbedUrl: 'https://tpstreams.com/live/chat/6Rg6enGaJ6H',
        streamStatus: 'running',
      );

      final result = await repository.refreshLiveClass('251197');
      expect(result.id, '251197');
      expect(result.chatEmbedUrl, isNull);

      // Wait for background tasks to complete
      await pumpEventQueue();

      expect(fakeSource.getLiveClassDetailCallCount, 1);
      expect(fakeSource.getLessonDetailCallCount, 1);

      // Verify that the lesson in local DB was updated with chatEmbedUrl
      final updatedFromDb = await repository.getLesson('251197');
      expect(
        updatedFromDb?.chatEmbedUrl,
        'https://tpstreams.com/live/chat/6Rg6enGaJ6H',
      );
      expect(updatedFromDb?.uuid, '7TzkZaA2AYm');
      expect(updatedFromDb?.chapterId, 'ch-971-1');
    });

    test(
        'refreshLiveClass skips background refreshLesson when chatEmbedUrl already exists in db',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeSource = FakeProgressDataSource();
      final repository = CourseRepository(db, fakeSource, MockSentryService());

      // Pre-seed the lesson with chatEmbedUrl in local DB
      await db.upsertLessons([
        const LessonsTableCompanion(
          id: Value('251197'),
          chapterId: Value('ch-971-1'),
          title: Value('BINOMIAL THEOREM LIVE PART-04'),
          type: Value('liveStream'),
          duration: Value('180 min'),
          progressStatus: Value('notStarted'),
          isLocked: Value(false),
          orderIndex: Value(0),
          chatEmbedUrl: Value('https://tpstreams.com/live/chat/6Rg6enGaJ6H'),
        ),
      ]);

      fakeSource.liveClassToReturn = const LessonDto(
        id: '251197',
        chapterId: '',
        title: 'BINOMIAL THEOREM LIVE PART-04',
        type: LessonType.liveStream,
        duration: '180 min',
        progressStatus: LessonProgressStatus.notStarted,
        isLocked: false,
        orderIndex: 0,
        uuid: '7TzkZaA2AYm',
        liveStreamProvider: 'TpStreams',
        streamStatus: 'live',
        isChapterContent: true,
      );

      final result = await repository.refreshLiveClass('251197');
      expect(
        result.chatEmbedUrl,
        'https://tpstreams.com/live/chat/6Rg6enGaJ6H',
      );

      await pumpEventQueue();

      // Live class detail was called, but background refreshLesson was skipped
      expect(fakeSource.getLiveClassDetailCallCount, 1);
      expect(fakeSource.getLessonDetailCallCount, 0);
    });

    test('updateVideoAttempt routes to updateUserVideo using videoAttemptId',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeSource = FakeProgressDataSource();
      fakeSource.videoAttemptIdToReturn = 555;
      final repository = CourseRepository(db, fakeSource, MockSentryService());

      await repository.updateVideoAttempt(
        chapterContentId: 100,
        lastWatchPosition: '120.5',
        watchedTimeRanges: [
          [0.0, 30.0],
          [40.0, 60.0]
        ],
      );

      expect(fakeSource.getVideoAttemptIdCallCount, 1);
      expect(fakeSource.updateUserVideoCallCount, 1);
      expect(fakeSource.lastUpdatedVideoAttemptId, 555);
      expect(fakeSource.lastUpdatedPosition, '120.5');

      // Second call uses cached videoAttemptId without re-querying
      await repository.updateVideoAttempt(
        chapterContentId: 100,
        lastWatchPosition: '130.0',
        watchedTimeRanges: [
          [60.0, 70.0]
        ],
      );

      expect(fakeSource.getVideoAttemptIdCallCount, 1);
      expect(fakeSource.updateUserVideoCallCount, 2);
      expect(fakeSource.lastUpdatedPosition, '130.0');

      await db.close();
    });

    test(
        'updateVideoAttempt evicts cached videoAttemptId when updateUserVideo fails',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeSource = FakeProgressDataSource();
      fakeSource.videoAttemptIdToReturn = 555;
      final repository = CourseRepository(db, fakeSource, MockSentryService());

      // Warm up cache
      await repository.getVideoAttemptId(100);
      expect(fakeSource.getVideoAttemptIdCallCount, 1);

      // Make updateUserVideo fail
      fakeSource.updateUserVideoShouldThrow = true;

      await expectLater(
        () => repository.updateVideoAttempt(
          chapterContentId: 100,
          lastWatchPosition: '120.5',
          watchedTimeRanges: [
            [0.0, 30.0],
          ],
        ),
        throwsA(isA<Exception>()),
      );

      // Verify that after failure, attempt ID was evicted from cache,
      // so next call must re-query getVideoAttemptId from source
      fakeSource.updateUserVideoShouldThrow = false;
      await repository.updateVideoAttempt(
        chapterContentId: 100,
        lastWatchPosition: '130.0',
        watchedTimeRanges: [
          [30.0, 60.0],
        ],
      );

      expect(fakeSource.getVideoAttemptIdCallCount, 2);
      expect(fakeSource.updateUserVideoCallCount, 2);

      await db.close();
    });

    test(
        'updateVideoAttempt falls back to updateVideoAttempt when getVideoAttemptId returns null',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeSource = FakeProgressDataSource();
      fakeSource.shouldReturnNullVideoAttemptId = true;
      final repository = CourseRepository(db, fakeSource, MockSentryService());

      await repository.updateVideoAttempt(
        chapterContentId: 200,
        lastWatchPosition: '45.0',
        watchedTimeRanges: [
          [0.0, 45.0],
        ],
      );

      expect(fakeSource.getVideoAttemptIdCallCount, 1);
      expect(fakeSource.updateUserVideoCallCount, 0);
      expect(fakeSource.updateVideoAttemptCallCount, 1);
      expect(fakeSource.lastFallbackChapterContentId, 200);
      expect(fakeSource.lastFallbackPosition, '45.0');

      await db.close();
    });

    test(
        'updateVideoAttempt does NOT fall back to legacy updateVideoAttempt when getVideoAttemptId throws network error',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeSource = FakeProgressDataSource();
      fakeSource.getVideoAttemptIdShouldThrow = true;
      final repository = CourseRepository(db, fakeSource, MockSentryService());

      await expectLater(
        () => repository.updateVideoAttempt(
          chapterContentId: 300,
          lastWatchPosition: '50.0',
          watchedTimeRanges: [
            [0.0, 50.0],
          ],
        ),
        throwsA(isA<Exception>()),
      );

      expect(fakeSource.getVideoAttemptIdCallCount, 1);
      expect(fakeSource.updateUserVideoCallCount, 0);
      expect(fakeSource.updateVideoAttemptCallCount, 0);

      await db.close();
    });

    test('concurrent getVideoAttemptId calls share the same in-flight Future',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeSource = FakeProgressDataSource();
      fakeSource.videoAttemptIdToReturn = 777;
      fakeSource.getVideoAttemptIdDelay = const Duration(milliseconds: 50);
      final repository = CourseRepository(db, fakeSource, MockSentryService());

      final future1 = repository.getVideoAttemptId(400);
      final future2 = repository.getVideoAttemptId(400);

      final results = await Future.wait([future1, future2]);

      expect(results[0], 777);
      expect(results[1], 777);
      expect(fakeSource.getVideoAttemptIdCallCount, 1);

      await db.close();
    });

    test(
        'updateVideoAttempt updates local DB position even when getVideoAttemptId throws',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeSource = FakeProgressDataSource();
      fakeSource.getVideoAttemptIdShouldThrow = true;
      final repository = CourseRepository(db, fakeSource, MockSentryService());

      // Pre-seed lesson in db
      await db.upsertLessons([
        const LessonsTableCompanion(
          id: Value('500'),
          chapterId: Value('ch1'),
          title: Value('Test Video'),
          type: Value('video'),
          duration: Value('120 min'),
          orderIndex: Value(0),
        ),
      ]);

      await expectLater(
        () => repository.updateVideoAttempt(
          chapterContentId: 500,
          lastWatchPosition: '95.5',
          watchedTimeRanges: [
            [0.0, 95.5],
          ],
        ),
        throwsA(isA<Exception>()),
      );

      // Verify DB position was updated despite network error
      final updatedLesson = await repository.getLesson('500');
      expect(updatedLesson?.lastWatchedDuration, '95.5');

      await db.close();
    });
  });
}

class FakeProgressDataSource extends MockDataSource {
  CourseDto? detailToReturn;
  LessonDto? lessonToReturn;
  LessonDto? liveClassToReturn;

  int getCourseDetailCallCount = 0;
  int getChaptersCallCount = 0;
  int getLessonDetailCallCount = 0;
  int getLiveClassDetailCallCount = 0;
  int getVideoAttemptIdCallCount = 0;
  int updateUserVideoCallCount = 0;
  int updateVideoAttemptCallCount = 0;
  int? videoAttemptIdToReturn;
  int? lastUpdatedVideoAttemptId;
  String? lastUpdatedPosition;
  int? lastFallbackChapterContentId;
  String? lastFallbackPosition;
  bool updateUserVideoShouldThrow = false;
  bool shouldReturnNullVideoAttemptId = false;
  bool getVideoAttemptIdShouldThrow = false;
  Duration? getVideoAttemptIdDelay;

  @override
  Future<int?> getVideoAttemptId(int chapterContentId) async {
    getVideoAttemptIdCallCount++;
    if (getVideoAttemptIdDelay != null) {
      await Future.delayed(getVideoAttemptIdDelay!);
    }
    if (getVideoAttemptIdShouldThrow) {
      throw Exception('Network connection timed out');
    }
    if (shouldReturnNullVideoAttemptId) {
      return null;
    }
    if (videoAttemptIdToReturn != null) {
      return videoAttemptIdToReturn;
    }
    return super.getVideoAttemptId(chapterContentId);
  }

  @override
  Future<void> updateUserVideo({
    required int videoAttemptId,
    required String lastPosition,
    required List<List<double>> timeRanges,
  }) async {
    updateUserVideoCallCount++;
    lastUpdatedVideoAttemptId = videoAttemptId;
    lastUpdatedPosition = lastPosition;
    if (updateUserVideoShouldThrow) {
      throw Exception('Server rejected attempt ID');
    }
  }

  @override
  Future<void> updateVideoAttempt({
    required int chapterContentId,
    required String lastWatchPosition,
    required List<List<double>> watchedTimeRanges,
  }) async {
    updateVideoAttemptCallCount++;
    lastFallbackChapterContentId = chapterContentId;
    lastFallbackPosition = lastWatchPosition;
  }

  @override
  Future<CourseDto> getCourseDetail(String courseId) async {
    getCourseDetailCallCount++;
    if (detailToReturn != null) {
      return detailToReturn!;
    }
    return super.getCourseDetail(courseId);
  }

  @override
  Future<List<ChapterDto>> getChapters(String courseId,
      {String? parentId}) async {
    getChaptersCallCount++;
    return super.getChapters(courseId, parentId: parentId);
  }

  @override
  Future<LessonDto> getLessonDetail(String lessonId) async {
    getLessonDetailCallCount++;
    if (lessonToReturn != null) {
      return lessonToReturn!;
    }
    return super.getLessonDetail(lessonId);
  }

  @override
  Future<LessonDto> getLiveClassDetail(String id) async {
    getLiveClassDetailCallCount++;
    if (liveClassToReturn != null) {
      return liveClassToReturn!;
    }
    return super.getLiveClassDetail(id);
  }
}
