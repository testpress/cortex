import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

class ChristmasCardSnow extends StatelessWidget {
  const ChristmasCardSnow({super.key});

  static const double topOverhang = 7;

  @override
  Widget build(BuildContext context) {
    final colors = Design.of(context).colors;
    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: double.infinity,
        height: 24,
        child: CustomPaint(
          painter: _SnowCapPainter(colors.accent2, colors.shadow),
        ),
      ),
    );
  }
}

class _SnowCapPainter extends CustomPainter {
  const _SnowCapPainter(this.tint, this.shadow);

  final Color tint;
  final Color shadow;

  static const _white = Color(0xFFFFFFFF);

  // Each path starts at the outer corner and tapers towards the banner center.
  static final _leftDrift = Path()
    ..moveTo(0.00, 0.83)
    ..cubicTo(0.01, 0.56, 0.10, 0.31, 0.22, 0.23)
    ..cubicTo(0.30, 0.17, 0.36, 0.23, 0.43, 0.15)
    ..cubicTo(0.54, 0.03, 0.62, 0.05, 0.72, 0.16)
    ..cubicTo(0.82, 0.26, 0.98, 0.21, 1.00, 0.37)
    ..cubicTo(1.01, 0.47, 0.88, 0.48, 0.79, 0.49)
    ..cubicTo(0.68, 0.47, 0.68, 0.66, 0.59, 0.66)
    ..cubicTo(0.50, 0.66, 0.49, 0.54, 0.41, 0.57)
    ..cubicTo(0.30, 0.62, 0.28, 0.89, 0.18, 0.90)
    ..cubicTo(0.12, 0.92, 0.12, 0.82, 0.08, 0.88)
    ..cubicTo(0.04, 0.95, -0.01, 0.94, 0.00, 0.83)
    ..close();

  static final _rightDrift = Path()
    ..moveTo(0.00, 0.76)
    ..cubicTo(0.01, 0.51, 0.10, 0.29, 0.20, 0.23)
    ..cubicTo(0.30, 0.18, 0.37, 0.00, 0.48, 0.06)
    ..cubicTo(0.59, 0.08, 0.61, 0.22, 0.72, 0.19)
    ..cubicTo(0.86, 0.15, 0.99, 0.25, 1.00, 0.38)
    ..cubicTo(1.02, 0.49, 0.89, 0.47, 0.80, 0.51)
    ..cubicTo(0.71, 0.55, 0.71, 0.71, 0.64, 0.73)
    ..cubicTo(0.54, 0.76, 0.52, 0.52, 0.43, 0.55)
    ..cubicTo(0.32, 0.59, 0.34, 0.92, 0.24, 0.94)
    ..cubicTo(0.14, 0.96, 0.14, 0.70, 0.08, 0.76)
    ..cubicTo(0.04, 0.81, 0.00, 0.88, 0.00, 0.76)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_white, _white, Color.lerp(_white, tint, 0.22)!],
        stops: const [0, 0.44, 1],
      ).createShader(Offset.zero & size);
    final shadowPaint = Paint()
      ..color = shadow.withValues(alpha: 0.21)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1);

    void drawDrift(Path drift, double x, double width, double height) {
      final matrix = Matrix4.diagonal3Values(width, height, 1)
        ..setTranslationRaw(x, 0, 0);
      final path = drift.transform(matrix.storage);
      canvas.drawPath(path.shift(const Offset(0, 1)), shadowPaint);
      canvas.drawPath(path, paint);
    }

    drawDrift(
      _leftDrift,
      0,
      math.min(size.width * 0.27, 80.0),
      size.height * 0.94,
    );
    drawDrift(
      _rightDrift,
      size.width,
      -math.min(size.width * 0.32, 102.0),
      size.height,
    );
  }

  @override
  bool shouldRepaint(_SnowCapPainter oldDelegate) =>
      oldDelegate.tint != tint || oldDelegate.shadow != shadow;
}
