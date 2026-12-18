import 'package:flutter/widgets.dart';

/// Tracks the system inset before adding scroll clearance for the tab bar.
class TabBarInset extends InheritedWidget {
  const TabBarInset({
    super.key,
    required this.systemBottom,
    required this.injectedBottom,
    required super.child,
  });

  final double systemBottom;
  final double injectedBottom;

  static MediaQueryData systemMediaQuery(
    BuildContext context,
    MediaQueryData mediaQuery,
  ) {
    final inset = context.dependOnInheritedWidgetOfExactType<TabBarInset>();
    // Only undo the exact scroll clearance inserted by the owning AppShell.
    // A nested MediaQuery may intentionally provide a different bottom inset.
    if (inset == null || mediaQuery.padding.bottom != inset.injectedBottom) {
      return mediaQuery;
    }

    return mediaQuery.copyWith(
      padding: mediaQuery.padding.copyWith(bottom: inset.systemBottom),
    );
  }

  static Widget restoreSystemInset(BuildContext context, Widget child) {
    final mediaQuery = MediaQuery.of(context);
    final systemMedia = systemMediaQuery(context, mediaQuery);
    return identical(mediaQuery, systemMedia)
        ? child
        : MediaQuery(data: systemMedia, child: child);
  }

  @override
  bool updateShouldNotify(TabBarInset oldWidget) =>
      systemBottom != oldWidget.systemBottom ||
      injectedBottom != oldWidget.injectedBottom;
}
