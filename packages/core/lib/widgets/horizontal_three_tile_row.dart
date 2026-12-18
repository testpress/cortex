import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../accessibility/app_semantics.dart';
import '../design/design_provider.dart';
import '../utils/device_orientation_helper.dart';

/// Shared responsive geometry and text-scaling helpers for 3-tile Home rows.
class ThreeTileRowMetrics {
  ThreeTileRowMetrics._();

  static const int tilesPerRow = 3;
  static const double phoneCarouselViewportFraction = 0.45;
  static const double phoneMinProductCardWidth = 120.0;
  static const double phoneMinLearnerCardWidth = 160.0;

  /// Returns `true` when the device is a tablet/unfolded foldable AND the
  /// current [availableWidth] is wide enough for a 3-tile row (preventing
  /// cramped 3-column layouts in narrow split-screen windows).
  static bool isTabletLayout(BuildContext context, double availableWidth) {
    final design = Design.of(context);
    return DeviceOrientationHelper.isTablet(MediaQuery.sizeOf(context)) &&
        availableWidth >= design.layout.tabletBreakpoint;
  }

  /// Computes the width of each tile so [tilesPerRow] tiles, symmetric
  /// [horizontalPadding], and inter-tile [tileSpacing] fit cleanly in [maxWidth].
  static double tileWidth({
    required double maxWidth,
    required double horizontalPadding,
    required double tileSpacing,
  }) {
    final availableWidth =
        maxWidth - (horizontalPadding * 2) - (tileSpacing * (tilesPerRow - 1));
    return math.max(0.0, availableWidth / tilesPerRow);
  }

  /// Computes the line height of [style] under [textScaler], never shrinking
  /// below its unscaled [defaultSize] baseline.
  static double scaledLineHeight(
    TextScaler textScaler,
    TextStyle style, {
    required double defaultSize,
    required double defaultHeight,
  }) {
    final fontSize = style.fontSize ?? defaultSize;
    final lineHeight = style.height ?? defaultHeight;
    return math.max(fontSize, textScaler.scale(fontSize)) * lineHeight;
  }
}

/// Branches between [phoneBuilder] and [tabletBuilder] using
/// [ThreeTileRowMetrics.isTabletLayout] so Home sections share one breakpoint rule.
class ResponsiveHomeRow extends StatelessWidget {
  const ResponsiveHomeRow({
    super.key,
    required this.phoneBuilder,
    required this.tabletBuilder,
  });

  final Widget Function(BuildContext context, BoxConstraints constraints)
  phoneBuilder;
  final Widget Function(BuildContext context, BoxConstraints constraints)
  tabletBuilder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (ThreeTileRowMetrics.isTabletLayout(context, constraints.maxWidth)) {
          return tabletBuilder(context, constraints);
        }
        return phoneBuilder(context, constraints);
      },
    );
  }
}

/// Horizontal scrollable row displaying 3 tiles per viewport width with
/// symmetric outer insets, uniform tile height, and accessible list semantics.
class HorizontalThreeTileRow extends StatelessWidget {
  const HorizontalThreeTileRow({
    super.key,
    required this.itemCount,
    required this.semanticsLabel,
    required this.heightBuilder,
    required this.itemBuilder,
    this.bottomMargin,
  });

  final int itemCount;
  final String semanticsLabel;
  final double Function(BuildContext context, double tileWidth) heightBuilder;
  final Widget Function(
    BuildContext context,
    int index,
    double tileWidth,
    double cardHeight,
  )
  itemBuilder;
  final double? bottomMargin;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final horizontalPadding = design.spacing.lg;
    final tileSpacing = design.spacing.sm;
    final effectiveBottomMargin = bottomMargin ?? design.spacing.md;

    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = ThreeTileRowMetrics.tileWidth(
          maxWidth: constraints.maxWidth,
          horizontalPadding: horizontalPadding,
          tileSpacing: tileSpacing,
        );
        final cardHeight = math.max(0.0, heightBuilder(context, tileWidth));

        return SizedBox(
          height: cardHeight + effectiveBottomMargin,
          child: AppSemantics.scrollableList(
            itemCount: itemCount,
            label: semanticsLabel,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                0,
                horizontalPadding,
                effectiveBottomMargin,
              ),
              itemCount: itemCount,
              separatorBuilder: (_, _) => SizedBox(width: tileSpacing),
              itemBuilder: (context, index) => SizedBox(
                width: tileWidth,
                height: cardHeight,
                child: itemBuilder(context, index, tileWidth, cardHeight),
              ),
            ),
          ),
        );
      },
    );
  }
}
