import 'package:flutter/widgets.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import '../../utils/custom_exam_history_formatter.dart';

/// Card component displaying a custom exam attempt (Running or Completed).
class CustomExamAttemptCard extends StatelessWidget {
  const CustomExamAttemptCard({
    super.key,
    required this.item,
    required this.onMoreOptions,
    this.onResume,
    this.onReview,
  });

  final CustomExamAttemptDto item;
  final VoidCallback onMoreOptions;
  final VoidCallback? onResume;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = context.l10n;

    if (item.isRunning) {
      return _buildRunningCard(context, design, l10n);
    }
    return _buildCompletedCard(context, design, l10n);
  }

  Widget _buildCardHeader(
    DesignConfig design,
    AppLocalizations l10n,
    String displayTitle,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.body(
                displayTitle,
                color: design.colors.textPrimary,
                style: const TextStyle(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              AppText.bodySmall(
                CustomExamHistoryFormatter.formatMeta(item),
                color: design.colors.textSecondary,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        AppIconButton(
          accessibilityLabel: l10n.customExamHistoryMoreOptions,
          icon: LucideIcons.moreVertical,
          color: design.colors.textSecondary,
          size: 20,
          onTap: onMoreOptions,
        ),
      ],
    );
  }

  Widget _buildRunningCard(
    BuildContext context,
    DesignConfig design,
    AppLocalizations l10n,
  ) {
    final displayTitle = CustomExamHistoryFormatter.resolveTitle(
      l10n,
      item.title,
    );
    final formattedDate = CustomExamHistoryFormatter.formatItemDate(
      context,
      item,
    );
    final formattedRemainingTime =
        CustomExamHistoryFormatter.formatRemainingTime(item.remainingTime);

    return AppCard(
      padding: EdgeInsets.all(design.spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(design, l10n, displayTitle),
          SizedBox(height: design.spacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (formattedRemainingTime.isNotEmpty) ...[
                      AppText.labelSmall(
                        l10n.customExamHistoryTimeLeft(formattedRemainingTime),
                        color: design.colors.warning,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: design.spacing.xs),
                    ],
                    AppText.caption(
                      l10n.customExamHistoryStarted(formattedDate),
                      color: design.colors.textTertiary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              SizedBox(width: design.spacing.sm),
              AppButton.primary(
                label: l10n.customExamHistoryActionResume,
                padding: EdgeInsets.symmetric(
                  horizontal: design.spacing.md,
                  vertical: design.spacing.sm,
                ),
                onPressed: onResume,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedCard(
    BuildContext context,
    DesignConfig design,
    AppLocalizations l10n,
  ) {
    final displayTitle = CustomExamHistoryFormatter.resolveTitle(
      l10n,
      item.title,
    );
    final formattedDate = CustomExamHistoryFormatter.formatItemDate(
      context,
      item,
    );

    return AppSemantics.button(
      label: '${l10n.customExamHistoryActionReview} $displayTitle',
      onTap: onReview,
      child: AppCard(
        onTap: onReview,
        padding: EdgeInsets.all(design.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCardHeader(design, l10n, displayTitle),
            SizedBox(height: design.spacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText.title(
                      item.accuracy,
                      color: design.colors.textPrimary,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    AppText.caption(
                      l10n.customExamHistoryAccuracy,
                      color: design.colors.textSecondary,
                    ),
                  ],
                ),
                SizedBox(width: design.spacing.md),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        AppText.title(
                          '${item.correctCount ?? 0}',
                          color: design.colors.textPrimary,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        AppText.bodySmall(
                          ' / ${item.calculatedTotalQuestions}',
                          color: design.colors.textTertiary,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    AppText.caption(
                      l10n.customExamHistoryCorrect,
                      color: design.colors.textSecondary,
                    ),
                  ],
                ),
                const Spacer(),
                AppText.caption(
                  formattedDate,
                  color: design.colors.textTertiary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
