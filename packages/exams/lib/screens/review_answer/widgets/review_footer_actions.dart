import 'package:flutter/widgets.dart';
import 'package:core/core.dart';

class ReviewFooterActions extends StatelessWidget {
  final AppLocalizations l10n;
  final VoidCallback? onAskDoubt;
  final VoidCallback? onReport;
  final bool isReported;

  const ReviewFooterActions({
    super.key,
    required this.l10n,
    this.onAskDoubt,
    this.onReport,
    this.isReported = false,
  });

  @override
  Widget build(BuildContext context) {
    if (onAskDoubt == null && onReport == null) {
      return const SizedBox.shrink();
    }

    final design = Design.of(context);
    final hasDoubt = onAskDoubt != null;
    final hasReport = onReport != null;

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: design.spacing.md,
        vertical: design.spacing.sm,
      ),
      padding: EdgeInsets.all(design.spacing.md),
      decoration: BoxDecoration(
        color: design.colors.card,
        borderRadius: BorderRadius.circular(design.radius.md),
        border: Border.all(color: design.colors.border),
      ),
      child: Row(
        children: [
          if (hasDoubt)
            Expanded(
              child: _FooterActionButton(
                label: l10n.labelAskDoubt,
                icon: LucideIcons.helpCircle,
                iconSize: design.iconSize.action,
                showLabel: false,
                bg: design.colors.accent2.withValues(
                  alpha: design.isDark ? 0.2 : 0.08,
                ),
                textColor: design.colors.accent2,
                borderColor: design.colors.accent2.withValues(
                  alpha: design.isDark ? 0.4 : 0.2,
                ),
                onTap: onAskDoubt,
              ),
            ),
          if (hasDoubt && hasReport) SizedBox(width: design.spacing.sm),
          if (hasReport)
            Expanded(
              child: _FooterActionButton(
                label: isReported ? l10n.labelReported : l10n.labelReport,
                icon: LucideIcons.flag,
                bg: design.colors.error.withValues(
                  alpha: design.isDark ? 0.2 : 0.08,
                ),
                textColor: design.colors.error,
                borderColor: design.colors.error.withValues(
                  alpha: design.isDark ? 0.4 : 0.2,
                ),
                onTap: isReported ? null : onReport,
              ),
            ),
        ],
      ),
    );
  }
}

class _FooterActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final double iconSize;
  final Color bg;
  final Color textColor;
  final Color borderColor;
  final VoidCallback? onTap;
  final bool showLabel;

  const _FooterActionButton({
    required this.label,
    required this.icon,
    this.iconSize = 16,
    required this.bg,
    required this.textColor,
    required this.borderColor,
    required this.onTap,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return AppSemantics.button(
      label: label,
      enabled: onTap != null,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        excludeFromSemantics: true,
        child: Opacity(
          opacity: onTap == null ? 0.5 : 1.0,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppIconButton.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(design.radius.md),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: textColor, size: iconSize),
                if (showLabel) ...[
                  const SizedBox(width: 6),
                  AppText.caption(label, color: textColor),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
