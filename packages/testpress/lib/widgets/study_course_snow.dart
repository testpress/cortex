import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

import '../screens/dashboard/widgets/festive_decorate_card.dart';

class ChristmasSnowTrimCard extends StatelessWidget {
  const ChristmasSnowTrimCard({
    super.key,
    required this.showSnow,
    required this.child,
  });

  final bool showSnow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FestiveDecorateCard(
      decoration: showSnow ? const _ChristmasSnowTrim() : null,
      child: Padding(
        padding: EdgeInsets.only(top: showSnow ? 8 : 0),
        child: child,
      ),
    );
  }
}

class _ChristmasSnowTrim extends StatelessWidget {
  const _ChristmasSnowTrim();

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: double.infinity,
        height: 27,
        child: CustomPaint(
          painter: _SnowTrimPainter(
            shadow: design.colors.shadow,
            cornerRadius: design.radius.card.topLeft.x,
          ),
        ),
      ),
    );
  }
}

class _SnowTrimPainter extends CustomPainter {
  const _SnowTrimPainter({required this.shadow, required this.cornerRadius});

  final Color shadow;
  final double cornerRadius;
  static const _white = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final corner = math.min(cornerRadius, width / 5);
    final span = width - 2 * corner;
    double x(double fraction) => corner + span * fraction;

    final snow = Path()
      ..moveTo(0, 22)
      ..cubicTo(0, 10, corner * 0.45, 4, corner, 4)
      ..cubicTo(x(0.10), 4, x(0.13), 0, x(0.24), 3)
      ..cubicTo(x(0.36), 6, x(0.42), 2, x(0.51), 3)
      ..cubicTo(x(0.63), 4, x(0.69), 6, x(0.78), 3)
      ..cubicTo(x(0.87), 0, x(0.94), 1, x(1), 5)
      ..cubicTo(width - corner * 0.25, 7, width, 13, width, 22)
      ..cubicTo(width, 25, width - corner * 0.45, 23, width - corner * 0.55, 21)
      ..cubicTo(x(0.99), 16, x(0.96), 18, x(0.93), 16)
      ..cubicTo(x(0.89), 11, x(0.87), 12, x(0.84), 16)
      ..cubicTo(x(0.81), 20, x(0.78), 15, x(0.74), 13)
      ..cubicTo(x(0.68), 9, x(0.64), 17, x(0.58), 18)
      ..cubicTo(x(0.51), 19, x(0.47), 9, x(0.41), 13)
      ..cubicTo(x(0.34), 19, x(0.30), 18, x(0.25), 14)
      ..cubicTo(x(0.18), 8, x(0.14), 14, x(0.10), 16)
      ..cubicTo(x(0.05), 19, x(0.04), 13, x(0.00), 16)
      ..cubicTo(corner * 0.55, 20, corner * 0.20, 22, 2, 23)
      ..quadraticBezierTo(0, 24, 0, 22)
      ..close();

    canvas.drawPath(
      snow.shift(const Offset(0, 2)),
      Paint()
        ..color = shadow.withValues(alpha: shadow.a * 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    canvas.drawPath(
      snow,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFEFEFD),
            Color(0xFFF6F8FB),
            Color(0xFFE4EBF2),
            Color(0xFFB5C4D4),
          ],
          stops: [0, 0.30, 0.62, 1],
        ).createShader(Offset.zero & size),
    );

    // A broken ridge catches the light without tracing the entire edge.
    final ridge = Path()
      ..moveTo(corner * 0.48, 13)
      ..cubicTo(corner * 0.72, 9, x(0.02), 6, x(0.08), 7)
      ..moveTo(x(0.17), 7)
      ..cubicTo(x(0.23), 5, x(0.28), 10, x(0.35), 8)
      ..moveTo(x(0.43), 8)
      ..cubicTo(x(0.49), 5, x(0.57), 7, x(0.61), 9)
      ..moveTo(x(0.70), 8)
      ..cubicTo(x(0.77), 8, x(0.84), 3, x(0.90), 6)
      ..moveTo(x(0.95), 7)
      ..quadraticBezierTo(width - corner * 0.35, 9, width - 4, 15);
    canvas.save();
    canvas.clipPath(snow);
    canvas.drawPath(
      ridge,
      Paint()
        ..color = _white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.9),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SnowTrimPainter oldDelegate) =>
      shadow != oldDelegate.shadow || cornerRadius != oldDelegate.cornerRadius;
}
