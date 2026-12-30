// Deliberate design-token exception: ambient particle colors match the fixed
// celebratory palettes defined by backend `festives.js` (confetti, holi,
// tricolor, embers, bats) so seasonal art looks identical in light and dark mode.
import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

import 'festive_occasion_meta.dart';

/// Non-interactive Home ambient animation matching backend `festives.js` effects.
class FestiveAmbientOverlay extends StatelessWidget {
  const FestiveAmbientOverlay({super.key, required this.occasion});

  final String occasion;

  @override
  Widget build(BuildContext context) {
    final meta = resolveFestiveOccasionMeta(occasion);
    if (meta == null || !MotionPreferences.shouldAnimate(context)) {
      return const SizedBox.shrink();
    }

    final design = Design.of(context);
    final duration = MotionPreferences.duration(
      context,
      design.motion.verySlow * 16,
    );
    if (duration == Duration.zero) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: duration,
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

  // Fixed celebratory particle palettes matching backend `festives.js` effects.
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
