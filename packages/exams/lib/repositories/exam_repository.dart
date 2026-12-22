import 'dart:async';
import 'dart:developer' as dev;
import 'dart:io';
import 'package:core/data/data.dart';
import 'package:core/utils/time_formatter.dart';

import 'package:flutter/foundation.dart';

enum ExamAttemptStatus {
  idle,
  loading,
  instructions,
  inProgress,
  submitting,
  completed,
  error,
}

class ExamErrorCodes {
  static const String offlineDataNotFound = 'error_offline_data_not_found';
  static const String offlineExamAlreadySynced =
      'error_offline_exam_already_synced';
}

class ExamAttemptState {
  final ExamAttemptStatus status;
  final ExamDto? exam;
  final AttemptDto? attempt;
  final List<SectionDto> sections;
  final int currentSectionIndex;
  final List<QuestionDto> questions;
  final Set<String> questionLanguages;
  final int currentQuestionIndex;
  final Map<String, AnswerDto> answers;
  final Set<String> checkedQuestions;
  final Map<String, QuizReviewResultDto> quizReviews;
  final Set<String> reportedQuestions;
  final int remainingSeconds;
  final bool isQuizMode;
  final String? errorMessage;

  const ExamAttemptState({
    this.status = ExamAttemptStatus.idle,
    this.exam,
    this.attempt,
    this.sections = const [],
    this.currentSectionIndex = 0,
    this.questions = const [],
    this.questionLanguages = const {},
    this.currentQuestionIndex = 0,
    this.answers = const {},
    this.checkedQuestions = const {},
    this.quizReviews = const {},
    this.reportedQuestions = const {},
    this.remainingSeconds = 0,
    this.isQuizMode = false,
    this.errorMessage,
  });

  ExamAttemptState copyWith({
    ExamAttemptStatus? status,
    ExamDto? exam,
    AttemptDto? attempt,
    List<SectionDto>? sections,
    int? currentSectionIndex,
    List<QuestionDto>? questions,
    Set<String>? questionLanguages,
    int? currentQuestionIndex,
    Map<String, AnswerDto>? answers,
    Set<String>? checkedQuestions,
    Map<String, QuizReviewResultDto>? quizReviews,
    Set<String>? reportedQuestions,
    int? remainingSeconds,
    bool? isQuizMode,
    String? errorMessage,
  }) {
    return ExamAttemptState(
      status: status ?? this.status,
      exam: exam ?? this.exam,
      attempt: attempt ?? this.attempt,
      sections: sections ?? this.sections,
      currentSectionIndex: currentSectionIndex ?? this.currentSectionIndex,
      questions: questions ?? this.questions,
      questionLanguages: questionLanguages ?? this.questionLanguages,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      checkedQuestions: checkedQuestions ?? this.checkedQuestions,
      quizReviews: quizReviews ?? this.quizReviews,
      reportedQuestions: reportedQuestions ?? this.reportedQuestions,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isQuizMode: isQuizMode ?? this.isQuizMode,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

abstract class ExamRepository {
  Stream<ExamAttemptState> get stateStream;
  Stream<ExamAttemptState> watchState();
  ExamAttemptState get state;

  void reset();
  Future<List<AttemptDto>> getAttempts(String attemptsUrl);
  Future<void> startStandaloneExam(
    ExamDto exam, {
    bool isQuizMode = false,
    bool isPartial = false,
    bool isCustomTest = false,
  });
  Future<void> startCourseLinkedExam(
    ExamDto exam,
    String contentAttemptsUrl, {
    bool isQuizMode = false,
    bool isPartial = false,
    bool isCustomTest = false,
  });
  Future<void> startCustomExam(
    AttemptDto attempt, {
    bool isCustomTest = true,
    bool isQuizMode = false,
    bool isResume = false,
  });
  Future<void> stopCountdown();
  void stopHeartbeat();

  Future<void> switchSection(int index);
  Future<void> reloadAnswerFiles(QuestionDto question);
  Future<String> uploadAnswerFile(File file);
  Future<void> submitAnswer(String questionId, AnswerDto answer);
  void updateLocalAnswer(String questionId, AnswerDto answer);
  Future<void> checkQuizAnswer(String questionId, AnswerDto answer);
  void updateShortText(String questionId, String text);
  void updateEssayText(String questionId, String text);
  void markQuestionAsChecked(String questionId);
  Future<void> endExam();
  Future<void> pauseExam();

  Future<bool> getExamShowAnalytics(String contentId);
  Future<List<ReviewItemDto>> getReviewItems(String reviewUrl);
  Future<List<SubjectAnalyticsDto>> getSubjectAnalytics(String analyticsUrl);

  Future<void> reportQuestion({
    required String questionId,
    required int type,
    String? description,
    int? examId,
  });
}

class OnlineExamRepository implements ExamRepository {
  final DataSource _dataSource;
  final Future<AppDatabase> _dbFuture;
  final SentryService _sentryService;
  Timer? _heartbeatTimer;
  Future<void>? _heartbeatRequest;
  final _stateController = StreamController<ExamAttemptState>.broadcast();
  ExamAttemptState _currentState = const ExamAttemptState();

  final Map<String, Timer> _submitTimers = {};
  final Map<String, AnswerDto> _pendingAnswers = {};
  // Tracks active answer requests so pauseExam can await them before the final heartbeat.
  final Map<(String, String), Future<void>> _inFlightAnswers = {};
  final Map<String, List<QuestionDto>> _sectionQuestionsCache = {};

  OnlineExamRepository({
    required DataSource dataSource,
    required Future<AppDatabase> dbFuture,
    required SentryService sentryService,
  }) : _dataSource = dataSource,
       _dbFuture = dbFuture,
       _sentryService = sentryService;

  @override
  Future<List<AttemptDto>> getAttempts(String attemptsUrl) async {
    return _dataSource.getAttempts(attemptsUrl);
  }

  @override
  Stream<ExamAttemptState> get stateStream => _stateController.stream;
  @override
  Stream<ExamAttemptState> watchState() async* {
    yield _currentState;
    yield* _stateController.stream;
  }

  @override
  ExamAttemptState get state => _currentState;

  Future<void> _saveAnswer(
    String attemptId,
    String questionId,
    AnswerDto answer,
  ) async {
    final key = (attemptId, questionId);
    final previous = _inFlightAnswers[key];
    final request = () async {
      await previous;
      await _dataSource.submitAnswer(attemptId, questionId, answer);
    }();
    final completion = request.then<void>((_) {}, onError: (Object _) {});
    _inFlightAnswers[key] = completion;
    try {
      await request;
    } finally {
      if (identical(_inFlightAnswers[key], completion)) {
        _inFlightAnswers.remove(key);
      }
    }
  }

  Future<void> _flushPendingAnswers() async {
    final futures = <Future<void>>[];

    final timers = Map<String, Timer>.from(_submitTimers);
    final pending = Map<String, AnswerDto>.from(_pendingAnswers);

    for (final timer in timers.values) {
      timer.cancel();
    }
    _submitTimers.clear();
    _pendingAnswers.clear();

    final attemptId = _currentState.attempt?.activeId?.toString();
    if (attemptId == null) {
      return;
    }

    for (final entry in pending.entries) {
      final questionId = entry.key;
      final answer = entry.value;
      futures.add(
        _saveAnswer(attemptId, questionId, answer).catchError((e, stackTrace) {
          _sentryService.captureException(e, stackTrace: stackTrace);
          if (kDebugMode) {
            dev.log(
              'Failed to flush answer for $questionId',
              name: 'ExamRepository',
              error: e,
              stackTrace: stackTrace,
            );
          }
        }),
      );
    }

    if (futures.isNotEmpty) {
      await Future.wait(futures);
    }
  }

  @override
  void reset() {
    _flushPendingAnswers().catchError((e) {});
    stopHeartbeat();
    stopCountdown();
    _sectionQuestionsCache.clear();
    _emit(const ExamAttemptState());
  }

  // ─── Real-time Attempt Management ──────────────────────────────────────────

  bool _shouldCheckExistingAttempts(
    ExamDto exam, {
    required bool isQuizMode,
    required bool isCustomTest,
    required bool isPartial,
  }) =>
      exam.pausedAttemptsCount > 0 ||
      (exam.pausesTimer && !isQuizMode && !isCustomTest && !isPartial);

  @override
  Future<void> startStandaloneExam(
    ExamDto exam, {
    bool isQuizMode = false,
    bool isPartial = false,
    bool isCustomTest = false,
  }) async {
    _emit(ExamAttemptState(status: ExamAttemptStatus.loading, exam: exam));
    try {
      if (_shouldCheckExistingAttempts(
        exam,
        isQuizMode: isQuizMode,
        isCustomTest: isCustomTest,
        isPartial: isPartial,
      )) {
        final attempts = await _dataSource.getAttempts(exam.attemptsUrl);
        if (attempts.isEmpty) {
          final attempt = await _dataSource.createAttempt(
            exam.attemptsUrl,
            data: (isQuizMode || isPartial)
                ? {
                    if (isQuizMode) 'attempt_type': 1,
                    if (isPartial) 'is_partial': true,
                  }
                : null,
          );
          if (isQuizMode) {
            final db = await _dbFuture;
            await db.setQuizModeAttempt(attempt.activeId!.toString());
          }
          await _initializeAttempt(
            exam,
            attempt,
            isQuizMode: isQuizMode,
            isCustomTest: isCustomTest,
          );
        } else {
          final runningAttempt = attempts
              .where((a) => a.state == 'Running')
              .firstOrNull;
          if (runningAttempt != null) {
            await _initializeAttempt(
              exam,
              runningAttempt,
              isResume: true,
              isQuizMode: isQuizMode,
            );
          } else {
            final newAttempt = await _dataSource.createAttempt(
              exam.attemptsUrl,
              data: (isQuizMode || isPartial)
                  ? {
                      if (isQuizMode) 'attempt_type': 1,
                      if (isPartial) 'is_partial': true,
                    }
                  : null,
            );
            if (isQuizMode) {
              final db = await _dbFuture;
              await db.setQuizModeAttempt(newAttempt.activeId!.toString());
            }
            await _initializeAttempt(
              exam,
              newAttempt,
              isQuizMode: isQuizMode,
              isCustomTest: isCustomTest,
            );
          }
        }
      } else {
        final attempt = await _dataSource.createAttempt(
          exam.attemptsUrl,
          data: (isQuizMode || isPartial)
              ? {
                  if (isQuizMode) 'attempt_type': 1,
                  if (isPartial) 'is_partial': true,
                }
              : null,
        );
        if (isQuizMode) {
          final db = await _dbFuture;
          await db.setQuizModeAttempt(attempt.activeId!.toString());
        }
        await _initializeAttempt(
          exam,
          attempt,
          isQuizMode: isQuizMode,
          isCustomTest: isCustomTest,
        );
      }
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      final msg = e is ApiException ? e.message : e.toString();
      _emit(
        ExamAttemptState(
          status: ExamAttemptStatus.error,
          exam: exam,
          errorMessage: msg,
        ),
      );
    }
  }

  @override
  Future<void> startCourseLinkedExam(
    ExamDto exam,
    String contentAttemptsUrl, {
    bool isQuizMode = false,
    bool isPartial = false,
    bool isCustomTest = false,
  }) async {
    _emit(ExamAttemptState(status: ExamAttemptStatus.loading, exam: exam));
    try {
      // The attempts POST can reuse a running attempt even if the count is stale.
      if (_shouldCheckExistingAttempts(
        exam,
        isQuizMode: isQuizMode,
        isCustomTest: isCustomTest,
        isPartial: isPartial,
      )) {
        final attempts = await _dataSource.getAttempts(contentAttemptsUrl);
        if (attempts.isEmpty) {
          final attempt = await _dataSource.createContentAttempt(
            contentAttemptsUrl,
            data: (isQuizMode || isPartial)
                ? {
                    if (isQuizMode) 'attempt_type': 1,
                    if (isPartial) 'is_partial': true,
                  }
                : null,
          );
          if (isQuizMode) {
            final db = await _dbFuture;
            await db.setQuizModeAttempt(attempt.activeId!.toString());
          }
          await _initializeAttempt(
            exam,
            attempt,
            isQuizMode: isQuizMode,
            isCustomTest: isCustomTest,
          );
        } else {
          final runningAttempt = attempts
              .where((a) => a.state == 'Running')
              .firstOrNull;
          if (runningAttempt != null) {
            await _initializeAttempt(
              exam,
              runningAttempt,
              isResume: true,
              isQuizMode: isQuizMode,
            );
          } else {
            final newAttempt = await _dataSource.createContentAttempt(
              contentAttemptsUrl,
              data: (isQuizMode || isPartial)
                  ? {
                      if (isQuizMode) 'attempt_type': 1,
                      if (isPartial) 'is_partial': true,
                    }
                  : null,
            );
            if (isQuizMode) {
              final db = await _dbFuture;
              await db.setQuizModeAttempt(newAttempt.activeId!.toString());
            }
            await _initializeAttempt(
              exam,
              newAttempt,
              isQuizMode: isQuizMode,
              isCustomTest: isCustomTest,
            );
          }
        }
      } else {
        final attempt = await _dataSource.createContentAttempt(
          contentAttemptsUrl,
          data: (isQuizMode || isPartial)
              ? {
                  if (isQuizMode) 'attempt_type': 1,
                  if (isPartial) 'is_partial': true,
                }
              : null,
        );
        if (isQuizMode) {
          final db = await _dbFuture;
          await db.setQuizModeAttempt(attempt.activeId!.toString());
        }
        await _initializeAttempt(
          exam,
          attempt,
          isQuizMode: isQuizMode,
          isCustomTest: isCustomTest,
        );
      }
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      final msg = e is ApiException ? e.message : e.toString();
      _emit(
        ExamAttemptState(
          status: ExamAttemptStatus.error,
          exam: exam,
          errorMessage: msg,
        ),
      );
    }
  }

  @override
  Future<void> startCustomExam(
    AttemptDto attempt, {
    bool isCustomTest = true,
    bool isQuizMode = false,
    bool isResume = false,
  }) async {
    // Create a dummy ExamDto to satisfy the repository's internal state.
    // Custom exams don't have a backing ExamDto.
    ExamDto? dummyExam;
    try {
      final attemptId = attempt.activeId?.toString();
      if (attemptId == null) {
        throw ApiException('Invalid attempt: Missing activeId');
      }

      dummyExam = ExamDto(
        id: attemptId,
        title: 'Custom Exam',
        duration:
            attempt.remainingTime ?? '', // Empty duration hides the timer in UI
        questionCount: attempt.totalQuestions ?? 0,
        attemptsUrl: '', // Not used since we already have the attempt
      );

      _emit(
        ExamAttemptState(status: ExamAttemptStatus.loading, exam: dummyExam),
      );

      await _initializeAttempt(
        dummyExam,
        attempt,
        isResume: isResume,
        isQuizMode: isQuizMode || attempt.isQuizMode,
        isCustomTest: isCustomTest,
      );
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      final msg = e is ApiException ? e.message : e.toString();
      _emit(
        ExamAttemptState(
          status: ExamAttemptStatus.error,
          exam: dummyExam,
          errorMessage: msg,
        ),
      );
    }
  }

  Timer? _countdownTimer;

  Future<List<QuestionDto>> _loadQuestions(
    String attemptId,
    ExamDto exam, {
    required bool isResume,
  }) async {
    final cached = _sectionQuestionsCache[attemptId];
    if (!isResume && cached != null) return cached;
    final requests = await Future.wait([
      _dataSource.getQuestions(attemptId),
      _loadTranslations(attemptId, exam),
    ]);
    final questions = requests[0] as List<QuestionDto>;
    final translations = requests[1] as Map<String, QuestionDto>;
    final localized = [
      for (final question in questions)
        if (translations[question.id] case final variant?)
          question.copyWith(
            language: variant.language,
            translations: variant.translations,
          )
        else
          question,
    ];
    return _sectionQuestionsCache[attemptId] = localized;
  }

  Future<Map<String, QuestionDto>> _loadTranslations(
    String attemptId,
    ExamDto exam,
  ) async {
    try {
      final languages = exam.languages.isNotEmpty
          ? Future.value(exam.languages)
          : _dataSource.discoverExamLanguages(exam);
      return await languages
          .then<Map<String, QuestionDto>>((available) async {
            if (available.length < 2) return {};
            return _dataSource.getTranslatedAttemptQuestions(attemptId);
          })
          .timeout(const Duration(seconds: 10));
    } catch (error, stackTrace) {
      _sentryService.captureException(
        error,
        stackTrace: stackTrace,
        level: AppErrorLevel.warning,
      );
      return {};
    }
  }

  Future<void> _initializeAttempt(
    ExamDto exam,
    AttemptDto attempt, {
    bool isResume = false,
    bool isQuizMode = false,
    bool isCustomTest = false,
  }) async {
    AttemptDto currentAttempt = attempt;
    // Short-circuit: skip the DB read if the attempt or caller already tells us it's a quiz.
    // The DB check is only needed as a fallback when the backend drops attempt_type.
    final effectiveQuizMode = isResume
        ? (isQuizMode ||
              attempt.isQuizMode ||
              await _dbFuture.then(
                (db) => db.isQuizModeAttempt(attempt.activeId!.toString()),
              ))
        : isQuizMode;
    if (effectiveQuizMode) {
      final db = await _dbFuture;
      await db.setQuizModeAttempt(attempt.activeId!.toString());
    }
    final resumePausedTimer =
        isResume && !effectiveQuizMode && exam.pausesTimer;
    bool heartbeatFetched = false;
    if (resumePausedTimer) {
      try {
        final resumed = await _dataSource.startAttempt(
          attempt.activeId!.toString(),
        );
        currentAttempt = resumed.copyWith(
          contentAttemptId: attempt.contentAttemptId,
          remainingTime: resumed.remainingTime ?? attempt.remainingTime,
          sections: resumed.sections ?? attempt.sections,
        );
        heartbeatFetched = true;
      } catch (e, st) {
        // Older backends may fail /start/ when attempt.exam is null; fall back
        // to the supplied attempt + heartbeat so custom exams can still open.
        if (!isCustomTest) rethrow;
        _sentryService.captureException(
          e,
          stackTrace: st,
          level: AppErrorLevel.warning,
        );
      }
    }

    // If we are resuming and sections are missing, fetch the full details via heartbeat first.
    if (!heartbeatFetched &&
        !isCustomTest &&
        isResume &&
        (attempt.sections == null || attempt.sections!.isEmpty)) {
      try {
        final refreshed = await _dataSource.sendHeartbeat(
          attempt.activeId!.toString(),
        );
        currentAttempt = refreshed.copyWith(
          contentAttemptId: attempt.contentAttemptId,
          remainingTime: refreshed.remainingTime ?? attempt.remainingTime,
        );
        heartbeatFetched = true;
      } catch (e, st) {
        _sentryService.captureException(
          e,
          stackTrace: st,
          level: AppErrorLevel.warning,
        );
      }
    }

    // Non-custom attempts trigger on null remainingTime or resume; custom
    // attempts also trigger on empty/'00:00:00' remainingTime via
    // _remainingSecondsOrZero while keeping non-custom behavior unchanged.
    final Future<AttemptDto?> heartbeatFuture =
        (!effectiveQuizMode &&
            !heartbeatFetched &&
            (attempt.remainingTime == null ||
                (isCustomTest &&
                    _remainingSecondsOrZero(attempt.remainingTime) <= 0) ||
                isResume))
        ? _dataSource
              .sendHeartbeat(attempt.activeId!.toString())
              .then<AttemptDto?>((val) => val)
              .catchError((e, stackTrace) {
                _sentryService.captureException(
                  e,
                  stackTrace: stackTrace,
                  level: AppErrorLevel.warning,
                );
                if (kDebugMode) {
                  dev.log(
                    'Failed to fetch initial heartbeat remaining time',
                    name: 'ExamRepository',
                    error: e,
                  );
                }
                return null;
              })
        : Future.value(null);

    final List<SectionDto> sections = currentAttempt.sections ?? [];
    int remainingSeconds = 0;
    List<QuestionDto> questions = [];

    if (sections.isNotEmpty) {
      int activeIndex = sections.indexWhere((s) => s.state == 'Running');
      if (activeIndex == -1) activeIndex = 0;

      final activeSection = sections[activeIndex];

      final attemptIdStr = currentAttempt.activeId!.toString();

      final questionsFuture = _loadQuestions(
        attemptIdStr,
        exam,
        isResume: isResume,
      );
      // Await both operations concurrently
      final List<dynamic> results = await Future.wait([
        heartbeatFuture,
        questionsFuture,
      ]);
      final AttemptDto heartbeatAttempt =
          results[0] as AttemptDto? ?? currentAttempt;
      // Merge the heartbeat details while preserving the original attempt's context (like the course-linked endUrl).
      final AttemptDto updatedAttempt = currentAttempt.copyWith(
        contentAttemptId:
            currentAttempt.contentAttemptId ?? attempt.contentAttemptId,
        state: heartbeatAttempt.state,
        remainingTime: heartbeatAttempt.remainingTime,
        sections: heartbeatAttempt.sections,
        lastViewedQuestionId: heartbeatAttempt.lastViewedQuestionId,
        score: heartbeatAttempt.score,
        correctCount: heartbeatAttempt.correctCount,
        incorrectCount: heartbeatAttempt.incorrectCount,
      );
      final allQuestions = List<QuestionDto>.from(
        results[1] as List<QuestionDto>,
      );
      // Local filter: only show questions for the active section if we have sectional locks
      if (updatedAttempt.hasSectionalLock) {
        questions = allQuestions
            .where((q) => _belongsToSection(q, activeSection))
            .toList();
      } else {
        questions = allQuestions;
      }

      // Resolve the actual synchronized remainingSeconds from heartbeat
      final updatedSections = updatedAttempt.sections ?? [];
      final syncSection =
          updatedSections.isNotEmpty && activeIndex < updatedSections.length
          ? updatedSections[activeIndex]
          : activeSection;
      remainingSeconds = _parseDuration(
        syncSection.remainingTime ??
            syncSection.duration ??
            updatedAttempt.remainingTime ??
            exam.duration,
      );

      final initialAnswers = Map<String, AnswerDto>.from(_currentState.answers);
      for (final q in questions) {
        if (q.selectedOptionIds.isNotEmpty ||
            q.explicitlySkipped ||
            q.isMarked ||
            (q.shortText != null && q.shortText!.isNotEmpty) ||
            (q.essayText != null && q.essayText!.isNotEmpty) ||
            q.files != null) {
          initialAnswers[q.id] = AnswerDto(
            questionId: q.id,
            selectedOptions: q.selectedOptionIds,
            explicitlySkipped: q.explicitlySkipped,
            isMarked: q.isMarked,
            shortText: q.shortText,
            essayText: q.essayText,
            files: q.files,
          );
        }
      }

      final baseSections = updatedSections.isNotEmpty
          ? updatedSections
          : sections;
      final initializedSections = baseSections
          .asMap()
          .map((idx, s) {
            if (idx == activeIndex) {
              return MapEntry(
                idx,
                SectionDto(
                  id: s.id,
                  name: s.name,
                  state: 'Running',

                  remainingTime: s.remainingTime,
                  duration: s.duration,
                  order: s.order,
                  instructions: s.instructions,
                  questionsCount: s.questionsCount,
                  infoId: s.infoId,
                ),
              );
            }
            return MapEntry(idx, s);
          })
          .values
          .toList();

      // Sort before resolving the resume index so the position matches the UI order.
      _sortQuestions(questions, initializedSections);

      final initialQuestionIndex = _resolveInitialQuestionIndex(
        questions,
        updatedAttempt.lastViewedQuestionId,
      );

      final state = ExamAttemptState(
        status: ExamAttemptStatus.inProgress,
        exam: exam,
        attempt: updatedAttempt,
        sections: initializedSections,
        currentSectionIndex: activeIndex,
        questions: questions,
        questionLanguages: QuestionDto.availableLanguages(allQuestions),
        currentQuestionIndex: initialQuestionIndex,
        answers: initialAnswers,
        remainingSeconds: remainingSeconds,
        isQuizMode: effectiveQuizMode,
      );
      _emit(state);
    } else {
      remainingSeconds = isCustomTest
          ? _remainingSecondsOrZero(attempt.remainingTime ?? exam.duration)
          : _parseDuration(attempt.remainingTime ?? exam.duration);

      final attemptIdStr = attempt.activeId!.toString();
      final questionsFuture = _loadQuestions(
        attemptIdStr,
        exam,
        isResume: isResume,
      );
      // Await both operations concurrently
      final List<dynamic> results = await Future.wait([
        heartbeatFuture,
        questionsFuture,
      ]);
      final AttemptDto heartbeatAttempt =
          results[0] as AttemptDto? ?? currentAttempt;
      final AttemptDto updatedAttempt = heartbeatAttempt.copyWith(
        contentAttemptId:
            currentAttempt.contentAttemptId ?? attempt.contentAttemptId,
        remainingTime:
            heartbeatAttempt.remainingTime ?? currentAttempt.remainingTime,
      );
      questions = List<QuestionDto>.from(results[1] as List<QuestionDto>);
      _sortQuestions(questions, updatedAttempt.sections);

      remainingSeconds = isCustomTest
          ? _remainingSecondsOrZero(
              updatedAttempt.remainingTime ?? exam.duration,
            )
          : _parseDuration(updatedAttempt.remainingTime ?? exam.duration);
      final effectiveExam =
          (isCustomTest &&
              _remainingSecondsOrZero(exam.duration) <= 0 &&
              _remainingSecondsOrZero(updatedAttempt.remainingTime) > 0)
          ? exam.copyWith(duration: updatedAttempt.remainingTime!)
          : exam;

      final initialAnswers = Map<String, AnswerDto>.from(_currentState.answers);
      for (final q in questions) {
        if (q.selectedOptionIds.isNotEmpty ||
            q.explicitlySkipped ||
            q.isMarked ||
            (q.shortText != null && q.shortText!.isNotEmpty) ||
            (q.essayText != null && q.essayText!.isNotEmpty) ||
            q.files != null) {
          initialAnswers[q.id] = AnswerDto(
            questionId: q.id,
            selectedOptions: q.selectedOptionIds,
            explicitlySkipped: q.explicitlySkipped,
            isMarked: q.isMarked,
            shortText: q.shortText,
            essayText: q.essayText,
            files: q.files,
          );
        }
      }

      final initialQuestionIndex = _resolveInitialQuestionIndex(
        questions,
        updatedAttempt.lastViewedQuestionId,
      );

      final state = ExamAttemptState(
        status: ExamAttemptStatus.inProgress,
        exam: effectiveExam,
        attempt: updatedAttempt,
        questions: questions,
        questionLanguages: QuestionDto.availableLanguages(questions),
        currentQuestionIndex: initialQuestionIndex,
        answers: initialAnswers,
        remainingSeconds: remainingSeconds,
        isQuizMode: effectiveQuizMode,
      );
      _emit(state);
    }

    if (effectiveQuizMode) {
      // In Quiz Mode, we do not start countdown or heartbeat, and we don't handle timeout.
    } else if (remainingSeconds > 0) {
      _startCountdown();
      _startHeartbeat(attempt.activeId!.toString());
    } else if (!isCustomTest &&
        (attempt.state == 'Running' || attempt.state == 'running')) {
      // Unlimited time exam (remainingSeconds == 0 but attempt is still running)
      _startHeartbeat(attempt.activeId!.toString());
    } else if (!isCustomTest) {
      _handleTimeOut();
    }
    // Custom tests with remainingSeconds <= 0 (e.g. legacy payloads returning
    // '00:00:00' or null) intentionally stay active without starting a timer
    // or heartbeat, avoiding false auto-submission.
  }

  void _startCountdown() {
    if (_currentState.isQuizMode) return;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_currentState.remainingSeconds > 0) {
        _emit(
          _currentState.copyWith(
            remainingSeconds: _currentState.remainingSeconds - 1,
          ),
        );
      } else {
        _handleTimeOut();
      }
    });
  }

  void _handleTimeOut() {
    stopCountdown();
    if (_currentState.sections.isNotEmpty &&
        _currentState.currentSectionIndex < _currentState.sections.length - 1) {
      switchSection(_currentState.currentSectionIndex + 1);
    } else {
      endExam();
    }
  }

  @override
  Future<void> stopCountdown() async {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  @override
  Future<void> switchSection(int index) async {
    if (index < 0 || index >= _currentState.sections.length) return;

    _emit(_currentState.copyWith(status: ExamAttemptStatus.loading));
    try {
      final currentSection =
          _currentState.sections[_currentState.currentSectionIndex];
      final nextSection = _currentState.sections[index];

      // Perform all section lifecycle transitions and question loading concurrently
      final List<Future<dynamic>> futures = [];

      if (currentSection.state == 'Running') {
        futures.add(
          _dataSource
              .endSection(
                _currentState.attempt!.activeId!.toString(),
                currentSection.order.toString(),
              )
              .catchError((e, stackTrace) {
                _sentryService.captureException(
                  e,
                  stackTrace: stackTrace,
                  level: AppErrorLevel.warning,
                );
                if (kDebugMode) {
                  dev.log(
                    'Failed to end section on server, proceeding anyway',
                    name: 'ExamRepository',
                    error: e,
                    stackTrace: stackTrace,
                  );
                }
                return SectionDto(
                  id: currentSection.id,
                  name: currentSection.name,
                  state: 'Completed',

                  order: currentSection.order,
                );
              }),
        );
      } else {
        futures.add(Future.value(null));
      }

      if (nextSection.state != 'Running') {
        futures.add(
          _dataSource
              .startSection(
                _currentState.attempt!.activeId!.toString(),
                nextSection.order.toString(),
              )
              .catchError((e, stackTrace) {
                _sentryService.captureException(
                  e,
                  stackTrace: stackTrace,
                  level: AppErrorLevel.warning,
                );
                if (kDebugMode) {
                  dev.log(
                    'Failed to start section on server, proceeding anyway',
                    name: 'ExamRepository',
                    error: e,
                    stackTrace: stackTrace,
                  );
                }
                return SectionDto(
                  id: nextSection.id,
                  name: nextSection.name,
                  state: 'Running',

                  order: nextSection.order,
                );
              }),
        );
      } else {
        futures.add(Future.value(null));
      }

      await Future.wait(futures);

      final attemptIdStr = _currentState.attempt!.activeId!.toString();
      final allQuestions = _sectionQuestionsCache[attemptIdStr] ?? [];
      final List<QuestionDto> questions = allQuestions
          .where((q) => _belongsToSection(q, nextSection))
          .toList();

      final remainingSeconds = _parseDuration(
        nextSection.remainingTime ??
            nextSection.duration ??
            _currentState.exam!.duration,
      );

      final updatedSections = _currentState.sections.map((s) {
        if (s.id == currentSection.id) {
          return SectionDto(
            id: s.id,
            name: s.name,
            state: 'Completed',
            remainingTime: s.remainingTime,
            duration: s.duration,
            order: s.order,
            instructions: s.instructions,
            questionsCount: s.questionsCount,
            infoId: s.infoId,
          );
        } else if (s.id == nextSection.id) {
          return SectionDto(
            id: s.id,
            name: s.name,
            state: 'Running',
            remainingTime: s.remainingTime,
            duration: s.duration,
            order: s.order,
            instructions: s.instructions,
            questionsCount: s.questionsCount,
            infoId: s.infoId,
          );
        }
        return s;
      }).toList();

      final currentAnswers = Map<String, AnswerDto>.from(_currentState.answers);
      for (final q in questions) {
        if (q.files != null) {
          currentAnswers.putIfAbsent(
            q.id,
            () => AnswerDto(
              questionId: q.id,
              selectedOptions: const [],
              isMarked: q.isMarked,
              files: q.files,
            ),
          );
        } else if (q.selectedOptionIds.isNotEmpty || q.explicitlySkipped) {
          currentAnswers[q.id] = AnswerDto(
            questionId: q.id,
            selectedOptions: q.selectedOptionIds,
            explicitlySkipped: q.explicitlySkipped,
          );
        }
      }

      _emit(
        _currentState.copyWith(
          status: ExamAttemptStatus.inProgress,
          sections: updatedSections,
          currentSectionIndex: index,
          questions: questions,
          currentQuestionIndex: 0,
          answers: currentAnswers,
          remainingSeconds: remainingSeconds,
        ),
      );

      _startCountdown();
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      _emit(
        _currentState.copyWith(
          status: ExamAttemptStatus.error,
          errorMessage: 'Failed to switch section: $e',
        ),
      );
    }
  }

  void _startHeartbeat(String attemptId) {
    if (_currentState.isQuizMode) return;
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _heartbeatRequest ??= _sendPeriodicHeartbeat(attemptId).whenComplete(() {
        _heartbeatRequest = null;
      });
    });
  }

  Future<void> _sendPeriodicHeartbeat(String attemptId) async {
    try {
      // Periodic heartbeat values can be static for V3 attempts.
      await _dataSource.sendHeartbeat(attemptId);
    } catch (e, stackTrace) {
      _sentryService.captureException(
        e,
        stackTrace: stackTrace,
        level: AppErrorLevel.warning,
      );
      if (kDebugMode) {
        dev.log(
          'Heartbeat failure',
          name: 'ExamRepository',
          error: e,
          stackTrace: stackTrace,
        );
      }
    }
  }

  @override
  void stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  @override
  Future<void> reloadAnswerFiles(QuestionDto question) async {
    final attemptId = _currentState.attempt?.activeId;
    if (attemptId == null ||
        _currentState.status != ExamAttemptStatus.inProgress ||
        _currentState.answers[question.id]?.files != null) {
      return;
    }

    final files = await _dataSource.getExamFilePaths(
      attemptId.toString(),
      question.id,
    );
    if (_currentState.attempt?.activeId != attemptId ||
        _currentState.status != ExamAttemptStatus.inProgress ||
        _currentState.answers[question.id]?.files != null) {
      return;
    }

    updateLocalAnswer(
      question.id,
      AnswerDto(
        questionId: question.id,
        selectedOptions: const [],
        review: _currentState.answers[question.id]?.review ?? question.isMarked,
        files: files,
      ),
    );
  }

  @override
  Future<String> uploadAnswerFile(File file) async {
    final url = await _dataSource.uploadFile(file);
    return AnswerDto.fileStoragePath(url);
  }

  @override
  Future<void> submitAnswer(String questionId, AnswerDto answer) async {
    final attemptId = _currentState.attempt?.activeId;
    if (attemptId == null) {
      return;
    }

    if (answer.files != null) {
      if (_currentState.status != ExamAttemptStatus.inProgress) {
        throw StateError('This exam attempt is no longer in progress.');
      }
      if (_currentState.answers[questionId]?.files == null) {
        throw StateError('Load saved attachments before updating the answer.');
      }
      await _dataSource.submitAnswer(attemptId.toString(), questionId, answer);
      if (_currentState.attempt?.activeId == attemptId &&
          _currentState.status == ExamAttemptStatus.inProgress) {
        updateLocalAnswer(questionId, answer);
      }
      return;
    }

    final updatedAnswers = Map<String, AnswerDto>.from(_currentState.answers);
    final updatedAnswer = AnswerDto(
      questionId: questionId,
      selectedOptions: answer.selectedOptions,
      explicitlySkipped: answer.explicitlySkipped,
      shortText: answer.shortText,
      essayText: answer.essayText,
      review: answer.review,
      result: answer.result,
    );
    updatedAnswers[questionId] = updatedAnswer;

    _emit(_currentState.copyWith(answers: updatedAnswers));

    // Queue the submission
    _pendingAnswers[questionId] = updatedAnswer;

    // Throttle the actual network request
    _submitTimers[questionId]?.cancel();
    _submitTimers[questionId] = Timer(
      const Duration(milliseconds: 1000),
      () async {
        if (_currentState.attempt?.activeId == null) return;
        final attemptId = _currentState.attempt!.activeId!.toString();
        final pendingAns = _pendingAnswers.remove(questionId);

        if (pendingAns != null) {
          try {
            await _saveAnswer(attemptId, questionId, pendingAns);
          } catch (e, stackTrace) {
            _sentryService.captureException(e, stackTrace: stackTrace);
            if (_currentState.attempt?.activeId?.toString() == attemptId &&
                identical(_currentState.answers[questionId], pendingAns)) {
              final currentAnswers = Map<String, AnswerDto>.from(
                _currentState.answers,
              )..remove(questionId);
              _emit(_currentState.copyWith(answers: currentAnswers));
            }
            if (kDebugMode) {
              dev.log(
                'Failed to submit answer',
                name: 'ExamRepository',
                error: e,
                stackTrace: stackTrace,
              );
            }
          }
        }
      },
    );
  }

  @override
  void updateLocalAnswer(String questionId, AnswerDto answer) {
    final newAnswers = Map<String, AnswerDto>.from(_currentState.answers);
    newAnswers[questionId] = answer;
    _emit(_currentState.copyWith(answers: newAnswers));
  }

  @override
  Future<void> checkQuizAnswer(String questionId, AnswerDto answer) async {
    if (_currentState.attempt?.activeId == null) {
      return;
    }
    final attemptId = _currentState.attempt!.activeId!.toString();

    // Flush any pending network debounce for this question to avoid conflicts
    _submitTimers[questionId]?.cancel();
    _submitTimers.remove(questionId);
    _pendingAnswers.remove(questionId);

    // Update local answer state
    updateLocalAnswer(questionId, answer);

    final question = _currentState.questions.firstWhere(
      (q) => q.id == questionId,
    );
    // Persist explicit skips before marking checked so failed saves propagate
    // to the caller and keep the question editable.
    if (answer.explicitlySkipped == true) {
      await _saveAnswer(attemptId, questionId, answer);
      if (_currentState.attempt?.activeId?.toString() != attemptId ||
          !identical(_currentState.answers[questionId], answer)) {
        return;
      }
    }

    // ── Instant UI Reaction ──────────────────────────────────────────────────
    final result =
        answer.explicitlySkipped != true &&
        listEquals(
          List<String>.from(answer.selectedOptions)..sort(),
          List<String>.from(question.correctOptionIds)..sort(),
        );

    final quizReview = QuizReviewResultDto(
      questionId: questionId,
      selectedAnswers: answer.selectedOptions,
      correctAnswers: question.correctOptionIds,
      result: result,
      review: question.explanation,
      explanationHtml: question.explanation,
    );

    final newQuizReviews = Map<String, QuizReviewResultDto>.from(
      _currentState.quizReviews,
    );
    newQuizReviews[questionId] = quizReview;

    final newChecked = Set<String>.from(_currentState.checkedQuestions)
      ..add(questionId);

    _emit(
      _currentState.copyWith(
        quizReviews: newQuizReviews,
        checkedQuestions: newChecked,
      ),
    );
    // ───────────────────────────────────────────────────────────────────────

    if (answer.explicitlySkipped == true) return;

    // Await submission to guarantee backend persistence
    try {
      await _saveAnswer(attemptId, questionId, answer);
    } catch (e, stackTrace) {
      _sentryService.captureException(e, stackTrace: stackTrace);
      if (kDebugMode) {
        dev.log(
          'Background submission failed for $questionId',
          name: 'ExamRepository',
          error: e,
          stackTrace: stackTrace,
        );
      }
    }
  }

  @override
  void updateShortText(String questionId, String text) {
    final currentAnswer =
        _currentState.answers[questionId] ??
        AnswerDto(questionId: questionId, selectedOptions: []);

    final newAnswer = AnswerDto(
      questionId: questionId,
      selectedOptions: currentAnswer.selectedOptions,
      isMarked: currentAnswer.isMarked,
      shortText: text,
      essayText: currentAnswer.essayText,
    );

    // Update optimistic state only, do not trigger immediate network submission
    final newAnswers = Map<String, AnswerDto>.from(_currentState.answers);
    newAnswers[questionId] = newAnswer;
    _emit(_currentState.copyWith(answers: newAnswers));

    // Keep it in pending so flush handles it on heartbeat or exam end
    _pendingAnswers[questionId] = newAnswer;
  }

  @override
  void updateEssayText(String questionId, String text) {
    final currentAnswer =
        _currentState.answers[questionId] ??
        AnswerDto(questionId: questionId, selectedOptions: []);

    final newAnswer = AnswerDto(
      questionId: questionId,
      selectedOptions: currentAnswer.selectedOptions,
      isMarked: currentAnswer.isMarked,
      shortText: currentAnswer.shortText,
      essayText: text,
    );

    // Update optimistic state only, do not trigger immediate network submission
    final newAnswers = Map<String, AnswerDto>.from(_currentState.answers);
    newAnswers[questionId] = newAnswer;
    _emit(_currentState.copyWith(answers: newAnswers));

    // Keep it in pending so flush handles it on heartbeat or exam end
    _pendingAnswers[questionId] = newAnswer;
  }

  @override
  void markQuestionAsChecked(String questionId) {
    final newChecked = Set<String>.from(_currentState.checkedQuestions)
      ..add(questionId);
    _emit(_currentState.copyWith(checkedQuestions: newChecked));
  }

  @override
  Future<void> endExam() async {
    final attemptId = _currentState.attempt!.activeId!.toString();

    _emit(_currentState.copyWith(status: ExamAttemptStatus.submitting));
    stopCountdown();
    stopHeartbeat();
    await _flushPendingAnswers();
    await Future.wait(_inFlightAnswers.values.toList());

    try {
      if (_currentState.sections.isNotEmpty &&
          _currentState.currentSectionIndex >= 0 &&
          _currentState.currentSectionIndex < _currentState.sections.length) {
        final currentSection =
            _currentState.sections[_currentState.currentSectionIndex];
        if (currentSection.state == 'Running') {
          try {
            await _dataSource.endSection(
              attemptId,
              currentSection.order.toString(),
            );
          } catch (e, st) {
            _sentryService.captureException(
              e,
              stackTrace: st,
              level: AppErrorLevel.warning,
            );
          }
        }
      }
      final contentAttemptId = _currentState.attempt?.contentAttemptId
          ?.toString();
      final isContentExam =
          contentAttemptId != null ||
          (_currentState.exam?.attemptsUrl.contains('/contents/') ?? false);
      final idToEnd = (isContentExam && contentAttemptId != null)
          ? contentAttemptId
          : attemptId;
      final finalAttempt = await _dataSource.endExam(
        idToEnd,
        isContentExam: isContentExam && contentAttemptId != null,
      );
      stopHeartbeat();
      stopCountdown();

      unawaited(() async {
        try {
          await _dataSource.triggerAttemptPdf(attemptId);
        } catch (e, st) {
          _sentryService.captureException(
            e,
            stackTrace: st,
            level: AppErrorLevel.warning,
          );
        }
      }());

      try {
        final db = await _dbFuture;
        final contentId = _currentState.exam?.id;
        if (contentId != null) {
          await db.updateLessonProgress(
            contentId,
            LessonProgressStatus.completed,
          );
        }
      } catch (e, st) {
        _sentryService.captureException(
          e,
          stackTrace: st,
          level: AppErrorLevel.warning,
        );
      }

      _emit(
        _currentState.copyWith(
          status: ExamAttemptStatus.completed,
          attempt: finalAttempt,
        ),
      );
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      _emit(
        _currentState.copyWith(
          status: ExamAttemptStatus.error,
          errorMessage: 'Failed to end exam: ${e.toString()}',
        ),
      );
    }
  }

  // ─── Solutions & Analytics ──────────────────────────────────────────────────

  @override
  Future<void> pauseExam() async {
    final attemptId = _currentState.attempt?.activeId?.toString();
    if (attemptId != null &&
        _currentState.exam?.pausesTimer == true &&
        _countdownTimer?.isActive == true) {
      stopHeartbeat();
      await stopCountdown();
      try {
        await _heartbeatRequest;
        await _flushPendingAnswers();
        await Future.wait(_inFlightAnswers.values.toList());
        await _dataSource.sendHeartbeat(attemptId);
      } catch (e, st) {
        _sentryService.captureException(e, stackTrace: st);
        if (_currentState.attempt?.activeId?.toString() == attemptId &&
            _currentState.status == ExamAttemptStatus.inProgress) {
          _startCountdown();
          _startHeartbeat(attemptId);
        }
        rethrow;
      }
      return;
    }
    await _flushPendingAnswers();
    stopCountdown();
    stopHeartbeat();
  }

  @override
  Future<bool> getExamShowAnalytics(String contentId) async {
    final lesson = await _dataSource.getLessonDetail(contentId);
    return lesson.exam?.showAnalytics == true;
  }

  @override
  Future<List<ReviewItemDto>> getReviewItems(String reviewUrl) async {
    return _dataSource.getReviewItems(reviewUrl);
  }

  @override
  Future<List<SubjectAnalyticsDto>> getSubjectAnalytics(
    String analyticsUrl,
  ) async {
    return _dataSource.getSubjectAnalytics(analyticsUrl);
  }

  @override
  Future<void> reportQuestion({
    required String questionId,
    required int type,
    String? description,
    int? examId,
  }) async {
    try {
      final payload = {
        'type': type,
        if (description != null && description.isNotEmpty)
          'description': description,
        // ignore: use_null_aware_elements
        if (examId != null) 'exam_id': examId,
      };

      await _dataSource.reportQuestion(questionId, payload);

      _markQuestionReported(questionId);
    } on ApiException catch (e) {
      if (e.statusCode == 400 &&
          e.message.toLowerCase().contains('already reported')) {
        _markQuestionReported(questionId);
      }
      rethrow;
    }
  }

  void _markQuestionReported(String questionId) {
    _currentState = _currentState.copyWith(
      reportedQuestions: {..._currentState.reportedQuestions, questionId},
    );
    _stateController.add(_currentState);
  }

  // ─── Dashboard / Discovery Support ─────────────────────────────────────────

  /// Placeholder: returns empty exam list.
  Stream<List<CourseDto>> watchExams() => const Stream.empty();

  /// Placeholder: no-op refresh.
  Future<void> refreshExams() async {}

  // ─── Internal Helpers ──────────────────────────────────────────────────────

  bool _belongsToSection(QuestionDto question, SectionDto section) {
    final targetSectionId =
        (section.infoId != null && section.infoId!.isNotEmpty)
        ? section.infoId!
        : section.id;
    return question.sectionId == targetSectionId;
  }

  int _resolveInitialQuestionIndex(
    List<QuestionDto> questions,
    int? lastViewedQuestionId,
  ) {
    if (lastViewedQuestionId == null) return 0;
    final index = questions.indexWhere(
      (q) => q.id == lastViewedQuestionId.toString(),
    );
    return index != -1 ? index : 0;
  }

  void _sortQuestions(List<QuestionDto> questions, List<SectionDto>? sections) {
    if (sections == null || sections.isEmpty) {
      questions.sort((a, b) => a.order.compareTo(b.order));
      return;
    }
    final Map<String, int> sectionOrders = {};
    for (final s in sections) {
      sectionOrders[s.id] = s.order;
      if (s.infoId != null) {
        sectionOrders[s.infoId!] = s.order;
      }
    }
    questions.sort((a, b) {
      final aSecOrder = a.sectionId != null ? sectionOrders[a.sectionId] : null;
      final bSecOrder = b.sectionId != null ? sectionOrders[b.sectionId] : null;
      final aVal = aSecOrder ?? 999;
      final bVal = bSecOrder ?? 999;
      if (aVal != bVal) {
        return aVal.compareTo(bVal);
      }
      return a.order.compareTo(b.order);
    });
  }

  void _emit(ExamAttemptState state) {
    _currentState = state;
    if (!_stateController.isClosed) {
      _stateController.add(state);
    }
  }

  /// Parses `HH:MM:SS` or `MM:SS` durations for custom exams, returning `0`
  /// when null, empty, or invalid instead of defaulting to 3600s.
  int _remainingSecondsOrZero(String? duration) {
    final trimmed = duration?.trim() ?? '';
    if (trimmed.isEmpty) return 0;
    final parts = trimmed.split(':');
    if (parts.length != 2 && parts.length != 3) return 0;
    return TimeFormatter.parseDuration(trimmed).inSeconds;
  }

  int _parseDuration(String duration) {
    final parts = duration.split(':');
    if (parts.length != 3) return 3600;
    return int.parse(parts[0]) * 3600 +
        int.parse(parts[1]) * 60 +
        double.parse(parts[2]).toInt();
  }

  void dispose() {
    _flushPendingAnswers().catchError((e) {});
    stopHeartbeat();
    stopCountdown();
    _stateController.close();
  }
}
