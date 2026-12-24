import 'package:flutter/widgets.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import '../../utils/custom_exam_history_formatter.dart';

/// Bottom sheet content displaying actions for a custom exam attempt.
class CustomExamOptionsSheet extends StatelessWidget {
  static const cardKey = ValueKey('custom_exam_options_sheet_card');

  const CustomExamOptionsSheet({
    super.key,
    required this.item,
    required this.onResume,
    required this.onReview,
    required this.onRetake,
    required this.onRename,
  });

  final CustomExamAttemptDto item;
  final VoidCallback onResume;
  final VoidCallback onReview;
  final VoidCallback onRetake;
  final VoidCallback onRename;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: design.spacing.sm),
      child: AppBottomSurface.floating(
        child: Container(
          key: cardKey,
          decoration: BoxDecoration(
            color: design.colors.card,
            borderRadius: BorderRadius.all(Radius.circular(design.radius.xxl)),
            boxShadow: design.shadows.floating,
          ),
          padding: EdgeInsets.fromLTRB(
            0,
            design.spacing.xs,
            0,
            design.spacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 32,
                  height: 4,
                  margin: EdgeInsets.only(
                    top: design.spacing.xs,
                    bottom: design.spacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: design.colors.textTertiary.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(design.radius.sm / 2),
                  ),
                ),
              ),
              // Attempt Header
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: design.spacing.lg,
                  vertical: design.spacing.xs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.title(
                      CustomExamHistoryFormatter.resolveTitle(l10n, item.title),
                      color: design.colors.textPrimary,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: design.spacing.xs),
                    AppText.bodySmall(
                      '${CustomExamHistoryFormatter.formatItemDate(context, item)} · ${CustomExamHistoryFormatter.formatMeta(item, withTypes: true)}',
                      color: design.colors.textSecondary,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              SizedBox(height: design.spacing.sm),

              // Actions
              if (item.isRunning)
                _buildActionItem(
                  design: design,
                  icon: LucideIcons.play,
                  label: l10n.customExamHistoryActionResume,
                  onTap: onResume,
                )
              else ...[
                _buildActionItem(
                  design: design,
                  icon: LucideIcons.eye,
                  label: l10n.customExamHistoryActionReview,
                  onTap: onReview,
                ),
                _buildActionItem(
                  design: design,
                  icon: LucideIcons.rotateCcw,
                  label: l10n.customExamHistoryActionRetake,
                  onTap: onRetake,
                ),
              ],
              _buildActionItem(
                design: design,
                icon: LucideIcons.pencil,
                label: l10n.customExamHistoryActionRename,
                onTap: onRename,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionItem({
    required DesignConfig design,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return AppSemantics.button(
      label: label,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 56,
          padding: EdgeInsets.symmetric(horizontal: design.spacing.lg),
          child: Row(
            children: [
              Icon(icon, size: 20, color: design.colors.textSecondary),
              SizedBox(width: design.spacing.md),
              AppText.body(label, color: design.colors.textPrimary),
            ],
          ),
        ),
      ),
    );
  }
}
