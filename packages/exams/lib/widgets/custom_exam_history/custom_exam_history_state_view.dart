import 'package:flutter/widgets.dart';
import 'package:core/core.dart';

/// Shared centered empty/error state view for Custom Exam History.
class CustomExamHistoryStateView extends StatelessWidget {
  const CustomExamHistoryStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          design.spacing.lg,
          0,
          design.spacing.lg,
          48,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: design.colors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(icon, size: 32, color: design.colors.textSecondary),
              ),
            ),
            SizedBox(height: design.spacing.md),
            AppText.title(
              title,
              color: design.colors.textPrimary,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: design.spacing.xs),
            Container(
              constraints: const BoxConstraints(maxWidth: 260),
              child: AppText.bodySmall(
                description,
                color: design.colors.textSecondary,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            SizedBox(height: design.spacing.lg),
            AppButton.primary(
              label: actionLabel,
              padding: EdgeInsets.symmetric(
                horizontal: design.spacing.lg,
                vertical: design.spacing.sm,
              ),
              onPressed: onAction,
            ),
          ],
        ),
      ),
    );
  }
}
