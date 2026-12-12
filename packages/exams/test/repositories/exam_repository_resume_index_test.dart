import 'package:core/data/data.dart';
import 'package:drift/native.dart';
import 'package:exams/repositories/exam_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDataSource extends Fake implements DataSource {
  final List<AttemptDto> attempts;
  final List<QuestionDto> questions;

  _FakeDataSource({required this.attempts, required this.questions});

  @override
  Future<List<AttemptDto>> getAttempts(String attemptsUrl) async => attempts;

  @override
  Future<List<QuestionDto>> getQuestions(String attemptId) async => questions;

  @override
  Future<AttemptDto> sendHeartbeat(String attemptId) async => attempts.first;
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
}
