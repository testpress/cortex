import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import '../providers/exam_providers.dart';
import '../repositories/exam_repository.dart';
import '../models/review_route_payload.dart';
import '../widgets/test_detail/test_header.dart';
import '../widgets/exam_language_picker.dart';
import '../widgets/test_detail/question_palette.dart';
import '../widgets/test_detail/question_palette_strategy.dart';
import '../widgets/test_detail/test_result_view.dart';
import '../widgets/test_detail/quiz_result_view.dart';
import '../widgets/test_detail/test_progress_section.dart';
import '../widgets/test_detail/test_question_card.dart';
import '../widgets/test_detail/submit_confirmation_dialog.dart';
import '../widgets/test_detail/pause_confirmation_dialog.dart';
import '../widgets/test_detail/sections_tab_bar.dart';

class TestDetailScreen extends ConsumerWidget {
  final String testId;
  final LessonDto? lesson;
  final bool isQuizMode;
  final bool isPartial;
  final bool isOfflineMode;
  final bool isCustomTest;
  final bool isResume;
  final VoidCallback onClose;

  final AttemptDto? attempt;

  const TestDetailScreen({
    super.key,
    required this.testId,
    this.lesson,
    this.attempt,
    this.isQuizMode = false,
    this.isPartial = false,
    this.isOfflineMode = false,
    this.isCustomTest = false,
    this.isResume = false,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isOfflineMode) {
      final offlineRepoAsync = ref.watch(
        offlineExamRepositoryFactoryProvider(testId),
      );
      return offlineRepoAsync.when(
        data: (repo) => ProviderScope(
          overrides: [
            examRepositoryProvider.overrideWithValue(repo),
            examAttemptProvider.overrideWith(ExamAttempt.new),
          ],
          child: _TestDetailContent(
            testId: testId,
            lesson: lesson,
            isQuizMode: isQuizMode,
            isPartial: isPartial,
            isOfflineMode: isOfflineMode,
            isCustomTest: isCustomTest,
            onClose: onClose,
          ),
        ),
        loading: () => Container(
          color: Design.of(context).colors.surface,
          child: const Center(child: AppLoadingIndicator()),
        ),
        error: (err, stack) {
          return AppErrorView(
            title: 'Cannot Start Exam',
            error: err,
            onRetry: () =>
                ref.invalidate(offlineExamRepositoryFactoryProvider(testId)),
          );
        },
      );
    }

    return _TestDetailContent(
      testId: testId,
      lesson: lesson,
      attempt: attempt,
      isQuizMode: isQuizMode,
      isPartial: isPartial,
      isOfflineMode: isOfflineMode,
      isCustomTest: isCustomTest,
      isResume: isResume,
      onClose: onClose,
    );
  }
}

class _TestDetailContent extends ConsumerStatefulWidget {
  final String testId;
  final LessonDto? lesson;
  final AttemptDto? attempt;
  final bool isQuizMode;
  final bool isPartial;
  final bool isOfflineMode;
  final bool isCustomTest;
  final bool isResume;
  final VoidCallback onClose;

  const _TestDetailContent({
    required this.testId,
    this.lesson,
    this.attempt,
    this.isQuizMode = false,
    this.isPartial = false,
    this.isOfflineMode = false,
    this.isCustomTest = false,
    this.isResume = false,
    required this.onClose,
  });

  @override
  ConsumerState<_TestDetailContent> createState() => _TestDetailContentState();
}

class _TestDetailContentState extends ConsumerState<_TestDetailContent> {
  final PageController _pageController = PageController();
  int _currentQuestionIndex = 0;
  int _activeSubjectIndex = 0;
  bool _showPalette = false;
  bool _showSubmitConfirmation = false;
  bool _showPauseConfirmation = false;
  bool _isPausing = false;
  bool _isSavingFileAnswer = false;
  final _originalFileNames = <String, String>{};
  final _pendingFileUploads = <String, String>{};
  final _loadingFileAnswers = <String>{};

  // Removed _dirtyAnswers to fix out-of-order submission drops.

  Future<void> _showOfflineToastIfNeeded() async {
    if (widget.isOfflineMode && mounted) {
      final hasInternet = await hasInternetConnection();
      if (!hasInternet && mounted) {
        AppToast.show(context, message: L10n.of(context).offlineExamSavedToast);
      }
    }
  }

  // Flash "Saved" indicator
  bool _isSavedVisible = false;
  Timer? _savedTimer;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        _initializeExam();
      }
    });
  }

  bool get _requiresFreshExamSettings =>
      !widget.isOfflineMode &&
      !widget.isCustomTest &&
      !widget.isQuizMode &&
      widget.attempt == null;

  ProviderBase<AsyncValue<LessonDto?>> get _lessonProvider =>
      _requiresFreshExamSettings
      ? onlineExamLessonProvider(widget.testId)
      : lessonDetailProvider(widget.testId);

  void _initializeExam() {
    var state = ref.read(examAttemptProvider);
    var status = state.status;

    if (status != ExamAttemptStatus.idle &&
        status != ExamAttemptStatus.error &&
        state.exam?.id == widget.testId) {
      return;
    }

    final fetchedLesson =
        widget.isCustomTest || (widget.isOfflineMode && widget.lesson != null)
        ? null
        : ref.read(_lessonProvider).valueOrNull;
    // Intentionally fail closed: a stale cached lesson can carry an outdated
    // enforceContinuousTimer or pausedAttemptsCount and start in the wrong timer mode.
    if (_requiresFreshExamSettings && fetchedLesson == null) return;

    var didReset = false;
    if (state.exam != null && state.exam?.id != widget.testId) {
      ref.read(examAttemptProvider.notifier).reset();
      state = ref.read(examAttemptProvider);
      status = state.status;
      didReset = true;
    }

    // After a reset, reset() may not reflect synchronously in ref.read().
    // If we just reset because the exam changed, we must start the new exam
    // regardless of the stale status value.
    if (didReset ||
        status == ExamAttemptStatus.idle ||
        (status == ExamAttemptStatus.loading && state.exam == null)) {
      if (widget.attempt != null) {
        ref
            .read(examAttemptProvider.notifier)
            .startCustomExam(
              widget.attempt!,
              isQuizMode: widget.isQuizMode,
              isResume: widget.isResume,
            );
        return;
      }

      final lesson = fetchedLesson?.mergeWith(widget.lesson) ?? widget.lesson;

      final attemptsUrl =
          fetchedLesson?.attemptsUrl ?? widget.lesson?.attemptsUrl;

      final embeddedExam = lesson?.exam;

      if (lesson != null && attemptsUrl != null && attemptsUrl.isNotEmpty) {
        ref
            .read(examAttemptProvider.notifier)
            .startCourseLinkedExam(
              ExamDto(
                id: lesson.id,
                slug: embeddedExam?.slug ?? lesson.slug,
                languages: {
                  ...?embeddedExam?.languages,
                  ...ref
                      .read(examQuestionLanguageProvider(widget.testId))
                      .labels,
                },
                title: lesson.title,
                duration: embeddedExam?.duration ?? lesson.duration,
                questionCount: embeddedExam?.questionCount ?? 0,
                attemptsUrl: attemptsUrl,
                markPerQuestion: embeddedExam?.markPerQuestion,
                negativeMarks: embeddedExam?.negativeMarks,
                pausedAttemptsCount: lesson.pausedAttemptsCount > 0
                    ? lesson.pausedAttemptsCount
                    : (embeddedExam?.pausedAttemptsCount ?? 0),
                disableAttemptResume:
                    lesson.disableAttemptResume ||
                    (embeddedExam?.disableAttemptResume ?? false),
                enforceContinuousTimer:
                    embeddedExam?.enforceContinuousTimer ?? false,
                allowRetake:
                    lesson.allowRetake && (embeddedExam?.allowRetake ?? true),
                maxRetakes: lesson.maxRetakes != -1
                    ? lesson.maxRetakes
                    : (embeddedExam?.maxRetakes ?? -1),
                hasInstructions: embeddedExam?.hasInstructions ?? false,
                showAnalytics: embeddedExam?.showAnalytics ?? false,
                enableExplicitSkipOption:
                    embeddedExam?.enableExplicitSkipOption ?? false,
                allowPreemptiveSectionEnding:
                    embeddedExam?.allowPreemptiveSectionEnding ?? false,
              ),
              attemptsUrl,
              isQuizMode: widget.isQuizMode,
              isPartial: widget.isPartial,
              isCustomTest: widget.isCustomTest,
            );
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _savedTimer?.cancel();
    super.dispose();
  }

  void _showSavedIndicator() {
    _savedTimer?.cancel();
    setState(() => _isSavedVisible = true);
    _savedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isSavedVisible = false);
    });
  }

  String _formatTime(int seconds) {
    final h = (seconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((seconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return h == '00' ? '$m:$s' : '$h:$m:$s';
  }

  Future<bool> _chooseQuestionLanguage(
    ExamAttemptState state, {
    String? confirmLabel,
  }) async {
    final provider = examQuestionLanguageProvider(widget.testId);
    final preference = ref.read(provider);
    final codes = state.questionLanguages;
    if (codes.length < 2) return true;

    final language = await showExamLanguagePicker(
      context,
      languages: {
        for (final code in codes)
          code: preference.labels[code] ?? state.exam?.languages[code] ?? '',
      },
      selectedLanguage: preference.selected,
      confirmLabel: confirmLabel,
    );
    if (!mounted || language == null) return false;
    ref.read(provider.notifier).selectLanguage(language);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final state = ref.watch(examAttemptProvider);
    final needsLesson =
        !widget.isCustomTest &&
        !(widget.isOfflineMode && widget.lesson != null) &&
        (!_requiresFreshExamSettings ||
            state.status == ExamAttemptStatus.idle ||
            state.status == ExamAttemptStatus.loading ||
            state.exam?.id != widget.testId);
    final lessonDetailAsync = needsLesson
        ? ref.watch(_lessonProvider)
        : const AsyncValue<LessonDto?>.data(null);

    if (needsLesson) {
      ref.listen<AsyncValue<LessonDto?>>(_lessonProvider, (previous, next) {
        next.whenData((lesson) {
          if (lesson != null) {
            _initializeExam();
          }
        });
      });
    }

    ref.listen<ExamAttemptState>(examAttemptProvider, (previous, next) {
      if (previous?.status != ExamAttemptStatus.inProgress &&
          next.status == ExamAttemptStatus.inProgress) {
        // Just loaded the exam (or resumed it), jump to the initial question index
        setState(() {
          _currentQuestionIndex = next.currentQuestionIndex;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_pageController.hasClients) {
            _pageController.jumpToPage(next.currentQuestionIndex);
          }
        });
      } else if (previous != null &&
          previous.status == ExamAttemptStatus.inProgress &&
          previous.currentSectionIndex != next.currentSectionIndex) {
        // User changed sections, reset to 0
        setState(() {
          _currentQuestionIndex = 0;
        });
        if (_pageController.hasClients) {
          _pageController.jumpToPage(0);
        }
      }
    });

    if (state.status == ExamAttemptStatus.idle ||
        state.status == ExamAttemptStatus.loading) {
      final lesson = lessonDetailAsync.valueOrNull;
      final attemptsUrl = lesson?.attemptsUrl ?? widget.lesson?.attemptsUrl;
      if (lesson != null && (attemptsUrl == null || attemptsUrl.isEmpty)) {
        if (lesson.isScheduled) {
          final scheduledMsg = lesson.scheduledMessage;
          final detailMessage =
              (scheduledMsg != null && scheduledMsg.isNotEmpty)
              ? scheduledMsg
              : l10n.liveStreamScheduledDefault;

          return Container(
            color: design.colors.surface,
            child: ContentNoticeView(
              icon: LucideIcons.calendarClock,
              title: l10n.liveStreamScheduledDefault,
              message: detailMessage,
            ),
          );
        }
        return Container(
          color: design.colors.surface,
          child: Center(
            child: AppText.body(
              l10n.errorCannotStartExam,
              color: design.colors.textSecondary,
            ),
          ),
        );
      }

      // If the exam is already loading via ExamRepository, just show the loading indicator.
      // This prevents network failures in lessonDetailAsync from blocking offline exams.
      if (state.status == ExamAttemptStatus.loading && widget.lesson != null) {
        return Container(
          color: design.colors.surface,
          child: const Center(child: AppLoadingIndicator()),
        );
      }

      return lessonDetailAsync.when(
        data: (lesson) => Container(
          color: design.colors.surface,
          child: const Center(child: AppLoadingIndicator()),
        ),
        loading: () => Container(
          color: design.colors.surface,
          child: const Center(child: AppLoadingIndicator()),
        ),
        error: (err, stack) {
          return AppErrorView(
            error: err,
            onRetry: () => ref.invalidate(_lessonProvider),
          );
        },
      );
    }

    if (state.status == ExamAttemptStatus.submitting) {
      return PopScope(
        canPop: false,
        child: Container(
          color: design.colors.surface,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AppLoadingIndicator(),
                SizedBox(height: design.spacing.md),
                AppText.body(
                  l10n.testSubmitting,
                  color: design.colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (state.status == ExamAttemptStatus.error) {
      return Container(
        color: design.colors.surface,
        padding: EdgeInsets.all(design.spacing.xl),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                LucideIcons.alertCircle,
                size: 48,
                color: design.colors.accent5,
              ),
              SizedBox(height: design.spacing.lg),
              AppText.title(
                l10n.errorCannotStartExam,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: design.spacing.sm),
              AppText.body(
                state.errorMessage == ExamErrorCodes.offlineDataNotFound
                    ? l10n.errorOfflineDataNotFound
                    : (state.errorMessage ?? l10n.errorUnknownOccurred),
                textAlign: TextAlign.center,
                color: design.colors.textSecondary,
              ),
              SizedBox(height: design.spacing.xl),
              AppButton(
                label: l10n.actionGoBack,
                onPressed: () => context.pop(),
              ),
            ],
          ),
        ),
      );
    }

    final selectedLanguage = ref
        .watch(examQuestionLanguageProvider(widget.testId))
        .selected;
    final List<String> subjects = [];
    for (final q in state.questions) {
      if (!subjects.contains(q.subject)) {
        subjects.add(q.subject);
      }
    }

    final bool useSections =
        state.sections.length > 1 && state.attempt?.hasSectionalLock == true;
    final bool useFlexibleSections =
        state.sections.length > 1 && state.attempt?.hasSectionalLock == false;

    // --- Parse and Group Questions for Flexible Sections ---
    List<QuestionDto> allQuestions = List.of(state.questions);
    List<SectionDto> localSections = List.of(state.sections);

    if (useFlexibleSections && allQuestions.isNotEmpty) {
      final sectionGroups = <String, List<QuestionDto>>{};
      for (final q in state.questions) {
        final secName = q.sectionName ?? 'General';
        sectionGroups.putIfAbsent(secName, () => []).add(q);
      }

      allQuestions = [];
      localSections = [];
      for (final entry in sectionGroups.entries) {
        allQuestions.addAll(entry.value);
        localSections.add(
          SectionDto(
            id: '',
            name: entry.key,
            state: 'Not Started',
            order: localSections.length,
            questionsCount: entry.value.length,
          ),
        );
      }
    }

    if (allQuestions.isEmpty) {
      return Container(
        color: design.colors.surface,
        child: Center(child: AppText.body(l10n.noQuestionsFound)),
      );
    }

    final safeIndex = _currentQuestionIndex < allQuestions.length
        ? _currentQuestionIndex
        : 0;
    final question = allQuestions[safeIndex];

    // Map the current question to its subject for the UI
    final currentSubject = question.subject;
    final currentSubjectIndex = subjects.indexOf(currentSubject);

    // Count answered questions overall (across all sections)
    final answeredCount = state.answers.entries
        .where((e) => e.value.hasAnswer)
        .length;

    // Count answered questions for the current section only
    final sectionAnsweredCount = allQuestions
        .where((q) => state.answers[q.id]?.hasAnswer ?? false)
        .length;

    // Calculate global question position and total question count across all sections
    int globalOffset = 0;
    if (useSections) {
      for (int i = 0; i < state.currentSectionIndex; i++) {
        if (i < localSections.length) {
          globalOffset += localSections[i].questionsCount ?? 0;
        }
      }
    }
    final globalCurrentIndex = globalOffset + safeIndex;

    final globalTotalCount =
        state.attempt?.totalQuestions ??
        localSections.fold<int>(0, (sum, s) => sum + (s.questionsCount ?? 0));
    final displayTotalCount = globalTotalCount > 0
        ? globalTotalCount
        : allQuestions.length;

    // Determine whether there are more tabs to navigate to after this one.
    final hasNextSection =
        useSections && state.currentSectionIndex < localSections.length - 1;

    // --- Compute Tabs & Active Index ---
    final List<String> tabNames = [];
    int activeTabIndex = 0;

    if (useSections || useFlexibleSections) {
      tabNames.addAll(localSections.map((s) => s.name));

      if (useSections) {
        activeTabIndex = state.currentSectionIndex;
      } else {
        // Flexible sections: calculate which section we are in based on safeIndex
        int offset = 0;
        for (int i = 0; i < localSections.length; i++) {
          offset += localSections[i].questionsCount ?? 0;
          if (safeIndex < offset) {
            activeTabIndex = i;
            break;
          }
        }
      }
    } else {
      if (subjects.length > 1) {
        tabNames.addAll(subjects);
      }
      activeTabIndex = currentSubjectIndex != -1
          ? currentSubjectIndex
          : _activeSubjectIndex;
    }

    final bool hasSectionalLock =
        useSections && state.attempt?.hasSectionalLock == true;
    final bool allowPreemptiveEnding =
        state.exam?.allowPreemptiveSectionEnding ?? false;
    final bool isSectionLocked = hasSectionalLock && !allowPreemptiveEnding;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || _isSavingFileAnswer) return;
        setState(() => _showPauseConfirmation = true);
      },
      child: Container(
        color: design.colors.surface,
        child: Stack(
          children: [
            Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: design.colors.card,
                    border: Border(
                      bottom: BorderSide(color: design.colors.border, width: 1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TestHeader(
                        exam: state.exam!,
                        timeFormatted: _formatTime(state.remainingSeconds),
                        isQuizMode: state.isQuizMode,
                        onChooseLanguage: state.questionLanguages.length > 1
                            ? () => _chooseQuestionLanguage(state)
                            : null,
                        onExit: () {
                          if (!_isSavingFileAnswer) {
                            setState(() => _showPauseConfirmation = true);
                          }
                        },
                      ),
                      if (!state.isQuizMode)
                        SectionsTabBar(
                          tabNames: tabNames,
                          activeIndex: activeTabIndex,
                          // Tabs stay locked during sectional lock; learners can only advance sequentially via Next Section.
                          isLocked: hasSectionalLock,
                          onTabSelected: (index) {
                            if (hasSectionalLock) {
                              return;
                            }
                            // No need to manually submit dirty questions; answers are immediately queued to the repository.
                            if (useSections) {
                              ref
                                  .read(examAttemptProvider.notifier)
                                  .switchSection(index);
                            } else if (useFlexibleSections) {
                              // Jump to the first question of the selected flexible section
                              int targetIndex = 0;
                              for (int i = 0; i < index; i++) {
                                targetIndex +=
                                    localSections[i].questionsCount ?? 0;
                              }
                              if (targetIndex < allQuestions.length) {
                                _pageController.jumpToPage(targetIndex);
                              }
                            } else {
                              // Jump to the first question of this subject
                              final targetSubject = subjects[index];
                              final targetIndex = allQuestions.indexWhere(
                                (q) => q.subject == targetSubject,
                              );
                              if (targetIndex != -1) {
                                _pageController.jumpToPage(targetIndex);
                              }
                            }
                          },
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      TestProgressSection(
                        currentQuestionIndex: globalCurrentIndex,
                        totalQuestions: displayTotalCount,
                        isSavedVisible: _isSavedVisible,
                        answeredCount: answeredCount,
                      ),
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          allowImplicitScrolling: true,
                          onPageChanged: (index) {
                            // No need to manually submit dirty questions; answers are immediately queued to the repository.
                            setState(() {
                              _currentQuestionIndex = index;
                              // Sync subject index if needed
                              final q = allQuestions[index];
                              final sIdx = subjects.indexOf(q.subject);
                              if (sIdx != -1) _activeSubjectIndex = sIdx;
                            });
                          },
                          itemCount: allQuestions.length,
                          itemBuilder: (context, index) {
                            final q = allQuestions[index];
                            final a = state.answers[q.id];
                            final isFileQuestion = q.type == 'fileUpload';
                            final isFileLookupIncomplete =
                                isFileQuestion &&
                                _canEditFileAnswers(state) &&
                                a?.files == null;
                            final isLast = index == allQuestions.length - 1;
                            final canGoNext = isLast ? !isSectionLocked : true;

                            final canExplicitlySkip =
                                state.exam?.enableExplicitSkipOption == true &&
                                q.supportsExplicitSkip;
                            final quizChecked =
                                state.checkedQuestions.contains(q.id) ||
                                (state.isQuizMode &&
                                    q.explicitlySkipped &&
                                    a?.explicitlySkipped == true);

                            return TestQuestionCard(
                              key: ValueKey(q.id),
                              question: q.inLanguage(selectedLanguage),
                              answer: a,
                              fileAnswer: isFileQuestion
                                  ? _buildFileAnswer(state, q)
                                  : null,
                              isMarked: a?.isMarked ?? false,
                              canGoPrevious: index > 0,
                              canGoNext: canGoNext,
                              isLastQuestion: isLast,
                              finishLabel: isLast && hasNextSection
                                  ? l10n.nextSection
                                  : null,
                              answeredCount: sectionAnsweredCount,
                              totalQuestions: allQuestions.length,
                              onPaletteTap: () =>
                                  setState(() => _showPalette = true),
                              onToggleMark: isFileLookupIncomplete
                                  ? null
                                  : () => _handleToggleMark(state, q),
                              onClearResponse: isFileLookupIncomplete
                                  ? null
                                  : () => _handleClearResponse(state, q),
                              onPrevious: () {
                                if (index > 0) {
                                  if (MotionPreferences.shouldAnimate(
                                    context,
                                  )) {
                                    _pageController.previousPage(
                                      duration: MotionPreferences.duration(
                                        context,
                                        design.motion.normal,
                                      ),
                                      curve: MotionPreferences.curve(
                                        context,
                                        design.motion.easeInOut,
                                      ),
                                    );
                                  } else {
                                    _pageController.jumpToPage(index - 1);
                                  }
                                }
                              },
                              onNext: () {
                                if (_isSavingFileAnswer && isLast) return;
                                if (index < allQuestions.length - 1) {
                                  if (MotionPreferences.shouldAnimate(
                                    context,
                                  )) {
                                    _pageController.nextPage(
                                      duration: MotionPreferences.duration(
                                        context,
                                        design.motion.normal,
                                      ),
                                      curve: MotionPreferences.curve(
                                        context,
                                        design.motion.easeInOut,
                                      ),
                                    );
                                  } else {
                                    _pageController.jumpToPage(index + 1);
                                  }
                                } else if (hasNextSection && !isSectionLocked) {
                                  // No need to manually submit dirty questions; answers are immediately queued.
                                  ref
                                      .read(examAttemptProvider.notifier)
                                      .switchSection(
                                        state.currentSectionIndex + 1,
                                      );
                                } else if (!isSectionLocked) {
                                  setState(
                                    () => _showSubmitConfirmation = true,
                                  );
                                }
                              },
                              showExplicitSkip: canExplicitlySkip,
                              onExplicitSkip: canExplicitlySkip && !quizChecked
                                  ? () => _handleExplicitSkip(state, q)
                                  : null,
                              onOptionSelect: (message) {
                                if (quizChecked) {
                                  return;
                                }
                                _handleHtmlMessage(state, q, message);
                              },
                              isQuizMode: state.isQuizMode,
                              isQuizChecked: quizChecked,
                              quizReview: state.quizReviews[q.id],
                              onCheck: isFileQuestion
                                  ? null
                                  : () async {
                                      if (a != null) {
                                        try {
                                          await ref
                                              .read(
                                                examAttemptProvider.notifier,
                                              )
                                              .checkQuizAnswer(q.id, a);
                                        } catch (e, st) {
                                          ref
                                              .read(sentryServiceProvider)
                                              .captureException(
                                                e,
                                                stackTrace: st,
                                              );
                                          if (context.mounted) {
                                            AppToast.show(
                                              context,
                                              message: L10n.of(
                                                context,
                                              ).errorUnknownOccurred,
                                              isError: true,
                                            );
                                          }
                                        }
                                      }
                                    },
                            );
                          },
                        ),
                      ),
                      SizedBox(
                        height:
                            MediaQuery.of(context).padding.bottom +
                            design.spacing.md,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_showPalette)
              QuestionPalette(
                questions: allQuestions,
                answers: state.answers,
                onClose: () => setState(() => _showPalette = false),
                onQuestionSelected: (index) {
                  setState(() {
                    _currentQuestionIndex = index;
                    _showPalette = false;
                  });
                  _pageController.jumpToPage(index);
                },
                strategy: const TestTakingStrategy(),
              ),
            if (_showSubmitConfirmation)
              SubmitConfirmationDialog(
                answeredCount: answeredCount,
                totalCount: displayTotalCount,
                onCancel: () => setState(() => _showSubmitConfirmation = false),
                onSubmit: () async {
                  if (_isSavingFileAnswer) return;
                  setState(() => _showSubmitConfirmation = false);

                  // Answers are already queued in the repository; endExam flushes them.

                  await ref.read(examAttemptProvider.notifier).endExam();
                  await _showOfflineToastIfNeeded();
                },
              ),
            if (_showPauseConfirmation)
              PauseConfirmationDialog(
                disablePause:
                    state.exam?.disableAttemptResume ??
                    widget.lesson?.disableAttemptResume ??
                    false,
                onCancel: () {
                  if (!_isPausing) {
                    setState(() => _showPauseConfirmation = false);
                  }
                },
                onPause: () async {
                  if (_isSavingFileAnswer || _isPausing) return;
                  _isPausing = true;
                  try {
                    await ref.read(examAttemptProvider.notifier).pauseExam();
                  } catch (_) {
                    if (context.mounted) {
                      AppToast.show(context, message: l10n.errorGenericMessage);
                    }
                    return;
                  } finally {
                    _isPausing = false;
                  }
                  if (!mounted) return;
                  setState(() => _showPauseConfirmation = false);
                  ref.read(examAttemptProvider.notifier).reset();
                  widget.onClose();
                },
                onEnd: () async {
                  if (_isSavingFileAnswer || _isPausing) return;
                  setState(() => _showPauseConfirmation = false);

                  // Answers are already queued in the repository; endExam flushes them.

                  await ref.read(examAttemptProvider.notifier).endExam();
                  await _showOfflineToastIfNeeded();
                },
              ),
            if (state.status == ExamAttemptStatus.completed)
              state.isQuizMode
                  ? QuizResultView(
                      score: state.attempt?.score,
                      allowRetake:
                          widget.lesson?.allowRetake != false &&
                          (state.exam?.allowRetake ?? true),
                      isOffline: widget.isOfflineMode,
                      onRetake: () async {
                        final confirmed = await _chooseQuestionLanguage(
                          state,
                          confirmLabel: l10n.retakeExamOnline,
                        );
                        if (!confirmed || !mounted) return;
                        ref.read(examAttemptProvider.notifier).reset();
                        setState(() {
                          _currentQuestionIndex = 0;
                          _showPalette = false;
                          _showSubmitConfirmation = false;
                          _showPauseConfirmation = false;
                        });
                        final lesson = widget.lesson;
                        if (lesson != null && lesson.attemptsUrl != null) {
                          ref
                              .read(examAttemptProvider.notifier)
                              .startCourseLinkedExam(
                                state.exam!,
                                lesson.attemptsUrl!,
                                isQuizMode: true,
                              );
                        } else {
                          ref
                              .read(examAttemptProvider.notifier)
                              .startStandaloneExam(
                                state.exam!,
                                isQuizMode: true,
                              );
                        }
                      },
                      onClose: widget.onClose,
                    )
                  : TestResultView(
                      score: state.attempt?.score,
                      isOffline: widget.isOfflineMode,
                      onReview: () => _openAnalytics(state),
                      onClose: widget.onClose,
                    ),
          ],
        ),
      ),
    );
  }

  void _handleHtmlMessage(
    ExamAttemptState state,
    QuestionDto question,
    String message,
  ) {
    try {
      final data = jsonDecode(message);
      if (data is Map<String, dynamic>) {
        if (data['type'] == 'optionSelect') {
          _handleOptionSelect(state, question, data['id'].toString());
          return;
        } else if (data['type'] == 'inputChange') {
          _handleInputChange(state, question, data['value'].toString());
          return;
        }
      }
    } catch (_) {}
    _handleOptionSelect(state, question, message);
  }

  void _handleInputChange(
    ExamAttemptState state,
    QuestionDto question,
    String text,
  ) {
    if (question.type == 'essay') {
      ref.read(examAttemptProvider.notifier).updateEssayText(question.id, text);
    } else {
      ref.read(examAttemptProvider.notifier).updateShortText(question.id, text);
    }

    // The ExamRepository automatically queues this text for submission.
    if (!state.isQuizMode) {
      _showSavedIndicator();
    }
  }

  bool _canEditFileAnswers(ExamAttemptState state) =>
      !widget.isOfflineMode &&
      !state.isQuizMode &&
      state.status == ExamAttemptStatus.inProgress;

  Widget _buildFileAnswer(ExamAttemptState state, QuestionDto question) {
    final l10n = L10n.of(context);
    if (widget.isOfflineMode || state.isQuizMode) {
      return AppText.body(l10n.examFilesOnlineModeOnly);
    }

    final canEdit = _canEditFileAnswers(state) && !_isSavingFileAnswer;
    final design = Design.of(context);
    final files = state.answers[question.id]?.files;
    if (files == null) {
      final isLoading = _loadingFileAnswers.contains(question.id);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: AppText.bodySmall(
              isLoading ? l10n.labelLoading : l10n.errorGenericMessage,
            ),
          ),
          SizedBox(height: design.spacing.sm),
          AppButton.secondary(
            label: l10n.labelRetry,
            loading: isLoading,
            onPressed: _canEditFileAnswers(state)
                ? () => _reloadFileAnswer(question)
                : null,
          ),
        ],
      );
    }

    return Stack(
      children: [
        Positioned.fill(
          top: design.spacing.xs,
          bottom: design.spacing.xs,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: design.colors.surface,
              borderRadius: design.radius.button,
              border: Border.all(color: design.colors.border),
            ),
          ),
        ),
        if (files.isEmpty)
          AppButton.secondary(
            label: _pendingFileUploads.containsKey(question.id)
                ? l10n.labelRetry
                : l10n.examAttachFile,
            backgroundColor: design.colors.transparent,
            borderColor: design.colors.transparent,
            padding: EdgeInsets.symmetric(horizontal: design.spacing.md),
            leading: Icon(LucideIcons.paperclip, size: design.iconSize.sm),
            loading: _isSavingFileAnswer,
            onPressed: canEdit
                ? () => _updateFileAnswer(
                    state,
                    question,
                    () => _pickAndUploadExamFile(state, question),
                  )
                : null,
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: design.spacing.md,
                vertical: design.spacing.sm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (index, path) in files.indexed)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.paperclip,
                          size: design.iconSize.sm,
                          color: design.colors.textPrimary,
                        ),
                        SizedBox(width: design.spacing.sm),
                        Flexible(
                          child: AppText.label(
                            _originalFileNames[path] ??
                                l10n.examFileAttachment(index + 1),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _reloadFileAnswer(QuestionDto question) async {
    if (_loadingFileAnswers.contains(question.id)) return;
    final repository = ref.read(examRepositoryProvider);
    final sentry = ref.read(sentryServiceProvider);
    setState(() => _loadingFileAnswers.add(question.id));
    try {
      await repository.reloadAnswerFiles(question);
    } catch (error, stackTrace) {
      unawaited(sentry.captureException(error, stackTrace: stackTrace));
    } finally {
      if (mounted) setState(() => _loadingFileAnswers.remove(question.id));
    }
  }

  Future<List<String>?> _pickAndUploadExamFile(
    ExamAttemptState state,
    QuestionDto question,
  ) async {
    if (state.answers[question.id]?.files?.isNotEmpty == true) return null;
    final pending = _pendingFileUploads[question.id];
    if (pending != null) return [pending];

    final selection = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (selection == null || !mounted) return null;
    final current = ref.read(examAttemptProvider);
    if (!_canEditFileAnswers(current) ||
        current.attempt?.activeId != state.attempt?.activeId ||
        current.answers[question.id]?.files?.isNotEmpty == true) {
      return null;
    }

    final file = selection.files.single;
    if (file.size > 50 * 1024 * 1024) {
      AppToast.show(
        context,
        message: L10n.of(context).examFileTooLarge,
        isError: true,
      );
      return null;
    }
    final localPath = file.path;
    if (localPath == null) throw StateError('The selected file has no path.');

    final path = await ref
        .read(examRepositoryProvider)
        .uploadAnswerFile(File(localPath));
    _originalFileNames[path] = file.name;
    _pendingFileUploads[question.id] = path;
    return [path];
  }

  Future<void> _updateFileAnswer(
    ExamAttemptState state,
    QuestionDto question,
    Future<List<String>?> Function() prepareFiles, {
    bool? markForReview,
  }) async {
    if (!_canEditFileAnswers(state) ||
        _isSavingFileAnswer ||
        state.attempt?.activeId == null ||
        state.answers[question.id]?.files == null) {
      return;
    }
    final sentry = ref.read(sentryServiceProvider);
    setState(() => _isSavingFileAnswer = true);
    try {
      final files = await prepareFiles();
      if (files == null || !mounted) return;
      final current = ref.read(examAttemptProvider);
      if (current.attempt?.activeId != state.attempt?.activeId) return;

      await ref
          .read(examAttemptProvider.notifier)
          .submitAnswer(
            question.id,
            AnswerDto(
              questionId: question.id,
              selectedOptions: const [],
              review:
                  markForReview ??
                  current.answers[question.id]?.review ??
                  false,
              files: files,
            ),
          );
      if (files.contains(_pendingFileUploads[question.id])) {
        _pendingFileUploads.remove(question.id);
      }
      if (mounted) _showSavedIndicator();
    } catch (error, stackTrace) {
      unawaited(sentry.captureException(error, stackTrace: stackTrace));
      if (mounted) {
        AppToast.show(
          context,
          message: L10n.of(context).examFileSaveFailed,
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingFileAnswer = false);
    }
  }

  void _handleOptionSelect(
    ExamAttemptState state,
    QuestionDto question,
    String optionId,
  ) {
    final currentAnswer =
        state.answers[question.id] ??
        AnswerDto(questionId: question.id, selectedOptions: []);

    List<String> newSelections;
    if (question.type == 'multipleSelect') {
      newSelections = List.from(currentAnswer.selectedOptions);
      if (newSelections.contains(optionId)) {
        newSelections.remove(optionId);
      } else {
        newSelections.add(optionId);
      }
    } else {
      newSelections = [optionId];
    }

    final newAnswer = AnswerDto(
      questionId: question.id,
      selectedOptions: newSelections,
      explicitlySkipped:
          state.exam?.enableExplicitSkipOption == true &&
              question.supportsExplicitSkip
          ? false
          : null,
      isMarked: currentAnswer.isMarked,
    );
    if (state.isQuizMode) {
      ref
          .read(examAttemptProvider.notifier)
          .updateLocalAnswer(question.id, newAnswer);
    } else {
      ref
          .read(examAttemptProvider.notifier)
          .submitAnswer(question.id, newAnswer);
      _showSavedIndicator();
    }
  }

  void _handleExplicitSkip(ExamAttemptState state, QuestionDto question) {
    final answer = AnswerDto(
      questionId: question.id,
      selectedOptions: const [],
      review: state.answers[question.id]?.review ?? false,
      explicitlySkipped: true,
    );
    final controller = ref.read(examAttemptProvider.notifier);
    if (state.isQuizMode) {
      controller.updateLocalAnswer(question.id, answer);
    } else {
      controller.submitAnswer(question.id, answer);
      _showSavedIndicator();
    }
  }

  void _handleToggleMark(ExamAttemptState state, QuestionDto question) {
    if (question.type == 'fileUpload' && _canEditFileAnswers(state)) {
      final answer = state.answers[question.id];
      final files = answer?.files;
      if (files == null) return;
      _updateFileAnswer(
        state,
        question,
        () async => files,
        markForReview: !(answer?.isMarked ?? false),
      );
      return;
    }
    final currentAnswer =
        state.answers[question.id] ??
        AnswerDto(questionId: question.id, selectedOptions: []);

    final newAnswer = AnswerDto(
      questionId: question.id,
      selectedOptions: currentAnswer.selectedOptions,
      explicitlySkipped: currentAnswer.explicitlySkipped,
      shortText: currentAnswer.shortText,
      essayText: currentAnswer.essayText,
      isMarked: !currentAnswer.isMarked,
    );

    if (state.isQuizMode) {
      ref
          .read(examAttemptProvider.notifier)
          .updateLocalAnswer(question.id, newAnswer);
    } else {
      ref
          .read(examAttemptProvider.notifier)
          .submitAnswer(question.id, newAnswer);
      _showSavedIndicator();
    }
  }

  void _handleClearResponse(ExamAttemptState state, QuestionDto question) {
    final currentAnswer = state.answers[question.id];
    if (currentAnswer == null ||
        (!currentAnswer.hasAnswer && currentAnswer.explicitlySkipped != true)) {
      return;
    }
    if (question.type == 'fileUpload') {
      _updateFileAnswer(state, question, () async => []);
      return;
    }

    final newAnswer = AnswerDto(
      questionId: question.id,
      selectedOptions: [],
      explicitlySkipped: currentAnswer.explicitlySkipped != null ? false : null,
      shortText: null,
      essayText: null,
      isMarked: currentAnswer.isMarked,
    );

    if (state.isQuizMode) {
      ref
          .read(examAttemptProvider.notifier)
          .updateLocalAnswer(question.id, newAnswer);
    } else {
      ref
          .read(examAttemptProvider.notifier)
          .submitAnswer(question.id, newAnswer);
      _showSavedIndicator();
    }
  }

  void _openAnalytics(ExamAttemptState state) {
    final currentPath = GoRouterState.of(context).uri.path;
    final reviewPath = currentPath.replaceFirst('/player', '/review-analytics');
    context.push(
      reviewPath,
      extra: ReviewRoutePayload(
        assessmentTitle: state.exam!.title,
        questions: state.questions,
        attemptStates: state.answers,
        attempt: state.attempt,
        exam: state.exam,
      ),
    );
  }
}
