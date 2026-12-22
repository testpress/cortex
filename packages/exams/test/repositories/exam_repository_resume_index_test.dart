import 'package:core/data/data.dart';
import 'package:drift/native.dart';
import 'package:exams/repositories/exam_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDataSource extends Fake implements DataSource {
  final List<AttemptDto> attempts;
  final List<QuestionDto> questions;
  final AttemptDto? heartbeatAttempt;
  final AttemptDto? resumedAttempt;
  final AttemptDto? createdAttempt;
  final List<String> timingCalls = [];
  final List<String> languageLookups = [];
  bool throwOnHeartbeat = false;
  bool throwOnSave = false;
  final submittedAnswers = <AnswerDto>[];

  _FakeDataSource({
    required this.attempts,
    required this.questions,
    this.heartbeatAttempt,
    this.resumedAttempt,
    this.createdAttempt,
  });

  @override
  Future<List<AttemptDto>> getAttempts(String attemptsUrl) async => attempts;

  @override
  Future<List<QuestionDto>> getQuestions(String attemptId) async => questions;

  @override
  Future<Map<String, String>> getExamLanguages(String examSlug) async {
    languageLookups.add(examSlug);
    return {};
  }

  @override
  Future<AttemptDto> createContentAttempt(
    String contentAttemptsUrl, {
    Map<String, dynamic>? data,
  }) async => createdAttempt ?? attempts.first;

  @override
  Future<AttemptDto> sendHeartbeat(String attemptId) async {
    timingCalls.add('heartbeat:$attemptId');
    if (throwOnHeartbeat) {
      throw Exception('heartbeat failed');
    }
    return heartbeatAttempt ?? attempts.first;
  }

  @override
  Future<QuizReviewResultDto?> submitAnswer(
    String attemptId,
    String questionId,
    AnswerDto answer,
  ) async {
    if (throwOnSave) throw StateError('Answer save failed');
    submittedAnswers.add(answer);
    return null;
  }

  @override
  Future<AttemptDto> startAttempt(String attemptId) async {
    timingCalls.add('start:$attemptId');
    return resumedAttempt ?? attempts.first;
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
  late AppDatabase db;
  late _FakeSentryService fakeSentry;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    fakeSentry = _FakeSentryService();
  });

  tearDown(() async {
    await db.close();
  });

  test('a failed quiz skip remains editable and can be retried', () async {
    const exam = ExamDto(
      id: 'exam',
      title: 'Quiz',
      duration: '00:10:00',
      questionCount: 1,
      attemptsUrl: '/attempts/',
      enableExplicitSkipOption: true,
    );
    const attempt = AttemptDto(
      id: 123,
      contentAttemptId: 456,
      state: 'Running',
    );
    final source = _FakeDataSource(
      attempts: [],
      createdAttempt: attempt,
      heartbeatAttempt: attempt,
      questions: const [
        QuestionDto(
          id: '11',
          text: 'Question',
          type: 'singleSelect',
          options: [],
          answerUrl: '',
        ),
      ],
    )..throwOnSave = true;
    final repository = OnlineExamRepository(
      dataSource: source,
      dbFuture: Future.value(db),
      sentryService: fakeSentry,
    );
    addTearDown(repository.dispose);
    await repository.startCourseLinkedExam(
      exam,
      '/attempts/',
      isQuizMode: true,
    );
    final answer = AnswerDto(
      questionId: '11',
      selectedOptions: [],
      explicitlySkipped: true,
    );

    await expectLater(
      repository.checkQuizAnswer('11', answer),
      throwsStateError,
    );
    expect(repository.state.checkedQuestions, isEmpty);
    expect(repository.state.answers['11']?.explicitlySkipped, isTrue);

    source.throwOnSave = false;
    await repository.checkQuizAnswer('11', answer);
    expect(repository.state.checkedQuestions, {'11'});
    expect(
      source.submittedAnswers.single.toJson()['explicitly_skipped'],
      isTrue,
    );
  });

  test('reuses known languages when starting and resuming an exam', () async {
    const exam = ExamDto(
      id: 'course-exam',
      slug: 'course-exam',
      title: 'Course exam',
      duration: '2:00:00',
      questionCount: 0,
      attemptsUrl: '/attempts/',
      languages: {'en': 'English'},
    );
    const attempt = AttemptDto(
      id: 123,
      contentAttemptId: 456,
      state: 'Running',
      remainingTime: '1:52:00',
    );
    final source = _FakeDataSource(
      attempts: [],
      questions: [],
      createdAttempt: attempt,
      heartbeatAttempt: attempt,
    );
    final repo = OnlineExamRepository(
      dataSource: source,
      dbFuture: Future.value(db),
      sentryService: fakeSentry,
    );
    addTearDown(repo.dispose);

    await repo.startCourseLinkedExam(exam, exam.attemptsUrl);
    await repo.pauseExam();
    repo.reset();
    source.attempts.add(attempt);
    await repo.startCourseLinkedExam(exam, exam.attemptsUrl);

    expect(repo.state.status, ExamAttemptStatus.inProgress);
    expect(source.languageLookups, isEmpty);
  });

  for (final continuousTimer in [true, false, null]) {
    test('pauses and resumes with continuous timer $continuousTimer', () async {
      ExamDto exam({required int pausedAttemptsCount}) => ExamDto.fromJson({
        'id': 'course-exam',
        'title': 'Course exam',
        'duration': '2:00:00',
        'attempts_url': '/attempts/',
        'paused_attempts_count': pausedAttemptsCount,
        'enforce_continuous_timer': ?continuousTimer,
      });
      const attempt = AttemptDto(
        id: 123,
        contentAttemptId: 456,
        state: 'Running',
        remainingTime: '1:52:00',
      );
      final source = _FakeDataSource(
        attempts: [],
        questions: [],
        createdAttempt: attempt,
        heartbeatAttempt: attempt.copyWith(remainingTime: '1:40:00'),
        resumedAttempt: const AttemptDto(
          id: 123,
          state: 'Running',
          remainingTime: '1:52:00',
        ),
      );
      final repo = OnlineExamRepository(
        dataSource: source,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startCourseLinkedExam(
        exam(pausedAttemptsCount: 0),
        '/attempts/',
      );
      await repo.pauseExam();
      repo.reset();
      source.attempts.add(attempt);
      await repo.startCourseLinkedExam(
        exam(pausedAttemptsCount: continuousTimer == true ? 1 : 0),
        '/attempts/',
      );

      expect(repo.state.status, ExamAttemptStatus.inProgress);
      expect(repo.state.attempt?.contentAttemptId, 456);
      if (continuousTimer != true) {
        expect(source.timingCalls, ['heartbeat:123', 'start:123']);
        expect(
          repo.state.remainingSeconds,
          const Duration(minutes: 112).inSeconds,
        );
      } else {
        expect(source.timingCalls, ['heartbeat:123']);
        expect(
          repo.state.remainingSeconds,
          const Duration(minutes: 100).inSeconds,
        );
      }
    });
  }

  test(
    'resumes with attempt time when the active section has no timer',
    () async {
      const exam = ExamDto(
        id: 'exam-1',
        title: 'Sectioned Exam',
        duration: '2:00:00',
        questionCount: 0,
        attemptsUrl: '/attempts/',
        pausedAttemptsCount: 1,
      );
      const attempt = AttemptDto(
        id: 1,
        state: 'Running',
        remainingTime: '1:57:25',
        sections: [
          SectionDto(id: '0', name: 'General', state: 'Running', order: 0),
        ],
      );
      final repo = OnlineExamRepository(
        dataSource: _FakeDataSource(
          attempts: [attempt],
          questions: [],
          resumedAttempt: attempt.copyWith(remainingTime: '1:57:12'),
        ),
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startCourseLinkedExam(exam, exam.attemptsUrl);

      expect(repo.state.status, ExamAttemptStatus.inProgress);
      expect(
        repo.state.remainingSeconds,
        const Duration(hours: 1, minutes: 57, seconds: 12).inSeconds,
      );
    },
  );

  test(
    'resumes at the sorted index of lastViewedQuestionId when API questions are interleaved across sections',
    () async {
      const sections = [
        SectionDto(
          id: '0',
          name: 'English',
          state: 'Running',
          order: 0,
          infoId: '100',
          questionsCount: 3,
        ),
        SectionDto(
          id: '1',
          name: 'Math',
          state: 'Not Started',
          order: 1,
          infoId: '200',
          questionsCount: 3,
        ),
      ];

      // Interleaved order from API: Sec1-Q1, Sec2-Q1, Sec1-Q2, Sec2-Q2, Sec1-Q3, Sec2-Q3.
      // Sec1-Q3 ('q-1-3') is at raw index 4, but after sorting by section order
      // it moves to index 2.
      const interleavedQuestions = [
        QuestionDto(
          id: 'q-1-1',
          text: 'S1 Q1',
          type: 'single',
          options: [],
          answerUrl: '',
          order: 1,
          sectionId: '100',
        ),
        QuestionDto(
          id: 'q-2-1',
          text: 'S2 Q1',
          type: 'single',
          options: [],
          answerUrl: '',
          order: 1,
          sectionId: '200',
        ),
        QuestionDto(
          id: 'q-1-2',
          text: 'S1 Q2',
          type: 'single',
          options: [],
          answerUrl: '',
          order: 2,
          sectionId: '100',
        ),
        QuestionDto(
          id: 'q-2-2',
          text: 'S2 Q2',
          type: 'single',
          options: [],
          answerUrl: '',
          order: 2,
          sectionId: '200',
        ),
        QuestionDto(
          id: '103',
          text: 'S1 Q3',
          type: 'single',
          options: [],
          answerUrl: '',
          order: 3,
          sectionId: '100',
        ),
        QuestionDto(
          id: 'q-2-3',
          text: 'S2 Q3',
          type: 'single',
          options: [],
          answerUrl: '',
          order: 3,
          sectionId: '200',
        ),
      ];

      const attempt = AttemptDto(
        id: 1,
        state: 'Running',
        remainingTime: '0:30:00',
        totalQuestions: 6,
        sections: sections,
        lastViewedQuestionId: 103,
      );

      const exam = ExamDto(
        id: 'exam-1',
        title: 'Sectioned Exam',
        duration: '0:30:00',
        questionCount: 6,
        attemptsUrl: '/attempts/',
        pausedAttemptsCount: 1,
      );

      final repo = OnlineExamRepository(
        dataSource: _FakeDataSource(
          attempts: [attempt],
          questions: interleavedQuestions,
        ),
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startCourseLinkedExam(exam, exam.attemptsUrl);

      final state = repo.state;
      expect(state.status, ExamAttemptStatus.inProgress);
      expect(state.questions.map((q) => q.id).toList(), [
        'q-1-1',
        'q-1-2',
        '103',
        'q-2-1',
        'q-2-2',
        'q-2-3',
      ]);
      expect(state.currentQuestionIndex, 2);
      expect(state.questions[state.currentQuestionIndex].id, '103');
    },
  );

  test(
    'falls back to index 0 on non-sectioned resume when lastViewedQuestionId is unknown or null',
    () async {
      const questions = [
        QuestionDto(
          id: '201',
          text: 'Q1',
          type: 'single',
          options: [],
          answerUrl: '',
          order: 1,
        ),
        QuestionDto(
          id: '202',
          text: 'Q2',
          type: 'single',
          options: [],
          answerUrl: '',
          order: 2,
        ),
      ];

      for (final lastViewedId in [999999, null]) {
        final repo = OnlineExamRepository(
          dataSource: _FakeDataSource(
            attempts: [
              AttemptDto(
                id: 2,
                state: 'Running',
                remainingTime: '0:20:00',
                totalQuestions: 2,
                lastViewedQuestionId: lastViewedId,
              ),
            ],
            questions: questions,
          ),
          dbFuture: Future.value(db),
          sentryService: fakeSentry,
        );
        addTearDown(repo.dispose);

        await repo.startCourseLinkedExam(
          const ExamDto(
            id: 'exam-2',
            title: 'Normal Exam',
            duration: '0:20:00',
            questionCount: 2,
            attemptsUrl: '/attempts/',
            pausedAttemptsCount: 1,
          ),
          '/attempts/',
        );

        expect(repo.state.status, ExamAttemptStatus.inProgress);
        expect(repo.state.currentQuestionIndex, 0);
      }
    },
  );

  test(
    'pauseExam restarts countdown and rethrows when heartbeat fails',
    () async {
      const attempt = AttemptDto(
        id: 123,
        contentAttemptId: 456,
        state: 'Running',
        remainingTime: '0:10:00',
      );
      final source = _FakeDataSource(
        attempts: [],
        questions: [],
        createdAttempt: attempt,
      );
      final repo = OnlineExamRepository(
        dataSource: source,
        dbFuture: Future.value(db),
        sentryService: fakeSentry,
      );
      addTearDown(repo.dispose);

      await repo.startCourseLinkedExam(
        const ExamDto(
          id: 'course-exam',
          title: 'Course exam',
          duration: '0:10:00',
          questionCount: 0,
          attemptsUrl: '/attempts/',
        ),
        '/attempts/',
      );

      final initialSeconds = repo.state.remainingSeconds;
      source.throwOnHeartbeat = true;

      await expectLater(repo.pauseExam(), throwsException);

      // Countdown should be active again after pause failure.
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      expect(repo.state.remainingSeconds, lessThan(initialSeconds));
    },
  );
}
