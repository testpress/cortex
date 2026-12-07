import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../design/design_provider.dart';
import '../shell/tab_bar_inset.dart';

/// Positions a bottom surface relative to the system safe area and keyboard.
class AppBottomSurface extends StatelessWidget {
  /// Keeps the entire surface above the bottom safe area.
  const AppBottomSurface.floating({
    super.key,
    required this.child,
    this.horizontalMargin = 0,
    this.avoidKeyboard = false,
  }) : _edgeDecoration = null,
       _usesMinimumGap = true;

  /// Extends the decoration to the bottom edge and keeps controls above it.
  const AppBottomSurface.edgeToEdge({
    super.key,
    required this.child,
    required Decoration decoration,
    this.avoidKeyboard = false,
  }) : _edgeDecoration = decoration,
       _usesMinimumGap = false,
       horizontalMargin = 0;

  /// Positions fixed actions on the page background with one bottom gap.
  const AppBottomSurface.footer({
    Key? key,
    required Widget child,
    bool avoidKeyboard = false,
  }) : this.floating(key: key, child: child, avoidKeyboard: avoidKeyboard);

  final Widget child;
  final double horizontalMargin;
  final bool avoidKeyboard;
  final Decoration? _edgeDecoration;
  final bool _usesMinimumGap;

  /// The default floating surface gap, also used to reserve scroll space.
  static double floatingBottomGap(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final systemMedia = TabBarInset.systemMediaQuery(context, mediaQuery);
    return _bottomGap(context, systemMedia);
  }

  static double _bottomGap(BuildContext context, MediaQueryData mediaQuery) =>
      math.max(mediaQuery.padding.bottom, Design.of(context).spacing.md);

  @override
  Widget build(BuildContext context) {
    final decoration = _edgeDecoration;
    final mediaQuery = MediaQuery.of(context);
    final systemMedia = TabBarInset.systemMediaQuery(context, mediaQuery);
    final keyboardInset = avoidKeyboard ? systemMedia.viewInsets.bottom : 0.0;
    final surfaceMedia = keyboardInset > 0 && systemMedia.padding.bottom > 0
        ? systemMedia.copyWith(padding: systemMedia.padding.copyWith(bottom: 0))
        : systemMedia;
    final content = SafeArea(
      top: false,
      minimum: EdgeInsets.only(
        bottom: _usesMinimumGap ? _bottomGap(context, surfaceMedia) : 0,
      ),
      child: child,
    );
    final safeContent = identical(mediaQuery, surfaceMedia)
        ? content
        : MediaQuery(data: surfaceMedia, child: content);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalMargin,
        0,
        horizontalMargin,
        keyboardInset,
      ),
      child: decoration == null
          ? safeContent
          : DecoratedBox(decoration: decoration, child: safeContent),
    );
  }
}
