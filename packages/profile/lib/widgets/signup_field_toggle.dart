import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

/// Accessible 48x48dp checkbox toggle for signup decision and choice fields.
class SignupFieldToggle extends StatelessWidget {
  const SignupFieldToggle({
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
    final colors = Design.of(context).colors;
    return AppSemantics.checkbox(
      label: label,
      checked: selected,
      onTap: onTap,
      child: AppFocusable(
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            selected ? LucideIcons.squareCheck : LucideIcons.square,
            color: selected ? colors.primary : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}
