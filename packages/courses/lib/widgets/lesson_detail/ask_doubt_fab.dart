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
    return AppIconButton.floating(
      icon: LucideIcons.messageCircleQuestionMark,
      onTap: onTap,
      accessibilityLabel: L10n.of(context).labelAskDoubt,
    );
  }
}
