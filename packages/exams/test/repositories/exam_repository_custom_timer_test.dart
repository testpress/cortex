import 'package:flutter_test/flutter_test.dart';
import 'package:core/data/data.dart';
import 'package:exams/repositories/exam_repository.dart';

class _FakeAppDatabase extends Fake implements AppDatabase {
  final Set<String> _quizAttemptIds = <String>{};

  @override
  Future<bool> isQuizModeAttempt(String attemptId) async =>
      _quizAttemptIds.contains(attemptId);

  @override
  Future<void> setQuizModeAttempt(String attemptId) async {
    _quizAttemptIds.add(attemptId);
  }
}

class _FakeCustomTimerDataSource extends Fake implements DataSource {
  _FakeCustomTimerDataSource({
    this.heartbeatAttempt,
    this.createdAttempt,
    this.startedAttempt,
    this.throwOnStartAttempt = false,
  });

  AttemptDto? heartbeatAttempt;
  AttemptDto? createdAttempt;
  AttemptDto? startedAttempt;
  bool throwOnStartAttempt;
  int heartbeatCalls = 0;
  int startAttemptCalls = 0;

  @override
  Future<List<AttemptDto>> getAttempts(String attemptsUrl) async => const [];

  @override
  Future<AttemptDto> createAttempt(
    String attemptsUrl, {
    Map<String, dynamic>? data,
  }) async => createdAttempt ?? heartbeatAttempt!;

  @override
  Future<AttemptDto> startAttempt(String attemptId) async {
    startAttemptCalls++;
    if (throwOnStartAttempt) {
      throw Exception('Start attempt failed');
    }
    if (startedAttempt != null) return startedAttempt!;
    if (heartbeatAttempt != null) return heartbeatAttempt!;
    throw Exception('No started attempt');
  }

  @override
  Future<List<QuestionDto>> getQuestions(String attemptId) async => const [];

  @override
  Future<AttemptDto> sendHeartbeat(String attemptId) async {
    heartbeatCalls++;
    if (heartbeatAttempt != null) return heartbeatAttempt!;
    throw Exception('No heartbeat');
  }
}

class _FakeSentryService extends Fake implements SentryService {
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
  late _FakeAppDatabase db;
  late _FakeSentryService fakeSentry;

  setUp(() {
    db = _FakeAppDatabase();
    fakeSentry = _FakeSentryService();
  });

  test(
    'startCustomExam in regular mode sets duration and ticks countdown timer',
    () async {
      const attempt = AttemptDto(
        id: 1,
        userExamId: 134,
        state: 'Running',
        remainingTime: '00:10:00',
        totalQuestions: 10,
      );
      final dataSource = _FakeCustomTimerDataSource(heartbeatAttempt: attempt);
      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startCustomExam(attempt, isQuizMode: false);

      expect(repo.state.status, ExamAttemptStatus.inProgress);
      expect(repo.state.isQuizMode, isFalse);
      expect(repo.state.exam?.duration, '00:10:00');
      expect(repo.state.remainingSeconds, 600);

      await Future<void>.delayed(const Duration(milliseconds: 1150));
      expect(repo.state.remainingSeconds, lessThan(600));
    },
  );

  test(
    'startCustomExam refreshes remainingTime from heartbeat when resumed with 00:00:00',
    () async {
      const initialAttempt = AttemptDto(
        id: 1,
        userExamId: 134,
        state: 'Running',
        remainingTime: '00:00:00',
        totalQuestions: 10,
      );
      const refreshedAttempt = AttemptDto(
        id: 134,
        userExamId: 134,
        state: 'Running',
        remainingTime: '00:08:30',
        totalQuestions: 10,
      );
      final dataSource = _FakeCustomTimerDataSource(
        heartbeatAttempt: refreshedAttempt,
      );
      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startCustomExam(initialAttempt, isQuizMode: false);

      expect(dataSource.heartbeatCalls, greaterThanOrEqualTo(1));
      expect(repo.state.remainingSeconds, 510);
      expect(repo.state.exam?.duration, '00:08:30');
    },
  );

  test(
    'startCustomExam in quiz mode does not start countdown or heartbeat',
    () async {
      const attempt = AttemptDto(
        id: 2,
        userExamId: 200,
        state: 'Running',
        remainingTime: '00:10:00',
        totalQuestions: 10,
        attemptType: 1,
      );
      final dataSource = _FakeCustomTimerDataSource(heartbeatAttempt: attempt);
      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startCustomExam(attempt, isQuizMode: true);

      expect(repo.state.isQuizMode, isTrue);
      expect(repo.state.remainingSeconds, 600);
      expect(dataSource.heartbeatCalls, 0);

      await Future<void>.delayed(const Duration(milliseconds: 1150));
      expect(repo.state.remainingSeconds, 600);
    },
  );

  test(
    'startCustomExam in timed mode leaves attempt active when remainingTime stays zero',
    () async {
      const zeroAttempt = AttemptDto(
        id: 3,
        userExamId: 300,
        state: 'Running',
        remainingTime: '00:00:00',
        totalQuestions: 10,
        attemptType: AttemptDto.attemptTypeRegular,
      );
      final dataSource = _FakeCustomTimerDataSource(
        heartbeatAttempt: zeroAttempt,
      );
      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startCustomExam(zeroAttempt, isQuizMode: false);

      expect(repo.state.status, ExamAttemptStatus.inProgress);
      expect(repo.state.isQuizMode, isFalse);
      expect(repo.state.remainingSeconds, 0);
      expect(dataSource.heartbeatCalls, 1);
    },
  );

  test(
    'startCustomExam parses two-part MM:SS remainingTime strings accurately',
    () async {
      const attempt = AttemptDto(
        id: 4,
        userExamId: 400,
        state: 'Running',
        remainingTime: '18:32',
        totalQuestions: 20,
      );
      final dataSource = _FakeCustomTimerDataSource(heartbeatAttempt: attempt);
      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startCustomExam(attempt, isQuizMode: false);

      expect(repo.state.remainingSeconds, 18 * 60 + 32);
      expect(repo.state.exam?.duration, '18:32');
      expect(dataSource.heartbeatCalls, 0);
      expect(dataSource.startAttemptCalls, 0);
    },
  );

  test(
    'startCustomExam refreshes null remainingTime from heartbeat and updates exam duration',
    () async {
      const nullAttempt = AttemptDto(
        id: 5,
        userExamId: 500,
        state: 'Running',
        remainingTime: null,
        totalQuestions: 10,
      );
      const refreshedAttempt = AttemptDto(
        id: 500,
        userExamId: 500,
        state: 'Running',
        remainingTime: '00:10:00',
        totalQuestions: 10,
      );
      final dataSource = _FakeCustomTimerDataSource(
        heartbeatAttempt: refreshedAttempt,
      );
      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startCustomExam(nullAttempt, isQuizMode: false);

      expect(dataSource.heartbeatCalls, 1);
      expect(repo.state.remainingSeconds, 600);
      expect(repo.state.exam?.duration, '00:10:00');
    },
  );

  test(
    'non-custom unlimited exam with 00:00:00 does not fire initial heartbeat',
    () async {
      const unlimitedExam = ExamDto(
        id: '99',
        title: 'Unlimited Regular Exam',
        duration: '00:00:00',
        questionCount: 5,
        attemptsUrl: '/attempts',
      );
      const unlimitedAttempt = AttemptDto(
        id: 6,
        userExamId: 600,
        state: 'Running',
        remainingTime: '00:00:00',
        totalQuestions: 5,
      );
      final dataSource = _FakeCustomTimerDataSource(
        createdAttempt: unlimitedAttempt,
        heartbeatAttempt: unlimitedAttempt,
      );
      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startStandaloneExam(unlimitedExam);

      expect(repo.state.status, ExamAttemptStatus.inProgress);
      expect(repo.state.remainingSeconds, 0);
      expect(dataSource.heartbeatCalls, 0);
    },
  );

  test(
    'non-custom exam with empty exam.duration keeps 3600s default fallback',
    () async {
      const emptyDurationExam = ExamDto(
        id: '100',
        title: 'Legacy Empty Duration Exam',
        duration: '',
        questionCount: 5,
        attemptsUrl: '/attempts',
      );
      const attempt = AttemptDto(
        id: 7,
        userExamId: 700,
        state: 'Running',
        remainingTime: null,
        totalQuestions: 5,
      );
      final dataSource = _FakeCustomTimerDataSource(
        createdAttempt: attempt,
        heartbeatAttempt: attempt,
      );
      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startStandaloneExam(emptyDurationExam);

      expect(repo.state.status, ExamAttemptStatus.inProgress);
      expect(repo.state.remainingSeconds, 3600);
      expect(repo.state.exam?.duration, '');
    },
  );

  test(
    'non-custom sectioned exam with empty section duration keeps 3600s default fallback',
    () async {
      const sectionedExam = ExamDto(
        id: '101',
        title: 'Legacy Sectioned Exam',
        duration: '',
        questionCount: 5,
        attemptsUrl: '/attempts',
      );
      const attempt = AttemptDto(
        id: 8,
        userExamId: 800,
        state: 'Running',
        remainingTime: null,
        totalQuestions: 5,
        sections: [
          SectionDto(
            id: 's1',
            name: 'Section 1',
            state: 'Running',
            duration: '',
            order: 1,
          ),
        ],
      );
      final dataSource = _FakeCustomTimerDataSource(
        createdAttempt: attempt,
        heartbeatAttempt: attempt,
      );
      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startStandaloneExam(sectionedExam);

      expect(repo.state.status, ExamAttemptStatus.inProgress);
      expect(repo.state.remainingSeconds, 3600);
    },
  );

  test(
    'startCustomExam with isResume calls startAttempt and skips initial heartbeat',
    () async {
      const pausedAttempt = AttemptDto(
        id: 9,
        userExamId: 900,
        state: 'Running',
        remainingTime: '00:08:30',
        totalQuestions: 10,
      );
      const startedAttempt = AttemptDto(
        id: 900,
        userExamId: 900,
        state: 'Running',
        remainingTime: '00:08:30',
        totalQuestions: 10,
      );
      final dataSource = _FakeCustomTimerDataSource(
        startedAttempt: startedAttempt,
        heartbeatAttempt: const AttemptDto(
          id: 900,
          userExamId: 900,
          state: 'Running',
          remainingTime: '00:05:00',
          totalQuestions: 10,
        ),
      );
      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startCustomExam(
        pausedAttempt,
        isQuizMode: false,
        isResume: true,
      );

      expect(dataSource.startAttemptCalls, 1);
      expect(dataSource.heartbeatCalls, 0);
      expect(repo.state.remainingSeconds, 510);
      expect(repo.state.exam?.duration, '00:08:30');
    },
  );

  test(
    'startCustomExam with isResume falls back cleanly when startAttempt fails',
    () async {
      const pausedAttempt = AttemptDto(
        id: 10,
        userExamId: 910,
        state: 'Running',
        remainingTime: '00:07:00',
        totalQuestions: 10,
      );
      final dataSource = _FakeCustomTimerDataSource(
        throwOnStartAttempt: true,
        heartbeatAttempt: pausedAttempt,
      );
      final repo = OnlineExamRepository(
        dataSource: dataSource,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startCustomExam(
        pausedAttempt,
        isQuizMode: false,
        isResume: true,
      );

      expect(dataSource.startAttemptCalls, 1);
      expect(dataSource.heartbeatCalls, 1);
      expect(repo.state.status, ExamAttemptStatus.inProgress);
      expect(repo.state.remainingSeconds, 420);
    },
  );
}
