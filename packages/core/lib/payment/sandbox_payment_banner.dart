import 'package:flutter/widgets.dart';

import '../core.dart';

class SandboxPaymentBanner extends StatelessWidget {
  const SandboxPaymentBanner({super.key});

  static const String title = 'Sandbox / Test Payment';
  static const String description =
      'No real money will be deducted or transferred.';

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final warningColor = design.colors.warning;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: design.spacing.md,
        vertical: design.spacing.sm,
      ),
      decoration: BoxDecoration(
        color: warningColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(design.radius.md),
        border: Border.all(color: warningColor.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.alertTriangle, size: 18, color: warningColor),
          SizedBox(width: design.spacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.body(title, color: design.colors.textPrimary),
                const SizedBox(height: 2),
                AppText.caption(
                  description,
                  color: design.colors.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
