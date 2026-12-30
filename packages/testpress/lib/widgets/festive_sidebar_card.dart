import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

import 'festive_occasion_meta.dart';

/// Web-matched festive sidebar greeting card rendered at the drawer footer.
class FestiveSidebarCard extends StatefulWidget {
  const FestiveSidebarCard({
    super.key,
    required this.occasion,
    required this.isOpen,
  });

  final String occasion;
  final bool isOpen;

  @override
  State<FestiveSidebarCard> createState() => _FestiveSidebarCardState();
}

class _FestiveSidebarCardState extends State<FestiveSidebarCard>
    with SingleTickerProviderStateMixin {
  // Fixed white ink for high contrast over the always-dark festive night-sky card.
  static const _sceneForeground = Color(0xFFFFFFFF);
  static const _sceneMutedForeground = Color(0xD1FFFFFF);
  static const _sceneBorderColor = Color(0x1FFFFFFF);

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(FestiveSidebarCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen != oldWidget.isOpen ||
        widget.occasion != oldWidget.occasion) {
      _syncTicker();
    }
  }

  void _syncTicker() {
    final design = Design.of(context);
    final duration = MotionPreferences.duration(
      context,
      design.motion.verySlow * 6,
    );
    _controller.duration = duration;
    if (widget.isOpen &&
        MotionPreferences.shouldAnimate(context) &&
        duration > Duration.zero) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final meta = resolveFestiveOccasionMeta(widget.occasion);
    if (meta == null) return const SizedBox.shrink();

    final design = Design.of(context);
    final l10n = context.l10n;
    final greeting = meta.localizedGreeting(l10n);
    final tagline = meta.localizedTagline(l10n);
    final motion = MotionPreferences.shouldAnimate(context);
    final upcomingYear = festiveUpcomingYear().toString();

    return AppSemantics.container(
      label: '$greeting $tagline',
      child: ExcludeSemantics(
        child: Container(
          height: 132,
          margin: EdgeInsets.fromLTRB(
            design.spacing.sm + design.spacing.xs,
            design.spacing.xs,
            design.spacing.sm + design.spacing.xs,
            design.spacing.sm + design.spacing.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(design.radius.lg),
            border: Border.all(color: _sceneBorderColor),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: meta.skyColors,
            ),
            boxShadow: design.shadows.surfaceSoft,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(design.radius.lg),
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => CustomPaint(
                      painter: _FestiveSidebarScenePainter(
                        meta: meta,
                        yearText: upcomingYear,
                        progress: motion ? _controller.value : 0.45,
                        yearStyle: design.typography.labelBold.copyWith(
                          color: meta.accentColor,
                          letterSpacing: 1.2,
                          shadows: [
                            Shadow(color: design.colors.shadow, blurRadius: 2),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Soft shade behind greeting text for legibility (matches web CSS ::after).
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0.64, -0.2),
                      radius: 0.9,
                      colors: [Color(0x80060814), Color(0x00060814)],
                    ),
                  ),
                ),
                Positioned(
                  top: design.spacing.lg,
                  right: design.spacing.sm + design.spacing.xs,
                  width: 142,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText.labelBold(
                        greeting,
                        textAlign: TextAlign.right,
                        color: _sceneForeground,
                        style: design.typography.labelBold.copyWith(
                          shadows: [
                            Shadow(
                              color: design.colors.shadow,
                              blurRadius: 3,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: design.spacing.xs),
                      AppText.caption(
                        tagline,
                        textAlign: TextAlign.right,
                        color: _sceneMutedForeground,
                        style: design.typography.caption.copyWith(
                          shadows: [
                            Shadow(
                              color: design.colors.shadow,
                              blurRadius: 3,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FestiveSidebarScenePainter extends CustomPainter {
  const _FestiveSidebarScenePainter({
    required this.meta,
    required this.yearText,
    required this.progress,
    required this.yearStyle,
  });

  final FestiveOccasionMeta meta;
  final String yearText;
  final double progress;
  final TextStyle yearStyle;

  @override
  void paint(Canvas canvas, Size size) {
    _paintStars(canvas, size);
    if (meta.key == 'new_year') {
      _paintSkyline(canvas, size);
      _paintNewYearArt(canvas, size);
    } else {
      _paintAccentBurst(
        canvas,
        Offset(46, size.height * 0.52),
        20,
        meta.accentColor,
      );
    }
  }

  void _paintStars(Canvas canvas, Size size) {
    // Deliberate exception: fixed starry-night and celebration scene colors
    // mirror backend SVG/CSS artwork identically across light and dark themes.
    final random = math.Random(91);
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 18; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height * 0.72;
      final r = 0.6 + random.nextDouble() * 0.9;
      final twinkle =
          0.35 + 0.65 * (0.5 + 0.5 * math.sin(progress * math.pi * 2 + i));
      paint.color = const Color(0xFFFFFFFF).withValues(alpha: twinkle);
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  void _paintSkyline(Canvas canvas, Size size) {
    final buildingPaint = Paint()..color = const Color(0xFF0A091E);
    final windowPaint = Paint()..color = const Color(0xFFFFD76A);
    const heights = [22.0, 30.0, 18.0, 26.0, 34.0, 20.0, 28.0, 16.0, 24.0];
    final width = size.width / heights.length;
    for (var i = 0; i < heights.length; i++) {
      final rect = Rect.fromLTWH(
        i * width,
        size.height - heights[i],
        width - 1,
        heights[i],
      );
      canvas.drawRect(rect, buildingPaint);
      if (i >= 3) {
        final alpha = 0.4 + 0.6 * math.sin(progress * math.pi * 2 + i).abs();
        windowPaint.color = const Color(0xFFFFD76A).withValues(alpha: alpha);
        canvas.drawRect(
          Rect.fromLTWH(rect.left + 4, rect.top + 6, 2.2, 2.8),
          windowPaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(rect.left + 9, rect.top + 11, 2.2, 2.8),
          windowPaint,
        );
      }
    }
  }

  void _paintNewYearArt(Canvas canvas, Size size) {
    final burstScale = 0.65 + 0.35 * math.sin(progress * math.pi * 2).abs();
    _paintAccentBurst(
      canvas,
      const Offset(46, 22),
      11 * burstScale,
      const Color(0xFFF2C66D),
    );
    _paintAccentBurst(
      canvas,
      const Offset(24, 34),
      6.5 * burstScale,
      const Color(0xFFF6B3BF),
    );
    _paintAccentBurst(
      canvas,
      const Offset(68, 30),
      6.5 * burstScale,
      const Color(0xFFE3E9F5),
    );

    final clinkTilt = 0.09 + 0.06 * math.sin(progress * math.pi * 2);
    _paintFlute(canvas, const Offset(35, 76), clinkTilt);
    _paintFlute(canvas, const Offset(57, 76), -clinkTilt);

    final textPainter = TextPainter(
      text: TextSpan(text: yearText, style: yearStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(46 - textPainter.width / 2, 101));
  }

  void _paintFlute(Canvas canvas, Offset pivot, double angle) {
    canvas
      ..save()
      ..translate(pivot.dx, pivot.dy)
      ..rotate(angle);
    final glassStroke = Paint()
      ..color = const Color(0xD9FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final champagneFill = Paint()
      ..color = const Color(0xFFE2A93A)
      ..style = PaintingStyle.fill;
    final bowl = Path()
      ..moveTo(-5, -24)
      ..quadraticBezierTo(-5, -8, 0, -4)
      ..quadraticBezierTo(5, -8, 5, -24)
      ..close();
    final liquid = Path()
      ..moveTo(-4.3, -18)
      ..quadraticBezierTo(-4, -9, 0, -4.5)
      ..quadraticBezierTo(4, -9, 4.3, -18)
      ..close();
    canvas.drawPath(liquid, champagneFill);
    canvas.drawPath(bowl, glassStroke);
    canvas.drawLine(const Offset(0, -4), const Offset(0, 12), glassStroke);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 13), width: 11, height: 3),
      glassStroke,
    );
    canvas.restore();
  }

  void _paintAccentBurst(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.9)
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final inner = Offset(math.cos(angle), math.sin(angle)) * (radius * 0.35);
      final outer = Offset(math.cos(angle), math.sin(angle)) * radius;
      canvas.drawLine(center + inner, center + outer, paint);
    }
  }

  @override
  bool shouldRepaint(_FestiveSidebarScenePainter oldDelegate) =>
      oldDelegate.meta != meta ||
      oldDelegate.yearText != yearText ||
      oldDelegate.progress != progress ||
      oldDelegate.yearStyle != yearStyle;
}
