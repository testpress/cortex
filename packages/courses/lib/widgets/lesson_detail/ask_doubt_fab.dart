import 'package:flutter/widgets.dart';
import 'package:core/core.dart';

class AskDoubtFab extends StatelessWidget {
  const AskDoubtFab({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final label = L10n.of(context).labelAskDoubt;

    return AppSemantics.button(
      label: label,
      onTap: onTap,
      child: AppFocusable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(design.radius.full),
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: design.colors.primary,
            borderRadius: BorderRadius.circular(design.radius.full),
            boxShadow: design.shadows.floating,
          ),
          child: Icon(
            LucideIcons.messageCircleQuestionMark,
            color: design.colors.onPrimary,
            size: design.iconSize.action,
          ),
        ),
      ),
    );
  }
}
