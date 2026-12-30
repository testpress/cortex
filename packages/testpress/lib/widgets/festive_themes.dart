import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Test-only override for [activeFestiveOccasionProvider] Christmas parity.
bool? christmasDecorationsOverride;

/// Resolves the active festive occasion from test/build overrides or backend.
final activeFestiveOccasionProvider = Provider<String?>((ref) {
  final override = christmasDecorationsOverride;
  if (override == true) return 'christmas';
  if (override == false) return null;

  const christmasDefine = String.fromEnvironment('CHRISTMAS_DECORATIONS');
  if (christmasDefine == 'true') return 'christmas';
  if (christmasDefine == 'false') return null;

  const occasionDefine = String.fromEnvironment('FESTIVE_OCCASION');
  if (occasionDefine.trim().isNotEmpty) {
    return occasionDefine.trim().toLowerCase();
  }

  return ref.watch(festiveCampaignProvider)?.occasion;
});

enum FestiveAmbientEffect { snow, confetti, bats, colour, embers, petals }

@immutable
class FestiveOccasionMeta {
  const FestiveOccasionMeta({
    required this.key,
    required this.greeting,
    required this.tagline,
    required this.ambientEffect,
    required this.accentColor,
    required this.skyColors,
  });

  final String key;
  final String greeting;
  final String tagline;
  final FestiveAmbientEffect ambientEffect;
  final Color accentColor;
  final List<Color> skyColors;
}

const Map<String, FestiveOccasionMeta> _occasionMetadata = {
  'christmas': FestiveOccasionMeta(
    key: 'christmas',
    greeting: 'Merry Christmas!',
    tagline: 'Joy, peace and happy learning.',
    ambientEffect: FestiveAmbientEffect.snow,
    accentColor: Color(0xFFE23A45),
    skyColors: [Color(0xFF0B1530), Color(0xFF17274D), Color(0xFF253A63)],
  ),
  'new_year': FestiveOccasionMeta(
    key: 'new_year',
    greeting: 'Happy New Year!',
    tagline: 'New goals. A fresh start.',
    ambientEffect: FestiveAmbientEffect.confetti,
    accentColor: Color(0xFFF2C66D),
    skyColors: [Color(0xFF070A24), Color(0xFF22124D), Color(0xFF4A1D63)],
  ),
  'halloween': FestiveOccasionMeta(
    key: 'halloween',
    greeting: 'Happy Halloween!',
    tagline: 'Have a spooky good time.',
    ambientEffect: FestiveAmbientEffect.bats,
    accentColor: Color(0xFFFF8A1F),
    skyColors: [Color(0xFF120B24), Color(0xFF2A163B), Color(0xFF421D45)],
  ),
  'holi': FestiveOccasionMeta(
    key: 'holi',
    greeting: 'Happy Holi!',
    tagline: 'May your days be full of colour.',
    ambientEffect: FestiveAmbientEffect.colour,
    accentColor: Color(0xFFFF2E88),
    skyColors: [Color(0xFF1B1035), Color(0xFF39185A), Color(0xFF5A216D)],
  ),
  'diwali': FestiveOccasionMeta(
    key: 'diwali',
    greeting: 'Happy Diwali!',
    tagline: 'Light, joy and prosperity to you.',
    ambientEffect: FestiveAmbientEffect.embers,
    accentColor: Color(0xFFFFB52E),
    skyColors: [Color(0xFF0F1028), Color(0xFF26173B), Color(0xFF47203A)],
  ),
  'republic_day': FestiveOccasionMeta(
    key: 'republic_day',
    greeting: 'Happy Republic Day!',
    tagline: 'Celebrating our Constitution.',
    ambientEffect: FestiveAmbientEffect.petals,
    accentColor: Color(0xFFFF9933),
    skyColors: [Color(0xFF10223E), Color(0xFF1B3A5C), Color(0xFF194B49)],
  ),
  'independence_day': FestiveOccasionMeta(
    key: 'independence_day',
    greeting: 'Happy Independence Day!',
    tagline: 'Celebrating our freedom.',
    ambientEffect: FestiveAmbientEffect.petals,
    accentColor: Color(0xFF138808),
    skyColors: [Color(0xFF10223E), Color(0xFF1B3A5C), Color(0xFF194B49)],
  ),
};

FestiveOccasionMeta? resolveFestiveOccasionMeta(String? occasion) {
  if (occasion == null) return null;
  return _occasionMetadata[occasion.trim().toLowerCase()];
}

bool _allowsFestiveMotion(BuildContext context) =>
    MotionPreferences.shouldAnimate(context) &&
    !MediaQuery.disableAnimationsOf(context);

/// Returns the upcoming year for New Year greetings (matches backend `_upcoming_year`).
int festiveUpcomingYear([DateTime? now]) {
  final date = (now ?? DateTime.now()).toLocal();
  return date.month == DateTime.december ? date.year + 1 : date.year;
}

/// Non-interactive Home ambient animation matching backend `festives.js` effects.
class FestiveAmbientOverlay extends StatelessWidget {
  const FestiveAmbientOverlay({super.key, required this.occasion});

  final String occasion;

  @override
  Widget build(BuildContext context) {
    final meta = resolveFestiveOccasionMeta(occasion);
    if (meta == null || !_allowsFestiveMotion(context)) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(seconds: 10),
            builder: (context, progress, _) {
              if (progress == 1) return const SizedBox.shrink();
              return CustomPaint(
                painter: _FestiveAmbientPainter(
                  effect: meta.ambientEffect,
                  progress: progress,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FestiveAmbientPainter extends CustomPainter {
  const _FestiveAmbientPainter({required this.effect, required this.progress});

  final FestiveAmbientEffect effect;
  final double progress;

  static const _confettiPalette = [
    Color(0xFFF2C66D),
    Color(0xFFE9B949),
    Color(0xFFFFF1C1),
    Color(0xFFD9DDE6),
    Color(0xFFF4B6C2),
    Color(0xFFC9A227),
  ];

  static const _holiPalette = [
    Color(0xFFFF2E88),
    Color(0xFFFFC93C),
    Color(0xFF2ECC71),
    Color(0xFF3B82F6),
    Color(0xFFFF7A1A),
    Color(0xFFA855F7),
  ];

  static const _tricolorPalette = [
    Color(0xFFFF9933),
    Color(0xFFFFFFFF),
    Color(0xFF138808),
    Color(0xFFFFB366),
    Color(0xFF1FA31F),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final fadeOut = math.min(1.0, (1 - progress) * 5);
    switch (effect) {
      case FestiveAmbientEffect.confetti:
        _paintFallingPieces(
          canvas,
          size,
          count: 34,
          palette: _confettiPalette,
          fadeOut: fadeOut,
          roundRatio: 0.25,
          flipPieces: true,
        );
      case FestiveAmbientEffect.petals:
        _paintFallingPieces(
          canvas,
          size,
          count: 30,
          palette: _tricolorPalette,
          fadeOut: fadeOut,
          roundRatio: 0.35,
          flipPieces: false,
        );
      case FestiveAmbientEffect.embers:
        _paintEmbers(canvas, size, fadeOut);
      case FestiveAmbientEffect.colour:
        _paintColourBlooms(canvas, size, fadeOut);
      case FestiveAmbientEffect.bats:
        _paintBats(canvas, size, fadeOut);
      case FestiveAmbientEffect.snow:
        break;
    }
  }

  void _paintFallingPieces(
    Canvas canvas,
    Size size, {
    required int count,
    required List<Color> palette,
    required double fadeOut,
    required double roundRatio,
    required bool flipPieces,
  }) {
    final random = math.Random(2027);
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < count; i++) {
      final baseX = random.nextDouble() * size.width;
      final speed = 0.65 + random.nextDouble() * 0.55;
      final phase = (progress * speed + random.nextDouble() * 0.45) % 1.0;
      final y = -16 + phase * (size.height + 32);
      final sway = math.sin(progress * 10 + i * 1.3) * 18;
      final pieceSize = 6.0 + random.nextDouble() * 4.0;
      final isRound = random.nextDouble() < roundRatio;
      final color = palette[i % palette.length];
      final alpha = (0.75 + random.nextDouble() * 0.25) * fadeOut;
      paint.color = color.withValues(alpha: alpha);

      canvas
        ..save()
        ..translate(baseX + sway, y)
        ..rotate((i.isEven ? 1 : -1) * progress * 5 + i);
      if (flipPieces && !isRound) {
        final flipScale = math.cos(progress * 14 + i).abs().clamp(0.25, 1.0);
        canvas.scale(1.0, flipScale);
      }
      if (isRound) {
        canvas.drawCircle(Offset.zero, pieceSize * 0.45, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: pieceSize,
              height: pieceSize * 0.6,
            ),
            const Radius.circular(1),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  void _paintEmbers(Canvas canvas, Size size, double fadeOut) {
    final random = math.Random(42);
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 24; i++) {
      final x =
          random.nextDouble() * size.width + math.sin(progress * 8 + i) * 14;
      final speed = 0.55 + random.nextDouble() * 0.55;
      final y =
          size.height *
          (1.0 - ((progress * speed + random.nextDouble()) % 0.8));
      final radius = 2.0 + random.nextDouble() * 2.5;
      final alpha = (0.55 + 0.4 * math.sin(progress * 16 + i).abs()) * fadeOut;
      paint.color = const Color(0xFFFFB52E).withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  void _paintColourBlooms(Canvas canvas, Size size, double fadeOut) {
    final random = math.Random(77);
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 10; i++) {
      final x = random.nextDouble() * size.width;
      final y = (0.1 + random.nextDouble() * 0.7) * size.height - progress * 24;
      final radius = 50.0 + random.nextDouble() * 60.0 * (0.4 + progress * 0.8);
      final color = _holiPalette[i % _holiPalette.length];
      paint.color = color.withValues(alpha: 0.16 * fadeOut);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  void _paintBats(Canvas canvas, Size size, double fadeOut) {
    final random = math.Random(13);
    final paint = Paint()
      ..color = const Color(0xFF8A76A3).withValues(alpha: 0.75 * fadeOut)
      ..style = PaintingStyle.fill;
    for (var i = 0; i < 6; i++) {
      final t = (progress + i * 0.12) % 1.0;
      final x = -20 + t * (size.width + 40);
      final y =
          (0.08 + random.nextDouble() * 0.28) * size.height +
          math.sin(progress * 14 + i) * 8;
      final wing = 9.0 + random.nextDouble() * 5.0;
      final flap = math.sin(progress * 40 + i) * 4.0;
      final path = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x - wing * 0.5, y - flap - 4, x - wing, y + flap)
        ..quadraticBezierTo(x - wing * 0.35, y + 3, x, y + 2)
        ..quadraticBezierTo(x + wing * 0.35, y + 3, x + wing, y + flap)
        ..quadraticBezierTo(x + wing * 0.5, y - flap - 4, x, y)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_FestiveAmbientPainter oldDelegate) =>
      oldDelegate.effect != effect || oldDelegate.progress != progress;
}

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
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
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
    if (widget.isOpen && _allowsFestiveMotion(context)) {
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

    final motion = _allowsFestiveMotion(context);
    final upcomingYear = festiveUpcomingYear().toString();

    return Semantics(
      image: true,
      label: '${meta.greeting} ${meta.tagline}',
      child: ExcludeSemantics(
        child: Container(
          height: 132,
          margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x1FFFFFFF)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: meta.skyColors,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x59000000),
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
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
                  top: 24,
                  right: 12,
                  width: 142,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        meta.greeting,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Color(0xFFFFFFFF),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                          shadows: [
                            Shadow(
                              color: Color(0xB3000000),
                              blurRadius: 3,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        meta.tagline,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Color(0xD1FFFFFF),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                          shadows: [
                            Shadow(
                              color: Color(0xB3000000),
                              blurRadius: 3,
                              offset: Offset(0, 1),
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
  });

  final FestiveOccasionMeta meta;
  final String yearText;
  final double progress;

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

    // Year text matching web `tpny-year`
    final textPainter = TextPainter(
      text: TextSpan(
        text: yearText,
        style: const TextStyle(
          color: Color(0xFFF2C66D),
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          shadows: [Shadow(color: Color(0xFF7A5414), blurRadius: 2)],
        ),
      ),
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
      oldDelegate.progress != progress;
}
