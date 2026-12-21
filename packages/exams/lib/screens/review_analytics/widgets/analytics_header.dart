import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

class AnalyticsHeader extends StatelessWidget {
  const AnalyticsHeader({super.key, required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final localizedTitle = l10n.reviewAnalyticsForTitle(title);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: design.colors.card,
        border: Border(bottom: BorderSide(color: design.colors.border)),
        boxShadow: design.shadows.surfaceSoft,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            design.spacing.xs,
            design.spacing.sm,
            design.spacing.md,
            design.spacing.sm,
          ),
          child: Row(
            children: [
              AppSemantics.button(
                label: l10n.actionGoBack,
                onTap: onBack,
                child: AppFocusable(
                  onTap: onBack,
                  borderRadius: BorderRadius.circular(design.radius.md),
                  child: SizedBox.square(
                    dimension: 48,
                    child: Icon(
                      LucideIcons.arrowLeft,
                      color: design.colors.textPrimary,
                      size: design.iconSize.md,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: AppSemantics.header(
                  label: localizedTitle,
                  child: AppText.title(
                    localizedTitle,
                    color: design.colors.textPrimary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
