import 'package:flutter/widgets.dart';
import '../accessibility/app_focusable.dart';
import '../accessibility/app_semantics.dart';
import '../design/design_provider.dart';

/// A tappable icon primitive that bakes in a WCAG-compliant 48dp minimum touch target
/// and proper semantics for screen readers.
class AppIconButton extends StatelessWidget {
  /// WCAG 2.5.5 minimum touch target dimension.
  static const double minTouchTarget = 48.0;

  const AppIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.accessibilityLabel,
    this.size,
    this.color,
  }) : _isFloating = false;

  /// Circular floating action icon button using design-system primary colors
  /// and floating shadow, with single-button semantics and keyboard focus.
  const AppIconButton.floating({
    super.key,
    required this.icon,
    required this.onTap,
    required this.accessibilityLabel,
    this.size,
    this.color,
  }) : _isFloating = true;

  final IconData icon;
  final VoidCallback onTap;
  final String accessibilityLabel;
  final double? size;
  final Color? color;
  final bool _isFloating;

  @override
  Widget build(BuildContext context) {
    if (_isFloating) {
      final design = Design.of(context);
      final borderRadius = BorderRadius.circular(design.radius.full);
      return AppSemantics.button(
        label: accessibilityLabel,
        onTap: onTap,
        child: ExcludeSemantics(
          child: AppFocusable(
            onTap: onTap,
            borderRadius: borderRadius,
            child: Container(
              width: minTouchTarget,
              height: minTouchTarget,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: design.colors.primary,
                borderRadius: borderRadius,
                boxShadow: design.shadows.floating,
              ),
              child: Icon(
                icon,
                size: size ?? design.iconSize.action,
                color: color ?? design.colors.onPrimary,
              ),
            ),
          ),
        ),
      );
    }

    return AppSemantics.button(
      label: accessibilityLabel,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: minTouchTarget,
          height: minTouchTarget,
          child: Center(
            child: Icon(icon, size: size, color: color),
          ),
        ),
      ),
    );
  }
}
