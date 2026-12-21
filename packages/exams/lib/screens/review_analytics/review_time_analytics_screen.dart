import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../providers/exam_providers.dart';
import 'widgets/analytics_header.dart';

final _timeAnalyticsProvider = FutureProvider.autoDispose
    .family<List<ReviewItemDto>, int>((ref, attemptId) {
      return ref
          .watch(examRepositoryProvider)
          .getReviewItems(ApiEndpoints.solutionsReview(attemptId.toString()));
    });

class ReviewTimeAnalyticsScreen extends ConsumerStatefulWidget {
  const ReviewTimeAnalyticsScreen({
    super.key,
    this.attempt,
    this.exam,
    required this.onBack,
  });

  final AttemptDto? attempt;
  final ExamDto? exam;
  final VoidCallback onBack;

  static int? eligibleAttemptId(ExamDto? exam, AttemptDto? attempt) {
    if (exam?.showAnalytics != true ||
        attempt?.state?.toLowerCase() != 'completed') {
      return null;
    }
    return attempt?.activeId;
  }

  @override
  ConsumerState<ReviewTimeAnalyticsScreen> createState() =>
      _ReviewTimeAnalyticsScreenState();
}

class _ReviewTimeAnalyticsScreenState
    extends ConsumerState<ReviewTimeAnalyticsScreen> {
  ReviewItemDto? _expandedItem;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final attemptId = ReviewTimeAnalyticsScreen.eligibleAttemptId(
      widget.exam,
      widget.attempt,
    );

    return ColoredBox(
      color: design.colors.canvas,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnalyticsHeader(
            title: l10n.reviewTimeAnalyticsTitle,
            onBack: widget.onBack,
          ),
          Expanded(
            child: attemptId == null
                ? Center(
                    child: AppText.body(l10n.reviewTimeAnalyticsUnavailable),
                  )
                : ref
                      .watch(_timeAnalyticsProvider(attemptId))
                      .when(
                        loading: () =>
                            const Center(child: AppLoadingIndicator()),
                        error: (error, _) => AppErrorView(
                          error: error,
                          onRetry: () =>
                              ref.invalidate(_timeAnalyticsProvider(attemptId)),
                        ),
                        data: (items) {
                          if (items.isEmpty) {
                            return Center(
                              child: AppText.body(l10n.noQuestionsFound),
                            );
                          }

                          return ListView.separated(
                            padding: EdgeInsets.all(design.spacing.md),
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                SizedBox(height: design.spacing.sm),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              final isExpanded = _expandedItem == item;
                              return _QuestionTimingCard(
                                questionNumber: index + 1,
                                item: item,
                                isExpanded: isExpanded,
                                onToggle: () => setState(() {
                                  _expandedItem = isExpanded ? null : item;
                                }),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _QuestionTimingCard extends StatelessWidget {
  const _QuestionTimingCard({
    required this.questionNumber,
    required this.item,
    required this.isExpanded,
    required this.onToggle,
  });

  final int questionNumber;
  final ReviewItemDto item;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final heading = l10n.reviewQuestionLabel(questionNumber.toString());
    final (status, statusColor) = switch (item.result?.trim().toLowerCase()) {
      'correct' || '1' => (l10n.analyticsCorrect, design.colors.success),
      'incorrect' || '2' => (l10n.analyticsIncorrect, design.colors.error),
      'partial correct' ||
      '3' => (l10n.reviewPartiallyCorrect, design.colors.textSecondary),
      'pending' ||
      '4' => (l10n.reviewPendingEvaluation, design.colors.textSecondary),
      _ => (null, null),
    };
    final percentage =
        item.question.percentageGotCorrect ??
        item.correctPercentage?.toDouble();
    final percentLabel =
        percentage != null && percentage >= 0 && percentage <= 100
        ? (NumberFormat.percentPattern(
            l10n.localeName,
          )..maximumFractionDigits = 2).format(percentage / 100)
        : '—';
    final stats = [
      (l10n.reviewYourTime, _formatTime(l10n, item.duration)),
      (l10n.reviewAverageTime, _formatTime(l10n, item.averageDuration)),
      (l10n.reviewBestTime, _formatTime(l10n, item.bestDuration)),
      (l10n.reviewPercentageGotCorrect, percentLabel),
    ];

    return AppCard(
      padding: EdgeInsets.all(design.spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSemantics.dropdown(
            label: heading,
            value: status ?? '',
            expanded: isExpanded,
            onTap: onToggle,
            child: AppFocusable(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(design.radius.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: design.spacing.sm,
                        runSpacing: design.spacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AppText.title(heading),
                          if (status != null)
                            AppBadge(
                              label: status,
                              foregroundColor: statusColor,
                              backgroundColor: statusColor?.withValues(
                                alpha: 0.12,
                              ),
                              isPill: true,
                            ),
                        ],
                      ),
                    ),
                    SizedBox(width: design.spacing.sm),
                    Icon(
                      isExpanded
                          ? LucideIcons.chevronUp
                          : LucideIcons.chevronDown,
                      size: design.iconSize.md,
                      color: design.colors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: design.colors.surface,
              borderRadius: BorderRadius.circular(design.radius.md),
            ),
            child: Table(
              columnWidths: {
                for (final (index, _) in stats.indexed)
                  if (index > 0) index * 2 - 1: const FixedColumnWidth(1),
              },
              children: [
                TableRow(
                  children: [
                    for (final (index, (label, value)) in stats.indexed) ...[
                      if (index > 0)
                        TableCell(
                          verticalAlignment: TableCellVerticalAlignment.middle,
                          child: SizedBox(
                            height: design.iconSize.lg,
                            child: ColoredBox(color: design.colors.divider),
                          ),
                        ),
                      Padding(
                        padding: EdgeInsets.all(design.spacing.sm),
                        child: Column(
                          children: [
                            AppText.title(value, textAlign: TextAlign.center),
                            SizedBox(height: design.spacing.xs),
                            AppText.bodySmall(
                              label,
                              color: design.colors.textSecondary,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (isExpanded) ...[
            SizedBox(height: design.spacing.md),
            ColoredBox(
              color: design.colors.border,
              child: const SizedBox(height: 1),
            ),
            SizedBox(height: design.spacing.md),
            _QuestionTimingDetails(item: item),
          ],
        ],
      ),
    );
  }

  String _formatTime(AppLocalizations l10n, String? value) {
    final seconds = double.tryParse(value ?? '');
    if (seconds == null || !seconds.isFinite || seconds < 0) return '—';

    final format = NumberFormat.decimalPattern(l10n.localeName)
      ..maximumFractionDigits = 2;
    if (seconds >= Duration.secondsPerMinute) {
      final duration = Duration(seconds: seconds.round());
      return l10n.reviewMinutesSeconds(
        format.format(duration.inMinutes),
        format.format(duration.inSeconds % Duration.secondsPerMinute),
      );
    }
    return l10n.reviewSeconds(format.format(seconds));
  }
}

class _QuestionTimingDetails extends StatelessWidget {
  const _QuestionTimingDetails({required this.item});

  final ReviewItemDto item;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final question = item.question;
    final fontSize = design.typography.body.fontSize ?? 16;
    final writtenAnswer = item.essayText ?? item.shortText;
    final selectedAnswers = item.selectedAnswers.toSet();
    final writtenAnswerCorrect = switch (item.result?.trim().toLowerCase()) {
      'correct' || '1' => true,
      'incorrect' || '2' => false,
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (question.direction case final direction?
            when direction.isNotEmpty) ...[
          AppHtmlV2(data: direction, fontSize: fontSize),
          SizedBox(height: design.spacing.sm),
        ],
        if (question.questionHtml.isNotEmpty)
          AppHtmlV2(data: question.questionHtml, fontSize: fontSize),
        if (writtenAnswer != null && writtenAnswer.trim().isNotEmpty) ...[
          SizedBox(height: design.spacing.md),
          _QuestionAnswer(
            isCorrect: writtenAnswerCorrect,
            isSelected: true,
            child: AppText.body(writtenAnswer),
          ),
        ],
        for (final answer in question.answers) ...[
          SizedBox(height: design.spacing.sm),
          _QuestionAnswer(
            isCorrect: answer.isCorrect
                ? true
                : selectedAnswers.contains(answer.id)
                ? false
                : null,
            isSelected: selectedAnswers.contains(answer.id),
            child: AppHtmlV2(data: answer.textHtml, fontSize: fontSize),
          ),
        ],
        if (question.explanationHtml case final explanation?
            when explanation.trim().isNotEmpty) ...[
          SizedBox(height: design.spacing.md),
          Container(
            padding: EdgeInsets.all(design.spacing.md),
            decoration: BoxDecoration(
              color: design.colors.accent2.withValues(alpha: 0.10),
              border: Border.all(
                color: design.colors.accent2.withValues(alpha: 0.25),
              ),
              borderRadius: BorderRadius.circular(design.radius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSemantics.header(
                  label: l10n.assessmentExplanation,
                  child: AppText.title(l10n.assessmentExplanation),
                ),
                SizedBox(height: design.spacing.xs),
                AppHtmlV2(data: explanation, fontSize: fontSize),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _QuestionAnswer extends StatelessWidget {
  const _QuestionAnswer({
    required this.isCorrect,
    required this.isSelected,
    required this.child,
  });

  final bool? isCorrect;
  final bool isSelected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final color = switch (isCorrect) {
      true => design.colors.success,
      false => design.colors.error,
      null => design.colors.border,
    };

    return Semantics(
      selected: isSelected ? true : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: design.colors.surface,
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(design.radius.md),
        ),
        child: Padding(
          padding: EdgeInsets.all(design.spacing.sm),
          child: Row(
            children: [
              Expanded(child: child),
              if (isCorrect case final correct?) ...[
                SizedBox(width: design.spacing.sm),
                Icon(
                  correct ? LucideIcons.check : LucideIcons.x,
                  color: color,
                  size: design.iconSize.md,
                  semanticLabel: correct
                      ? l10n.analyticsCorrect
                      : l10n.analyticsIncorrect,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
