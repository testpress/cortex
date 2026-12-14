import 'package:flutter_test/flutter_test.dart';
import 'package:core/data/data.dart';
import 'package:drift/native.dart';
import 'package:exams/repositories/exam_repository.dart';

class _FakeDataSource extends Fake implements DataSource {
  final AttemptDto createdAttempt;
  final AttemptDto endedAttempt;
  final bool throwOnEndExam;
  final bool throwOnTriggerPdf;

  String? endedId;
  bool? endedIsContentExam;
  String? triggeredPdfAttemptId;

  _FakeDataSource({
    required this.createdAttempt,
    required this.endedAttempt,
    this.throwOnEndExam = false,
    this.throwOnTriggerPdf = false,
  });

  @override
  Future<List<AttemptDto>> getAttempts(String attemptsUrl) async => const [];

  @override
  Future<AttemptDto> createAttempt(
    String attemptsUrl, {
    Map<String, dynamic>? data,
  }) async => createdAttempt;

  @override
  Future<AttemptDto> createContentAttempt(
    String contentAttemptsUrl, {
    Map<String, dynamic>? data,
  }) async => createdAttempt;

  @override
  Future<List<QuestionDto>> getQuestions(String attemptId) async => const [];

  @override
  Future<AttemptDto> sendHeartbeat(String attemptId) async => createdAttempt;

  @override
  Future<AttemptDto> endExam(
    String attemptId, {
    bool isContentExam = false,
  }) async {
    endedId = attemptId;
    endedIsContentExam = isContentExam;
    if (throwOnEndExam) {
      throw Exception('End exam failed');
    }
    return endedAttempt;
  }

  @override
  Future<void> triggerAttemptPdf(String attemptId) async {
    triggeredPdfAttemptId = attemptId;
    if (throwOnTriggerPdf) {
      throw Exception('PDF generation disabled');
    }
  }
}

class _FakeSentryService extends Fake implements SentryService {
  final List<({dynamic exception, AppErrorLevel? level})> captured = [];

  @override
  Future<void> captureException(
    dynamic exception, {
    Map<String, dynamic>? contexts,
    AppErrorLevel? level,
    dynamic stackTrace,
    Map<String, String>? tags,
    bool bypassFilter = false,
  }) async {
    captured.add((exception: exception, level: level));
  }
}

void main() {
  late AppDatabase db;
  late _FakeSentryService fakeSentry;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    fakeSentry = _FakeSentryService();
  });

  tearDown(() async {
    await db.close();
  });

  ExamDto buildExam() => const ExamDto(
    id: 'exam-1',
    title: 'Current Affairs Test',
    duration: '00:30:00',
    questionCount: 10,
    attemptsUrl: 'https://example.com/api/v2.3/contents/123/attempts/',
  );

  test(
    'endExam triggers attempt PDF with activeId after ending content exam',
    () async {
      const attempt = AttemptDto(
        id: 555,
        contentAttemptId: 888,
        state: 'Running',
        remainingTime: '00:30:00',
      );
      const completedAttempt = AttemptDto(
        id: 555,
        contentAttemptId: 888,
        state: 'Completed',
      );
      final dataSource = _FakeDataSource(
        createdAttempt: attempt,
        endedAttempt: completedAttempt,
      );

      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      final exam = buildExam();
      await repo.startCourseLinkedExam(exam, exam.attemptsUrl);
      await repo.endExam();
      await Future<void>.delayed(Duration.zero);

      expect(dataSource.endedId, '888');
      expect(dataSource.endedIsContentExam, isTrue);
      expect(dataSource.triggeredPdfAttemptId, '555');
      expect(repo.state.status, ExamAttemptStatus.completed);
      expect(fakeSentry.captured, isEmpty);
    },
  );

  test(
    'endExam still completes and logs warning when triggerAttemptPdf throws',
    () async {
      const attempt = AttemptDto(
        id: 777,
        contentAttemptId: 999,
        state: 'Running',
        remainingTime: '00:30:00',
      );
      const completedAttempt = AttemptDto(
        id: 777,
        contentAttemptId: 999,
        state: 'Completed',
      );
      final dataSource = _FakeDataSource(
        createdAttempt: attempt,
        endedAttempt: completedAttempt,
        throwOnTriggerPdf: true,
      );

      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      final exam = buildExam();
      await repo.startCourseLinkedExam(exam, exam.attemptsUrl);
      await repo.endExam();
      await Future<void>.delayed(Duration.zero);

      expect(dataSource.triggeredPdfAttemptId, '777');
      expect(repo.state.status, ExamAttemptStatus.completed);
      expect(fakeSentry.captured, hasLength(1));
      expect(fakeSentry.captured.first.level, AppErrorLevel.warning);
    },
  );

  test(
    'endExam does not trigger attempt PDF when endExam itself fails',
    () async {
      const attempt = AttemptDto(
        id: 555,
        contentAttemptId: 888,
        state: 'Running',
        remainingTime: '00:30:00',
      );
      const completedAttempt = AttemptDto(
        id: 555,
        contentAttemptId: 888,
        state: 'Completed',
      );
      final dataSource = _FakeDataSource(
        createdAttempt: attempt,
        endedAttempt: completedAttempt,
        throwOnEndExam: true,
      );

      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      final exam = buildExam();
      await repo.startCourseLinkedExam(exam, exam.attemptsUrl);
      await repo.endExam();

      expect(dataSource.triggeredPdfAttemptId, isNull);
      expect(repo.state.status, ExamAttemptStatus.error);
      expect(fakeSentry.captured, hasLength(1));
    },
  );

  test(
    'endExam triggers attempt PDF with attemptId for non-content exam',
    () async {
      const attempt = AttemptDto(
        id: 321,
        state: 'Running',
        remainingTime: '00:30:00',
      );
      const completedAttempt = AttemptDto(id: 321, state: 'Completed');
      final dataSource = _FakeDataSource(
        createdAttempt: attempt,
        endedAttempt: completedAttempt,
      );

      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startCustomExam(attempt);
      await repo.endExam();
      await Future<void>.delayed(Duration.zero);

      expect(dataSource.endedId, '321');
      expect(dataSource.endedIsContentExam, isFalse);
      expect(dataSource.triggeredPdfAttemptId, '321');
      expect(repo.state.status, ExamAttemptStatus.completed);
      expect(fakeSentry.captured, isEmpty);
    },
  );
}
