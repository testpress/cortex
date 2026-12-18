import 'package:flutter/widgets.dart';
import 'package:core/core.dart';

/// Scrollable lesson-tab wrapper that pins an optional [footerBuilder]
/// at the bottom when the content is shorter than the viewport.
class LessonTabScrollContainer extends StatelessWidget {
  const LessonTabScrollContainer({
    super.key,
    required this.child,
    this.isSliver = false,
    this.footerBuilder,
  });

  final Widget child;
  final bool isSliver;
  final WidgetBuilder? footerBuilder;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    return Container(
      color: design.colors.card,
      child: CustomScrollView(
        physics: const ClampingScrollPhysics(),
        slivers: [
          isSliver ? child : SliverToBoxAdapter(child: child),
          if (footerBuilder != null)
            SliverFillRemaining(
              hasScrollBody: false,
              fillOverscroll: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  color: design.colors.surface,
                  padding: EdgeInsets.only(bottom: design.spacing.sm),
                  child: footerBuilder!(context),
                ),
              ),
            )
          else
            SliverToBoxAdapter(child: SizedBox(height: design.spacing.sm)),
        ],
      ),
    );
  }
}
