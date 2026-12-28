import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import '../providers/exam_providers.dart';
import '../repositories/exam_repository.dart';
import '../widgets/exam_history_section.dart';
import '../widgets/exam_language_picker.dart';
import '../widgets/exam_mode_bottom_sheet.dart';
import '../widgets/exam_prescreen_bottom_bar.dart';
import '../widgets/exam_prescreen_metadata.dart';

class ExamPrescreen extends ConsumerStatefulWidget {
  final String testId;
  final LessonDto? lesson;
  final VoidCallback onClose;
  final Future<void> Function(bool isQuizMode, {bool isPartial, bool isOffline})
  onStartAttempt;
  final bool isOfflineOnly;

  const ExamPrescreen({
    super.key,
    required this.testId,
    this.lesson,
    required this.onClose,
    required this.onStartAttempt,
    this.isOfflineOnly = false,
  });

  @override
  ConsumerState<ExamPrescreen> createState() => _ExamPrescreenState();
}

class _ExamPrescreenState extends ConsumerState<ExamPrescreen> {
  bool _isModeSheetOpen = false;
  bool _selectedRetakeIsPartial = false;
  bool _isChoosingLanguage = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final active = _activeOnlineAttempt();
      if (active == null) return;
      await _handleOnlineStart(
        exam: active.exam,
        actionLabel: L10n.of(context).resumeExamOnline,
        fallbackSlug: widget.lesson?.slug,
        isPartial: false,
        showModeSelection: false,
        isResuming: true,
      );
    });
  }

  ExamAttemptState? _activeOnlineAttempt() {
    if (widget.isOfflineOnly) return null;
    final current = ref.read(examAttemptProvider);
    final isActive =
        current.status == ExamAttemptStatus.inProgress ||
        current.status == ExamAttemptStatus.submitting;
    return isActive && current.exam?.id == widget.testId ? current : null;
  }

  Future<void> _startAttemptAndRefresh(
    bool isQuizMode, {
    bool isPartial = false,
    bool isOffline = false,
  }) async {
    await widget.onStartAttempt(
      isQuizMode,
      isPartial: isPartial,
      isOffline: isOffline,
    );
    if (!mounted) return;
    final attemptsUrl = ApiEndpoints.lessonAttempts(widget.testId);
    ref.invalidate(examAttemptsProvider(attemptsUrl));
    ref.invalidate(lessonDetailProvider(widget.testId));
  }

  Future<bool> _chooseLanguage({
    required ExamDto? exam,
    required String actionLabel,
    String? fallbackSlug,
    bool offline = false,
    Set<String> knownLanguages = const {},
  }) async {
    if (_isChoosingLanguage) return false;
    setState(() => _isChoosingLanguage = true);
    final provider = examQuestionLanguageProvider(widget.testId);
    final sentry = ref.read(sentryServiceProvider);
    try {
      final Map<String, String> languages;
      if (offline) {
        final repository = await ref.read(
          offlineExamRepositoryFactoryProvider(widget.testId).future,
        );
        final downloaded = await repository.getDownloadedLanguages();
        languages = {
          for (final code in downloaded) code: exam?.languages[code] ?? '',
        };
      } else if (knownLanguages.isNotEmpty) {
        final labels = ref.read(provider).labels;
        languages = {
          for (final code in knownLanguages)
            code: labels[code] ?? exam?.languages[code] ?? '',
        };
      } else {
        languages = await ref
            .read(provider.notifier)
            .loadOnlineLanguages(exam, fallbackSlug: fallbackSlug);
      }
      if (!mounted) return false;
      final selected = languages.length > 1
          ? await showExamLanguagePicker(
              context,
              languages: languages,
              selectedLanguage: ref.read(provider).selected,
              confirmLabel: actionLabel,
            )
          : languages.keys.firstOrNull;
      if (!mounted || (languages.length > 1 && selected == null)) return false;
      ref
          .read(provider.notifier)
          .setAvailableLanguages(languages, selected: selected);
      return true;
    } catch (error, stackTrace) {
      sentry.captureException(
        error,
        stackTrace: stackTrace,
        level: AppErrorLevel.warning,
      );
      if (mounted) {
        AppToast.show(
          context,
          message: L10n.of(context).examLanguageLookupFailed,
          isError: true,
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _isChoosingLanguage = false);
    }
  }

  Future<void> _handleOnlineStart({
    required ExamDto? exam,
    required String actionLabel,
    required String? fallbackSlug,
    required bool isPartial,
    required bool showModeSelection,
    required bool isResuming,
  }) async {
    final active = isResuming ? _activeOnlineAttempt() : null;
    if (!await _chooseLanguage(
      exam: exam,
      actionLabel: actionLabel,
      fallbackSlug: fallbackSlug,
      knownLanguages: active?.questionLanguages ?? const {},
    )) {
      return;
    }
    if (!mounted) return;
    if (showModeSelection) {
      setState(() {
        _selectedRetakeIsPartial = isPartial;
        _isModeSheetOpen = true;
      });
    } else {
      if (active == null) ref.read(examAttemptProvider.notifier).reset();
      await _startAttemptAndRefresh(
        active?.isQuizMode ?? false,
        isPartial: isPartial,
      );
    }
  }

  void _handleSelectMode(bool isQuizMode) async {
    setState(() => _isModeSheetOpen = false);
    ref.read(examAttemptProvider.notifier).reset();
    await _startAttemptAndRefresh(
      isQuizMode,
      isPartial: _selectedRetakeIsPartial,
    );
  }

  Future<void> _handleStartOffline(ExamDto? exam) async {
    if (!AppConfig.enableOfflineExams) return;
    if (!await _chooseLanguage(
      exam: exam,
      actionLabel: L10n.of(context).startOfflineExam,
      offline: true,
    )) {
      return;
    }
    if (!mounted) return;
    ref.read(examAttemptProvider.notifier).reset();
    // Force regular mode as per spec
    await _startAttemptAndRefresh(false, isPartial: false, isOffline: true);
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);

    ref.watch(examQuestionLanguageProvider(widget.testId));
    final lessonDetailAsync = widget.isOfflineOnly && widget.lesson != null
        ? AsyncValue<LessonDto?>.data(widget.lesson)
        : ref.watch(lessonDetailProvider(widget.testId));
    final fetchedLesson = lessonDetailAsync.valueOrNull;
    final lesson = fetchedLesson?.mergeWith(widget.lesson) ?? widget.lesson;
    final exam = lesson?.exam;

    if (lesson?.isExpired == true) {
      final formattedEnd = lesson?.formattedEndDate;
      final detailMessage = (formattedEnd != null && formattedEnd.isNotEmpty)
          ? l10n.accessExpiredOn(formattedEnd)
          : l10n.contentAccessEnded;

      return LessonDetailShell(
        title: lesson?.title ?? exam?.title ?? l10n.examDetailsTitle,
        onBack: widget.onClose,
        child: ContentNoticeView(
          icon: LucideIcons.calendarClock,
          title: l10n.accessExpired,
          message: detailMessage,
        ),
      );
    }

    if (lesson?.isLocked == true) {
      return LessonDetailShell(
        title: lesson?.title ?? exam?.title ?? l10n.examDetailsTitle,
        onBack: widget.onClose,
        child: ContentNoticeView(
          icon: LucideIcons.lock,
          title: l10n.errorAccessDeniedTitle,
          message: l10n.completePreviousContentToUnlock,
        ),
      );
    }

    if (lesson?.isScheduled == true) {
      final scheduledLesson = lesson!;
      final scheduledMsg = scheduledLesson.scheduledMessage;
      final detailMessage = (scheduledMsg != null && scheduledMsg.isNotEmpty)
          ? scheduledMsg
          : l10n.liveStreamScheduledDefault;

      return LessonDetailShell(
        title: scheduledLesson.title.isNotEmpty
            ? scheduledLesson.title
            : exam?.title ?? l10n.examDetailsTitle,
        onBack: widget.onClose,
        child: ContentNoticeView(
          icon: LucideIcons.calendarClock,
          title: l10n.liveStreamScheduledDefault,
          message: detailMessage,
        ),
      );
    }

    if (lessonDetailAsync.hasError) {
      return LessonDetailShell(
        title: lesson?.title ?? exam?.title ?? l10n.examDetailsTitle,
        onBack: widget.onClose,
        child: Center(
          child: AppErrorView(
            error: lessonDetailAsync.error,
            onRetry: () => ref.invalidate(lessonDetailProvider(widget.testId)),
          ),
        ),
      );
    }

    final attemptsUrl = ApiEndpoints.lessonAttempts(widget.testId);
    final attemptsAsync = widget.isOfflineOnly
        ? const AsyncValue<List<AttemptDto>>.data([])
        : ref.watch(examAttemptsProvider(attemptsUrl));

    final bool isAttemptsLoading = attemptsAsync.isLoading;
    final bool hasRunningAttempt =
        attemptsAsync.valueOrNull?.any(
          (a) =>
              a.state?.toLowerCase() == 'running' ||
              a.state?.toLowerCase() == 'submitting',
        ) ??
        false;

    final bool hasCompletedAttempts =
        attemptsAsync.valueOrNull?.any(
          (a) => a.state?.toLowerCase() == 'completed',
        ) ??
        false;

    final bool isMetadataLoading =
        !(lesson?.isDetailFetched ?? false) && !lessonDetailAsync.hasError;

    final bool canResumePaused =
        ((exam?.pausedAttemptsCount ?? 0) > 0) &&
        !(exam?.disableAttemptResume ?? false);

    final bool isResuming =
        hasRunningAttempt || (!attemptsAsync.hasValue && canResumePaused);

    final bool isRetaking = hasCompletedAttempts && !isResuming;

    final bool isExpiredViewOnly = lesson?.hasEnded == true;
    final bool isAssessment = lesson?.type == LessonType.assessment;

    final bool showModeSelection =
        !isMetadataLoading &&
        exam != null &&
        exam.enableQuizMode == true &&
        !isResuming &&
        !widget.isOfflineOnly &&
        !isAssessment &&
        !isExpiredViewOnly;

    final bool isButtonEnabled =
        !isMetadataLoading &&
        !_isChoosingLanguage &&
        (!showModeSelection || !_isModeSheetOpen) &&
        !isExpiredViewOnly;

    final bool hideBottomBar = ExamPrescreenBottomBar.shouldHideBottomBar(
      isMetadataLoading: isMetadataLoading,
      isAttemptsLoading: isAttemptsLoading,
      isOfflineOnly: widget.isOfflineOnly,
    );

    return Stack(
      children: [
        LessonDetailShell(
          title: lesson?.title ?? exam?.title ?? l10n.examDetailsTitle,
          onBack: widget.onClose,
          stickyFooter: true,
          backgroundColor: design.colors.card,
          bottomBar: hideBottomBar
              ? null
              : ExamPrescreenBottomBar(
                  testId: widget.testId,
                  exam: exam,
                  lesson: lesson,
                  attemptsUrl: attemptsUrl,
                  isOfflineOnly: widget.isOfflineOnly,
                  isMetadataLoading: isMetadataLoading,
                  isAttemptsLoading: isAttemptsLoading,
                  isButtonEnabled: isButtonEnabled,
                  isResuming: isResuming,
                  isRetaking: isRetaking,
                  isChoosingLanguage: _isChoosingLanguage,
                  onStartOnline: () => _handleOnlineStart(
                    exam: exam,
                    fallbackSlug: lesson?.slug,
                    actionLabel: isResuming
                        ? l10n.resumeExamOnline
                        : isRetaking
                        ? l10n.retakeExamOnline
                        : l10n.startExamOnline,
                    isResuming: isResuming,
                    isPartial: false,
                    showModeSelection: showModeSelection,
                  ),
                  onRetakeIncorrect: () => _handleOnlineStart(
                    exam: exam,
                    fallbackSlug: lesson?.slug,
                    actionLabel: l10n.retakeIncorrectExamOnline,
                    isResuming: false,
                    isPartial: true,
                    showModeSelection: showModeSelection,
                  ),
                  onStartOffline: () => _handleStartOffline(exam),
                ),
          child: SafeArea(
            top: false,
            bottom: hideBottomBar,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                design.spacing.lg,
                design.spacing.md,
                design.spacing.lg,
                hideBottomBar ? design.spacing.md : 0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ExamPrescreenMetadata(
                    exam: exam,
                    lesson: lesson,
                    isMetadataLoading: isMetadataLoading,
                  ),
                  SizedBox(height: design.spacing.lg),
                  ExamHistorySection(
                    attemptsAsync: attemptsAsync,
                    exam: exam,
                    lesson: lesson,
                    isMetadataLoading: isMetadataLoading,
                    isOfflineOnly: widget.isOfflineOnly,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showModeSelection)
          ExamModeBottomSheet(
            isOpen: _isModeSheetOpen,
            onClose: () => setState(() => _isModeSheetOpen = false),
            onSelectMode: _handleSelectMode,
          ),
      ],
    );
  }
}
