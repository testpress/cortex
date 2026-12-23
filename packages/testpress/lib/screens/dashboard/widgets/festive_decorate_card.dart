import 'package:flutter/widgets.dart';

/// Layers an optional festival decoration over a card without affecting its size.
class FestiveDecorateCard extends StatelessWidget {
  const FestiveDecorateCard({super.key, required this.child, this.decoration});

  final Widget child;
  final Widget? decoration;

  @override
  Widget build(BuildContext context) {
    final overlay = decoration;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        if (overlay != null)
          Positioned.fill(
            child: IgnorePointer(child: ExcludeSemantics(child: overlay)),
          ),
      ],
    );
  }
}
