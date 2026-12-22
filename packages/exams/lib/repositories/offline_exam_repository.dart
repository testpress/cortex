import 'dart:async';
import 'dart:io';
import 'dart:convert' as dart_convert;
import 'package:core/data/data.dart';
import 'package:core/network/file_downloader.dart';
import 'package:core/utils/html_asset_extractor.dart';
import 'package:drift/drift.dart' as drift;
import 'exam_repository.dart';

class OfflineExamRepository implements ExamRepository {
  final AppDatabase _db;
  final DataSource _api;
  final FileDownloader _fileDownloader;
  final SentryService _sentryService;
  final String _contentId; // The local lookup key (lesson/content ID)
  final _stateController = StreamController<ExamAttemptState>.broadcast();
  ExamAttemptState _currentState = const ExamAttemptState();
  Timer? _countdownTimer;
  Future<void> _answerWrites = Future.value();

  OfflineExamRepository({
    required AppDatabase db,
    required DataSource api,
    required FileDownloader fileDownloader,
    required SentryService sentryService,
    required String
    contentId, // Using contentId instead of examId route parameter
  }) : _db = db,
       _api = api,
       _fileDownloader = fileDownloader,
       _sentryService = sentryService,
       _contentId = contentId;

  void _emit(ExamAttemptState state) {
    _currentState = state;
    _stateController.add(state);
  }

  @override
  Stream<ExamAttemptState> get stateStream => _stateController.stream;

  @override
  Stream<ExamAttemptState> watchState() async* {
    yield _currentState;
    yield* _stateController.stream;
  }

  /// Exposes the download status stream for the current content ID.
  Stream<OfflineExamDownloadsTableData?> watchDownloadStatus() {
    return _db.watchDownloadByContentId(_contentId);
  }

  @override
  ExamAttemptState get state => _currentState;

  @override
  void reset() {
    _countdownTimer?.cancel();
    _emit(const ExamAttemptState());
  }

  int _parseDuration(String duration) {
    if (duration.isEmpty) return 0;
    final parts = duration.split(':');
    if (parts.length != 3) return 0;
    try {
      final h = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      final s = double.parse(parts[2]).toInt();
      return (h * 3600) + (m * 60) + s;
    } catch (_) {
      return 0;
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_currentState.remainingSeconds > 0) {
        _emit(
          _currentState.copyWith(
            remainingSeconds: _currentState.remainingSeconds - 1,
          ),
        );
      } else {
        timer.cancel();
        endExam();
      }
    });
  }

  @override
  Future<void> pauseExam() async {
    _countdownTimer?.cancel();
    final row = await _db.getDownloadByContentId(_contentId);
    if (row != null && _currentState.exam != null) {
      final totalSeconds = _parseDuration(_currentState.exam!.duration);
      final elapsed = totalSeconds - _currentState.remainingSeconds;
      await _db.upsertDownload(
        row.toCompanion(false).copyWith(elapsedSeconds: drift.Value(elapsed)),
      );
    }
  }

  @override
  Future<void> stopCountdown() async {
    _countdownTimer?.cancel();
  }

  @override
  void stopHeartbeat() {} // Offline exams don't use heartbeats

  @override
  Future<List<AttemptDto>> getAttempts(String attemptsUrl) async {
    // Offline exams don't use real attempts for the UI.
    // The ExamPrescreen now relies entirely on OnlineExamRepository to fetch history.
    return [];
  }

  @override
  Future<void> startStandaloneExam(
    ExamDto exam, {
    bool isQuizMode = false,
    bool isPartial = false,
    bool isCustomTest = false,
  }) async {
    await _startOfflineExam(exam, isQuizMode);
  }

  @override
  Future<void> startCourseLinkedExam(
    ExamDto exam,
    String contentAttemptsUrl, {
    bool isQuizMode = false,
    bool isPartial = false,
    bool isCustomTest = false,
  }) async {
    await _startOfflineExam(exam, isQuizMode);
  }

  @override
  Future<void> startCustomExam(
    AttemptDto attempt, {
    bool isCustomTest = true,
    bool isQuizMode = false,
    bool isResume = false,
  }) async {
    throw UnimplementedError("Custom exams are not supported in offline mode");
  }

  /// Replaces remote image URLs with local cache paths for offline rendering.
  Future<List<QuestionDto>> _substituteOfflineImages(
    List<QuestionDto> questions,
  ) async {
    Future<String?> localizeImages(String? html) async {
      if (html == null) return null;
      var result = html;
      for (final url in HtmlAssetExtractor.extractImageUrls(html).toSet()) {
        try {
          final localPath = await _fileDownloader.getLocalPath(
            url,
            StorageType.internalCache,
          );
          if (await File(localPath).exists()) {
            result = result.replaceAll(url, 'file://$localPath');
          }
        } catch (_) {}
      }
      return result;
    }

    Future<QuestionDto> processQuestion(QuestionDto question) async {
      final text = await localizeImages(question.text);
      final direction = await localizeImages(question.directionHtml);
      final explanation = await localizeImages(question.explanation);
      final options = await Future.wait(
        question.options.map(
          (option) async =>
              option.copyWith(text: await localizeImages(option.text)),
        ),
      );
      final translations = await Future.wait(
        question.translations.map(processQuestion),
      );
      return question.copyWith(
        text: text,
        directionHtml: direction,
        explanation: explanation,
        options: options,
        translations: translations,
      );
    }

    return Future.wait(questions.map(processQuestion));
  }

  List<QuestionDto> _decodeQuestions(String json) =>
      (dart_convert.jsonDecode(json) as List<dynamic>)
          .map((row) => QuestionDto.fromJson(row as Map<String, dynamic>))
          .toList();

  Future<Set<String>> getDownloadedLanguages() async {
    final row = await _db.getDownloadByContentId(_contentId);
    if (row == null) return {};
    return QuestionDto.availableLanguages(_decodeQuestions(row.questionsJson));
  }

  Future<void> _startOfflineExam(ExamDto exam, bool isQuizMode) async {
    _emit(ExamAttemptState(status: ExamAttemptStatus.loading, exam: exam));
    try {
      final row = await _db.getDownloadByContentId(_contentId);
      if (row == null) {
        _emit(
          ExamAttemptState(
            status: ExamAttemptStatus.error,
            exam: exam,
            errorMessage: ExamErrorCodes.offlineDataNotFound,
          ),
        );
        return;
      }

      if (row.status == 'SYNCED') {
        _emit(
          ExamAttemptState(
            status: ExamAttemptStatus.error,
            exam: exam,
            errorMessage: ExamErrorCodes.offlineExamAlreadySynced,
          ),
        );
        return;
      }

      // Mark as IN_PROGRESS (normal resume/start)
      await _db.upsertDownload(
        row
            .toCompanion(false)
            .copyWith(
              startedAt: drift.Value(DateTime.now()),
              status: const drift.Value('IN_PROGRESS'),
            ),
      );

      final questions = _decodeQuestions(row.questionsJson);
      final processedQuestions = await _substituteOfflineImages(questions);

      final savedItems = await _db.getAnswersForDownload(row.id);
      final savedItemsMap = {
        for (final item in savedItems) item.questionId: item,
      };

      final answers = <String, AnswerDto>{};
      final populatedQuestions = processedQuestions.map((q) {
        if (savedItemsMap.containsKey(q.id)) {
          final saved = savedItemsMap[q.id]!;
          List<String> options = [];
          if (saved.selectedChoices != null) {
            try {
              options = List<String>.from(
                dart_convert.jsonDecode(saved.selectedChoices!),
              );
            } catch (_) {}
          }
          final ans = AnswerDto(
            questionId: q.id,
            selectedOptions: options,
            shortText: saved.shortAnswer,
            essayText: saved.shortAnswer,
            review: saved.review,
            explicitlySkipped: saved.explicitlySkipped,
          );
          answers[q.id] = ans;
          return q.copyWith(
            selectedOptionIds: options,
            shortText: saved.shortAnswer,
            essayText: saved.shortAnswer,
            isMarked: saved.review,
            explicitlySkipped: saved.explicitlySkipped == true,
          );
        }
        return q;
      }).toList();

      final totalSeconds = _parseDuration(exam.duration);
      int remainingSeconds = 0;
      if (totalSeconds > 0) {
        remainingSeconds = totalSeconds - row.elapsedSeconds;
        if (remainingSeconds < 0) remainingSeconds = 0;
      }

      _emit(
        ExamAttemptState(
          status: ExamAttemptStatus.inProgress,
          exam: exam.copyWith(
            enableExplicitSkipOption: row.enableExplicitSkipOption,
          ),
          attempt: null, // No attempt dummy!
          questions: populatedQuestions,
          questionLanguages: QuestionDto.availableLanguages(populatedQuestions),
          answers: answers,
          sections: [],
          currentSectionIndex: 0,
          isQuizMode: isQuizMode,
          remainingSeconds: remainingSeconds,
        ),
      );

      if (remainingSeconds > 0) {
        _startCountdown();
      }
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      _emit(
        ExamAttemptState(
          status: ExamAttemptStatus.error,
          exam: exam,
          errorMessage: 'Failed to start offline exam: $e',
        ),
      );
    }
  }

  @override
  Future<void> switchSection(int index) async {
    if (index < 0 || index >= _currentState.sections.length) return;
    _emit(_currentState.copyWith(currentSectionIndex: index));
  }

  @override
  Future<void> reloadAnswerFiles(QuestionDto question) async {
    // The exam player only offers attachment retry in online mode.
    throw UnsupportedError('File answers require an online exam.');
  }

  @override
  Future<String> uploadAnswerFile(File file) async {
    throw UnsupportedError('File answers require an online exam.');
  }

  @override
  Future<void> submitAnswer(String questionId, AnswerDto answer) async {
    if (_currentState.status != ExamAttemptStatus.inProgress) return;
    final updatedAnswers = Map<String, AnswerDto>.from(_currentState.answers);
    updatedAnswers[questionId] = answer;
    _emit(_currentState.copyWith(answers: updatedAnswers));

    final write = _answerWrites.then((_) => _persistAnswer(questionId, answer));
    _answerWrites = write.then<void>((_) {}, onError: (Object _) {});
    await write;
  }

  Future<void> _persistAnswer(String questionId, AnswerDto answer) async {
    final row = await _db.getDownloadByContentId(_contentId);
    if (row == null) return;

    final selectedChoices = dart_convert.jsonEncode(answer.selectedOptions);

    await _db.upsertAnswer(
      OfflineExamAnswersTableCompanion.insert(
        downloadId: row.id,
        questionId: questionId,
        selectedChoices: drift.Value(selectedChoices),
        shortAnswer: drift.Value(
          (answer.essayText?.isNotEmpty ?? false)
              ? answer.essayText
              : answer.shortText,
        ),
        review: drift.Value(answer.review),
        explicitlySkipped: drift.Value(answer.explicitlySkipped),
        savedAt: DateTime.now(),
      ),
    );
  }

  @override
  void updateLocalAnswer(String questionId, AnswerDto answer) {
    final updatedAnswers = Map<String, AnswerDto>.from(_currentState.answers);
    updatedAnswers[questionId] = answer;
    _emit(_currentState.copyWith(answers: updatedAnswers));
  }

  @override
  Future<void> checkQuizAnswer(String questionId, AnswerDto answer) async {}

  @override
  void updateShortText(String questionId, String text) {
    final ans =
        _currentState.answers[questionId] ??
        AnswerDto(questionId: questionId, selectedOptions: []);
    updateLocalAnswer(
      questionId,
      AnswerDto(
        questionId: ans.questionId,
        selectedOptions: ans.selectedOptions,
        isMarked: ans.isMarked,
        result: ans.result,
        shortText: text,
        essayText: ans.essayText,
      ),
    );
  }

  @override
  void updateEssayText(String questionId, String text) {
    final ans =
        _currentState.answers[questionId] ??
        AnswerDto(questionId: questionId, selectedOptions: []);
    updateLocalAnswer(
      questionId,
      AnswerDto(
        questionId: ans.questionId,
        selectedOptions: ans.selectedOptions,
        isMarked: ans.isMarked,
        result: ans.result,
        shortText: ans.shortText,
        essayText: text,
      ),
    );
  }

  @override
  void markQuestionAsChecked(String questionId) {
    final ans =
        _currentState.answers[questionId] ??
        AnswerDto(questionId: questionId, selectedOptions: []);
    updateLocalAnswer(
      questionId,
      AnswerDto(
        questionId: ans.questionId,
        selectedOptions: ans.selectedOptions,
        isMarked: true,
        result: ans.result,
        shortText: ans.shortText,
        essayText: ans.essayText,
      ),
    );
  }

  @override
  Future<void> endExam() async {
    if (_currentState.status == ExamAttemptStatus.submitting ||
        _currentState.status == ExamAttemptStatus.completed) {
      return;
    }
    _countdownTimer?.cancel();

    _emit(_currentState.copyWith(status: ExamAttemptStatus.submitting));
    await _answerWrites;

    final row = await _db.getDownloadByContentId(_contentId);
    if (row == null) {
      _emit(
        _currentState.copyWith(
          status: ExamAttemptStatus.error,
          errorMessage: ExamErrorCodes.offlineDataNotFound,
        ),
      );
      return;
    }

    await _db.upsertDownload(
      row
          .toCompanion(false)
          .copyWith(
            completedAt: drift.Value(DateTime.now()),
            status: const drift.Value('PENDING_SYNC'),
          ),
    );

    try {
      await _db.updateLessonProgress(
        _contentId,
        LessonProgressStatus.completed,
      );
    } catch (e, st) {
      _sentryService.captureException(
        e,
        stackTrace: st,
        level: AppErrorLevel.warning,
      );
    }

    _emit(_currentState.copyWith(status: ExamAttemptStatus.completed));
  }

  @override
  Future<bool> getExamShowAnalytics(String contentId) async {
    return false; // Offline analytics not supported yet
  }

  @override
  Future<List<ReviewItemDto>> getReviewItems(String reviewUrl) async {
    return []; // Offline review not supported yet
  }

  @override
  Future<List<SubjectAnalyticsDto>> getSubjectAnalytics(
    String analyticsUrl,
  ) async {
    return []; // Offline analytics not supported yet
  }

  // ─── Downloading Logic ─────────────────────────────────────────────────────

  /// Takes an exam JSON string, extracts all image URLs, and downloads them
  /// to the internal cache so they can be served offline.
  Future<void> _cacheExamAssets(String examJson) async {
    final urls = HtmlAssetExtractor.extractImageUrls(examJson);
    final uniqueUrls = urls.toSet();

    final futures = uniqueUrls.map((url) async {
      try {
        final localPath = await _fileDownloader.getLocalPath(
          url,
          StorageType.internalCache,
        );
        if (await File(localPath).exists()) return;
        await _fileDownloader.download(
          url: url,
          type: StorageType.internalCache,
          requireAuth: true,
        );
      } catch (e) {
        // Ignore failures for individual assets
        _sentryService.addBreadcrumb(
          message: 'Failed to download offline asset: $url',
          category: 'offline.caching',
          level: AppErrorLevel.warning,
          data: {'error': e.toString()},
        );
      }
    });

    await Future.wait(futures);
  }

  /// Downloads the exam questions and assets, then saves them
  /// to the local Drift database so they can be taken completely offline.
  Future<void> downloadExam(ExamDto examData) async {
    // 1. Fetch all questions for this exam using the ACTUAL EXAM ID (not the contentId route param)
    final questions = await _api.getOfflineExamQuestions(
      examData.id.toString(),
    );

    // 2. Encode questions as a JSON blob
    final questionsJsonStr = dart_convert.jsonEncode(
      questions.map((q) => q.toJson()).toList(),
    );

    // 3. Cache the HTML assets from the JSON
    await _cacheExamAssets(questionsJsonStr);

    // 4. Clear any existing downloads for this contentId to prevent duplicates
    final existingRows = await (_db.select(
      _db.offlineExamDownloadsTable,
    )..where((t) => t.contentId.equals(_contentId))).get();
    for (final row in existingRows) {
      await _db.deleteDownload(row.id);
    }

    // 5. Save to the new table with PENDING_SYNC/DOWNLOADED status
    await _db.upsertDownload(
      OfflineExamDownloadsTableCompanion.insert(
        contentId: _contentId,
        examId: examData.id.toString(),
        title: examData.title,
        duration: examData.duration,
        questionCount: examData.questionCount,
        markPerQuestion: drift.Value(examData.markPerQuestion),
        enableExplicitSkipOption: drift.Value(
          examData.enableExplicitSkipOption,
        ),
        downloadedAt: DateTime.now(),
        status: const drift.Value('DOWNLOADED'),
        questionsJson: questionsJsonStr,
      ),
    );
  }

  @override
  Future<void> reportQuestion({
    required String questionId,
    required int type,
    String? description,
    int? examId,
  }) async {
    throw UnsupportedError('Offline reporting is not supported yet');
  }
}

extension OfflineExamDownloadMapper on OfflineExamDownloadsTableData {
  /// Builds the minimal [LessonDto] and [ExamDto] needed to launch a
  /// downloaded exam in offline mode without a network fetch.
  LessonDto toLessonDto() {
    final attemptsUrl = ApiEndpoints.lessonAttempts(contentId);
    return LessonDto(
      id: contentId,
      chapterId: '',
      progressStatus: LessonProgressStatus.notStarted,
      isLocked: false,
      orderIndex: 0,
      title: title,
      type: LessonType.test,
      duration: duration,
      attemptsUrl: attemptsUrl,
      isDetailFetched: true,
      exam: ExamDto(
        id: examId,
        title: title,
        duration: duration,
        questionCount: questionCount,
        attemptsUrl: attemptsUrl,
        markPerQuestion: markPerQuestion,
        enableExplicitSkipOption: enableExplicitSkipOption ?? false,
      ),
    );
  }
}
