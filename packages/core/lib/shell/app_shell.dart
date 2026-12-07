import 'package:flutter/widgets.dart';
import '../design/design_provider.dart';
import '../widgets/app_bottom_surface.dart';
import '../widgets/app_tab_bar.dart';
import 'tab_bar_inset.dart';

/// Root application shell container.
///
/// Provides SafeArea and consistent background color without
/// Material or Cupertino scaffolding.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.child,
    this.backgroundColor,
    this.bottomNavigationBar,
    this.bottomNavigationBarHandlesSafeArea = false,
    this.navigationRail,
    this.drawer,
    this.bottomSheet,
    this.footer,
  });

  final Widget child;
  final Color? backgroundColor;
  final Widget? bottomNavigationBar;

  /// Whether the navigation widget handles its own bottom system inset.
  final bool bottomNavigationBarHandlesSafeArea;
  final Widget? navigationRail;
  final Widget? drawer;
  final Widget? bottomSheet;

  /// A fixed footer that manages its own bottom system inset.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final bottomNavigationBar = this.bottomNavigationBar;
    final navigationRail = this.navigationRail;
    final drawer = this.drawer;
    final bottomSheet = this.bottomSheet;
    final footer = this.footer;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = constraints.maxWidth > constraints.maxHeight;
        final mediaQuery = MediaQuery.of(context);
        final systemBottom = mediaQuery.padding.bottom;
        final navigationBottomGap = bottomNavigationBarHandlesSafeArea
            ? AppBottomSurface.floatingBottomGap(context)
            : systemBottom + design.spacing.md;
        final contentBottom = AppTabBar.height + navigationBottomGap;

        final body = PhysicalModel(
          color: backgroundColor ?? design.colors.surface,
          child: isLandscape
              ? Row(
                  children: [
                    ?navigationRail,
                    Expanded(
                      child: SafeArea(
                        left: navigationRail == null,
                        top: false,
                        bottom: false,
                        child: child,
                      ),
                    ),
                  ],
                )
              : Stack(
                  children: [
                    Positioned.fill(
                      child: SafeArea(
                        left: false,
                        right: false,
                        top: false,
                        bottom: bottomNavigationBar == null && footer == null,
                        child: bottomNavigationBar != null
                            ? TabBarInset(
                                systemBottom: systemBottom,
                                injectedBottom: contentBottom,
                                child: MediaQuery(
                                  data: mediaQuery.copyWith(
                                    padding: mediaQuery.padding.copyWith(
                                      bottom: contentBottom,
                                    ),
                                  ),
                                  child: child,
                                ),
                              )
                            : child,
                      ),
                    ),
                    if (bottomNavigationBar != null)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: bottomNavigationBarHandlesSafeArea
                            ? bottomNavigationBar
                            : SafeArea(top: false, child: bottomNavigationBar),
                      ),
                  ],
                ),
        );

        return Stack(
          children: [
            if (footer == null)
              body
            else
              ColoredBox(
                color: backgroundColor ?? design.colors.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: body),
                    footer,
                  ],
                ),
              ),
            ?drawer,
            ?bottomSheet,
          ],
        );
      },
    );
  }
}
