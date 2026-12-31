import 'package:flutter/widgets.dart';

import '../../core.dart';

/// Accessible 48x48dp checkbox toggle shared by custom form decision and choice fields.
class CustomFormToggle extends StatelessWidget {
  const CustomFormToggle({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final colors = design.colors;
    return AppSemantics.checkbox(
      label: label,
      checked: selected,
      onTap: onTap,
      child: AppFocusable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(design.radius.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: kCustomFormMinTouchTarget,
            minHeight: kCustomFormMinTouchTarget,
          ),
          child: Center(
            child: Icon(
              selected ? LucideIcons.squareCheck : LucideIcons.square,
              size: design.iconSize.md,
              color: selected ? colors.primary : colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
