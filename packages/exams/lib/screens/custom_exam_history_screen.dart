import 'dart:developer' as dev;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import '../models/review_route_payload.dart';
import '../providers/custom_exam_history_provider.dart';
import '../repositories/custom_exam_repository.dart';
import '../utils/custom_exam_history_formatter.dart';
import '../widgets/custom_exam_history/custom_exam_attempt_card.dart';
import '../widgets/custom_exam_history/custom_exam_history_state_view.dart';
import '../widgets/custom_exam_history/custom_exam_options_sheet.dart';
import '../widgets/custom_exam_history/custom_exam_rename_dialog.dart';

/// Presentation state for the Custom Exam History screen preview/tests.
enum CustomExamHistoryViewState { data, empty, loading, error }

/// Custom exam history screen displaying user attempts grouped by timeframe.
class CustomExamHistoryScreen extends ConsumerStatefulWidget {
  const CustomExamHistoryScreen({
    super.key,
    required this.courseId,
    this.initialState,
    this.onBack,
    this.onCreateCustomExam,
    this.onResumeAttempt,
    this.onReviewAttempt,
    this.onRetakeAttempt,
    this.onRenameAttempt,
  });

  final String courseId;
  final CustomExamHistoryViewState? initialState;
  final VoidCallback? onBack;
  final VoidCallback? onCreateCustomExam;
  final ValueChanged<CustomExamAttemptDto>? onResumeAttempt;
  final ValueChanged<CustomExamAttemptDto>? onReviewAttempt;
  final ValueChanged<CustomExamAttemptDto>? onRetakeAttempt;
  final void Function(CustomExamAttemptDto item, String newTitle)?
  onRenameAttempt;

  @override
  ConsumerState<CustomExamHistoryScreen> createState() =>
      _CustomExamHistoryScreenState();
}

class _CustomExamHistoryScreenState
    extends ConsumerState<CustomExamHistoryScreen> {
  CustomExamAttemptDto? _selectedSheetItem;
  bool _isSheetOpen = false;

  void _openOptionsSheet(CustomExamAttemptDto item) {
    setState(() {
      _selectedSheetItem = item;
      _isSheetOpen = true;
    });
  }

  void _closeOptionsSheet() {
    setState(() {
      _isSheetOpen = false;
    });
  }

  String _buildPlayerRoute(
    int attemptId, {
    required bool isQuizMode,
    bool isResume = false,
  }) =>
      '/exams/test/$attemptId/player?isQuizMode=$isQuizMode&isCustomTest=true'
      '${isResume ? '&isResume=true' : ''}';

  void _handleResume(CustomExamAttemptDto item) {
    _closeOptionsSheet();
    if (widget.onResumeAttempt != null) {
      widget.onResumeAttempt!(item);
    } else {
      final attempt = item.toAttemptDto();
      final attemptId = item.activeId;
      context.push(
        _buildPlayerRoute(
          attemptId,
          isQuizMode: item.isQuizMode,
          isResume: true,
        ),
        extra: attempt,
      );
    }
  }

  void _handleReview(CustomExamAttemptDto item) {
    _closeOptionsSheet();
    if (widget.onReviewAttempt != null) {
      widget.onReviewAttempt!(item);
    } else {
      final l10n = context.l10n;
      final attempt = item.toAttemptDto();
      final reviewId = item.reviewId.toString();
      context.push(
        '/exams/test/$reviewId/review-analytics',
        extra: ReviewRoutePayload(
          attempt: attempt,
          assessmentTitle: CustomExamHistoryFormatter.resolveTitle(
            l10n,
            item.title,
          ),
          questions: const [],
          attemptStates: const {},
        ),
      );
    }
  }

  Future<void> _handleRetake(CustomExamAttemptDto item) async {
    _closeOptionsSheet();
    final l10n = context.l10n;
    final displayTitle = CustomExamHistoryFormatter.resolveTitle(
      l10n,
      item.title,
    );
    final confirmed = await showConfirmationDialog(
      context,
      title: l10n.customExamHistoryRetakeDialogTitle,
      content: l10n.customExamHistoryRetakeDialogDesc(displayTitle),
      confirmText: l10n.customExamHistoryActionRetake,
      cancelText: l10n.labelCancel,
    );
    if (confirmed == true && mounted) {
      if (widget.onRetakeAttempt != null) {
        widget.onRetakeAttempt!(item);
      } else {
        AppToast.show(context, message: l10n.customExamHistoryRetakeStarting);
        try {
          final testMode = item.effectiveExamMode;
          final retakeQuizMode = item.isQuizMode;
          final request = CustomExamGenerationRequestDto(
            courseId: widget.courseId,
            testMode: testMode,
            questionnaires: item.questionnaires
                .map(
                  (q) => CustomExamQuestionnaireBlockDto(
                    subjects: q.subjects,
                    numberOfQuestions: q.noOfQuestions,
                    difficultyLevels: q.difficultyLevel,
                    questionTypes: q.questionTypes,
                  ),
                )
                .toList(),
          );
          final repository = ref.read(customExamRepositoryProvider);
          final attempt = await repository.generateCustomExam(request);
          final targetId = attempt.activeId;
          if (mounted && targetId != null) {
            context.push(
              _buildPlayerRoute(targetId, isQuizMode: retakeQuizMode),
              extra: attempt,
            );
          }
        } catch (e, st) {
          ref.read(sentryServiceProvider).captureException(e, stackTrace: st);
          if (mounted) {
            AppToast.show(context, message: l10n.customExamHistoryRetakeFailed);
          }
        }
      }
    }
  }

  Future<void> _handleRename(CustomExamAttemptDto item) async {
    _closeOptionsSheet();
    final l10n = context.l10n;
    final newTitle = await showCustomExamRenameDialog(
      context,
      currentTitle: CustomExamHistoryFormatter.resolveTitle(l10n, item.title),
    );

    if (newTitle == null || newTitle.isEmpty || !mounted) return;
    if (item.title.trim().isNotEmpty && newTitle == item.title.trim()) {
      return;
    }

    try {
      final updated = await ref
          .read(customExamHistoryProvider(widget.courseId).notifier)
          .renameAttempt(id: item.id.toString(), newTitle: newTitle);
      if (!mounted) return;
      if (widget.onRenameAttempt != null) {
        widget.onRenameAttempt!(updated, updated.title);
      }
      AppToast.show(context, message: l10n.customExamHistoryRenamedSuccess);
    } catch (e, st) {
      ref.read(sentryServiceProvider).captureException(e, stackTrace: st);
      if (mounted) {
        AppToast.show(context, message: l10n.customExamHistoryRenameFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = context.l10n;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      color: design.colors.surface,
      child: Stack(
        children: [
          Column(
            children: [
              AppHeader(
                title: l10n.customExamHistoryTitle,
                leading: AppBackButton(
                  onTap: () {
                    if (widget.onBack != null) {
                      widget.onBack!();
                    } else if (context.canPop()) {
                      context.pop();
                    }
                  },
                ),
              ),
              Expanded(child: _buildBody(design, bottomPadding)),
            ],
          ),

          // ── Options Bottom Sheet ────────────────────────────────────────────
          AppBottomSheet(
            isOpen: _isSheetOpen,
            onClose: _closeOptionsSheet,
            child: _selectedSheetItem != null
                ? CustomExamOptionsSheet(
                    item: _selectedSheetItem!,
                    onResume: () => _handleResume(_selectedSheetItem!),
                    onReview: () => _handleReview(_selectedSheetItem!),
                    onRetake: () => _handleRetake(_selectedSheetItem!),
                    onRename: () => _handleRename(_selectedSheetItem!),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(DesignConfig design, double bottomPadding) {
    if (widget.initialState != null) {
      switch (widget.initialState!) {
        case CustomExamHistoryViewState.loading:
          return _buildLoadingState(design);
        case CustomExamHistoryViewState.empty:
          return _buildEmptyState();
        case CustomExamHistoryViewState.error:
          return _buildErrorState();
        case CustomExamHistoryViewState.data:
          break;
      }
    }

    final historyAsync = ref.watch(customExamHistoryProvider(widget.courseId));
    return historyAsync.when(
      loading: () => _buildLoadingState(design),
      error: (error, stack) {
        if (kDebugMode) {
          dev.log(
            'Failed to load custom exam history',
            name: 'CustomExamHistoryScreen',
            error: error,
            stackTrace: stack,
          );
        }
        return _buildErrorState();
      },
      data: (items) {
        if (items.isEmpty) {
          return _buildEmptyState();
        }
        return _buildDataList(design, bottomPadding, items);
      },
    );
  }

  Widget _buildDataList(
    DesignConfig design,
    double bottomPadding,
    List<CustomExamAttemptDto> items,
  ) {
    final l10n = context.l10n;
    final groups = <String>[];
    for (final item in items) {
      final groupLabel = CustomExamHistoryFormatter.resolveGroup(l10n, item);
      if (!groups.contains(groupLabel)) {
        groups.add(groupLabel);
      }
    }
    return AppSemantics.scrollableList(
      label: l10n.customExamHistoryTitle,
      itemCount: items.length,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          design.spacing.md,
          0,
          design.spacing.md,
          40 + bottomPadding,
        ),
        children: [
          for (final group in groups) ...[
            Padding(
              padding: EdgeInsets.only(
                top: design.spacing.lg,
                bottom: design.spacing.sm,
                left: design.spacing.xs,
                right: design.spacing.xs,
              ),
              child: AppSemantics.header(
                label: group,
                child: AppText.subtitle(
                  group,
                  color: design.colors.textSecondary,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            ...items
                .where(
                  (item) =>
                      CustomExamHistoryFormatter.resolveGroup(l10n, item) ==
                      group,
                )
                .map(
                  (item) => Padding(
                    padding: EdgeInsets.only(bottom: design.spacing.md),
                    child: CustomExamAttemptCard(
                      item: item,
                      onMoreOptions: () => _openOptionsSheet(item),
                      onResume: () => _handleResume(item),
                      onReview: () => _handleReview(item),
                    ),
                  ),
                ),
          ],
          Padding(
            padding: EdgeInsets.only(top: design.spacing.lg),
            child: AppText.caption(
              l10n.customExamHistoryAllExamsLoaded,
              color: design.colors.textTertiary,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(DesignConfig design) {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: design.spacing.md),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: design.spacing.lg,
            bottom: design.spacing.sm,
            left: design.spacing.xs,
          ),
          child: Container(
            width: 90,
            height: 14,
            decoration: BoxDecoration(
              color: design.colors.skeleton,
              borderRadius: BorderRadius.circular(design.radius.sm),
            ),
          ),
        ),
        for (int i = 0; i < 4; i++)
          Padding(
            padding: EdgeInsets.only(bottom: design.spacing.md),
            child: AppCard(
              padding: EdgeInsets.all(design.spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 180,
                    height: 18,
                    decoration: BoxDecoration(
                      color: design.colors.skeleton,
                      borderRadius: BorderRadius.circular(design.radius.sm),
                    ),
                  ),
                  SizedBox(height: design.spacing.sm),
                  Container(
                    width: 240,
                    height: 14,
                    decoration: BoxDecoration(
                      color: design.colors.skeleton,
                      borderRadius: BorderRadius.circular(design.radius.sm),
                    ),
                  ),
                  SizedBox(height: design.spacing.md),
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 20,
                        decoration: BoxDecoration(
                          color: design.colors.skeleton,
                          borderRadius: BorderRadius.circular(design.radius.sm),
                        ),
                      ),
                      SizedBox(width: design.spacing.lg),
                      Container(
                        width: 56,
                        height: 20,
                        decoration: BoxDecoration(
                          color: design.colors.skeleton,
                          borderRadius: BorderRadius.circular(design.radius.sm),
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

  Widget _buildEmptyState() {
    final l10n = context.l10n;
    return CustomExamHistoryStateView(
      icon: LucideIcons.clipboardList,
      title: l10n.customExamHistoryNoExamsYet,
      description: l10n.customExamHistoryEmptyDesc,
      actionLabel: l10n.customExamHistoryCreateButton,
      onAction: () {
        if (widget.onCreateCustomExam != null) {
          widget.onCreateCustomExam!();
        } else if (context.canPop()) {
          context.pop();
        } else {
          context.push('/exams/create-custom-exam');
        }
      },
    );
  }

  Widget _buildErrorState() {
    final l10n = context.l10n;
    return CustomExamHistoryStateView(
      icon: LucideIcons.cloudOff,
      title: l10n.customExamHistoryErrorTitle,
      description: l10n.customExamHistoryErrorDesc,
      actionLabel: l10n.labelRetry,
      onAction: () {
        ref.invalidate(customExamHistoryProvider(widget.courseId));
      },
    );
  }
}
