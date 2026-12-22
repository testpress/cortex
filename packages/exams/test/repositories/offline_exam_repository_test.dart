import 'package:flutter_test/flutter_test.dart';
import 'package:core/data/data.dart';
import 'package:core/network/file_downloader.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:exams/repositories/exam_repository.dart';
import 'package:exams/repositories/offline_exam_repository.dart';

class FakeDataSource extends Fake implements DataSource {}

class FakeFileDownloader extends Fake implements FileDownloader {}

class FakeSentryService extends Fake implements SentryService {
  @override
  Future<void> captureException(
    dynamic exception, {
    Map<String, dynamic>? contexts,
    AppErrorLevel? level,
    dynamic stackTrace,
    Map<String, String>? tags,
    bool bypassFilter = false,
  }) async {}
}

void main() {
  late AppDatabase db;
  late FakeDataSource fakeApi;
  late FakeFileDownloader fakeFileDownloader;
  late FakeSentryService fakeSentry;
  late OfflineExamRepository repository;

  const contentId = 'test_content_123';
  final testExam = ExamDto(
    id: 'exam_123',
    title: 'Offline Test Exam',
    duration: '01:00:00',
    questionCount: 10,
    attemptsUrl: 'https://example.com/attempts',
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    fakeApi = FakeDataSource();
    fakeFileDownloader = FakeFileDownloader();
    fakeSentry = FakeSentryService();

    repository = OfflineExamRepository(
      db: db,
      api: fakeApi,
      fileDownloader: fakeFileDownloader,
      sentryService: fakeSentry,
      contentId: contentId,
    );
  });

  tearDown(() async {
    repository.reset();
    await db.close();
  });

  group('OfflineExamRepository startExam synced state guard', () {
    test(
      'startStandaloneExam on a download with status SYNCED emits error with offlineExamAlreadySynced',
      () async {
        await db.upsertDownload(
          OfflineExamDownloadsTableCompanion(
            id: const drift.Value(1),
            contentId: const drift.Value(contentId),
            examId: const drift.Value('exam_123'),
            title: const drift.Value('Offline Test Exam'),
            duration: const drift.Value('01:00:00'),
            questionCount: const drift.Value(10),
            questionsJson: const drift.Value('[]'),
            status: const drift.Value('SYNCED'),
            downloadedAt: drift.Value(DateTime.now()),
            syncedAt: drift.Value(DateTime.now()),
          ),
        );

        final states = <ExamAttemptState>[];
        final sub = repository.stateStream.listen(states.add);

        await repository.startStandaloneExam(testExam);
        await pumpEventQueue();

        expect(repository.state.status, ExamAttemptStatus.error);
        expect(
          repository.state.errorMessage,
          ExamErrorCodes.offlineExamAlreadySynced,
        );
        expect(states.map((s) => s.status), [
          ExamAttemptStatus.loading,
          ExamAttemptStatus.error,
        ]);
        expect(
          states.last.errorMessage,
          ExamErrorCodes.offlineExamAlreadySynced,
        );

        await sub.cancel();
      },
    );

    test(
      'startCourseLinkedExam on a download with status SYNCED emits error with offlineExamAlreadySynced',
      () async {
        await db.upsertDownload(
          OfflineExamDownloadsTableCompanion(
            id: const drift.Value(1),
            contentId: const drift.Value(contentId),
            examId: const drift.Value('exam_123'),
            title: const drift.Value('Offline Test Exam'),
            duration: const drift.Value('01:00:00'),
            questionCount: const drift.Value(10),
            questionsJson: const drift.Value('[]'),
            status: const drift.Value('SYNCED'),
            downloadedAt: drift.Value(DateTime.now()),
            syncedAt: drift.Value(DateTime.now()),
          ),
        );

        await repository.startCourseLinkedExam(
          testExam,
          'https://example.com/attempts',
        );

        expect(repository.state.status, ExamAttemptStatus.error);
        expect(
          repository.state.errorMessage,
          ExamErrorCodes.offlineExamAlreadySynced,
        );
      },
    );

    test(
      'startStandaloneExam when no download exists emits error with offlineDataNotFound',
      () async {
        await repository.startStandaloneExam(testExam);

        expect(repository.state.status, ExamAttemptStatus.error);
        expect(
          repository.state.errorMessage,
          ExamErrorCodes.offlineDataNotFound,
        );
      },
    );
  });

  test('restores a skip and saves subsequent offline edits in order', () async {
    await db.upsertDownload(
      OfflineExamDownloadsTableCompanion.insert(
        id: const drift.Value(1),
        contentId: contentId,
        examId: testExam.id,
        title: testExam.title,
        duration: testExam.duration,
        questionCount: 1,
        questionsJson: '[{"id":"11","type":"R","question_html":"Question"}]',
        enableExplicitSkipOption: const drift.Value(true),
        downloadedAt: DateTime.now(),
      ),
    );
    await repository.startStandaloneExam(testExam);
    expect(repository.state.exam?.enableExplicitSkipOption, isTrue);
    await repository.submitAnswer(
      '11',
      AnswerDto(questionId: '11', selectedOptions: [], explicitlySkipped: true),
    );

    repository.reset();
    await repository.startStandaloneExam(testExam);
    expect(repository.state.answers['11']?.explicitlySkipped, isTrue);

    final clear = repository.submitAnswer(
      '11',
      AnswerDto(
        questionId: '11',
        selectedOptions: [],
        explicitlySkipped: false,
      ),
    );
    final replace = repository.submitAnswer(
      '11',
      AnswerDto(
        questionId: '11',
        selectedOptions: ['21'],
        explicitlySkipped: false,
      ),
    );
    await repository.endExam();
    await Future.wait([clear, replace]);

    final saved = (await db.getAnswersForDownload(1)).single;
    expect(saved.explicitlySkipped, isFalse);
    expect(saved.selectedChoices, '["21"]');
  });

  group('OfflineExamRepository endExam course progress update', () {
    test(
      'endExam marks lesson completed and updates course progress',
      () async {
        await db.upsertCourses([
          CoursesTableCompanion.insert(
            id: 'course_1',
            title: 'Test Course',
            colorIndex: 0,
            chapterCount: 1,
            totalContents: const drift.Value(4),
            completedLessons: const drift.Value(1),
            progress: const drift.Value(25.0),
          ),
        ]);
        await db.upsertLessons([
          LessonsTableCompanion.insert(
            id: contentId,
            chapterId: 'chapter_1',
            courseId: const drift.Value('course_1'),
            title: 'Offline Test Exam',
            type: LessonType.assessment.name,
            duration: '01:00:00',
            orderIndex: 0,
            progressStatus: drift.Value(LessonProgressStatus.notStarted.name),
          ),
        ]);
        await db.upsertDownload(
          OfflineExamDownloadsTableCompanion(
            id: const drift.Value(1),
            contentId: const drift.Value(contentId),
            examId: const drift.Value('exam_123'),
            title: const drift.Value('Offline Test Exam'),
            duration: const drift.Value('01:00:00'),
            questionCount: const drift.Value(10),
            questionsJson: const drift.Value('[]'),
            status: const drift.Value('DOWNLOADED'),
            downloadedAt: drift.Value(DateTime.now()),
          ),
        );

        await repository.endExam();

        expect(repository.state.status, ExamAttemptStatus.completed);
        final lesson = await db.getLessonById(contentId);
        expect(lesson?.progressStatus, LessonProgressStatus.completed.name);

        final courses = await db.watchAllCourses().first;
        expect(courses.single.completedLessons, 2);
        expect(courses.single.progress, 50.0);
      },
    );
  });

  test('OfflineExamDownloadMapper.toLessonDto maps skip option and URLs', () {
    final withSkip = OfflineExamDownloadsTableData(
      id: 1,
      contentId: 'c1',
      examId: 'e1',
      title: 'Offline Exam',
      duration: '00:30:00',
      questionCount: 5,
      markPerQuestion: '2',
      enableExplicitSkipOption: true,
      questionsJson: '[]',
      downloadedAt: DateTime(2026),
      status: 'DOWNLOADED',
      elapsedSeconds: 0,
    );
    final lesson = withSkip.toLessonDto();
    expect(lesson.id, 'c1');
    expect(lesson.attemptsUrl, ApiEndpoints.lessonAttempts('c1'));
    expect(lesson.exam?.id, 'e1');
    expect(lesson.exam?.enableExplicitSkipOption, isTrue);

    final withoutSkip = withSkip.copyWith(
      enableExplicitSkipOption: const drift.Value(null),
    );
    expect(withoutSkip.toLessonDto().exam?.enableExplicitSkipOption, isFalse);
  });
}
