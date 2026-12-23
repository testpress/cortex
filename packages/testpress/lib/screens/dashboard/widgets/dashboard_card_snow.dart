import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

class ChristmasCardSnow extends StatelessWidget {
  const ChristmasCardSnow({super.key}) : _profile = false;
  const ChristmasCardSnow.profile({super.key}) : _profile = true;

  static const double topOverhang = 7;

  final bool _profile;

  @override
  Widget build(BuildContext context) {
    final colors = Design.of(context).colors;
    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: double.infinity,
        height: 24,
        child: CustomPaint(
          painter: _SnowCapPainter(colors.accent2, colors.shadow, _profile),
        ),
      ),
    );
  }
}

class _SnowCapPainter extends CustomPainter {
  const _SnowCapPainter(this.tint, this.shadow, this.profile);

  final Color tint;
  final Color shadow;
  final bool profile;

  static const _white = Color(0xFFFFFFFF);

  // Each path starts at the outer corner and tapers inward.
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

  static final _profileLeftDrift = Path()
    ..moveTo(0.01, 0.79)
    ..cubicTo(0.01, 0.50, 0.12, 0.22, 0.26, 0.20)
    ..cubicTo(0.38, 0.18, 0.42, 0.01, 0.55, 0.05)
    ..cubicTo(0.66, 0.08, 0.69, 0.20, 0.79, 0.22)
    ..cubicTo(0.88, 0.23, 0.98, 0.28, 1.00, 0.36)
    ..cubicTo(1.01, 0.47, 0.88, 0.49, 0.80, 0.47)
    ..cubicTo(0.68, 0.44, 0.63, 0.61, 0.53, 0.60)
    ..cubicTo(0.45, 0.59, 0.40, 0.52, 0.34, 0.60)
    ..cubicTo(0.27, 0.68, 0.26, 0.94, 0.16, 0.94)
    ..cubicTo(0.10, 0.94, 0.10, 0.83, 0.07, 0.83)
    ..cubicTo(0.02, 0.86, 0.00, 0.91, 0.01, 0.79)
    ..close();

  static final _profileRightDrift = Path()
    ..moveTo(0.00, 0.94)
    ..cubicTo(0.00, 0.54, 0.17, 0.30, 0.38, 0.23)
    ..cubicTo(0.54, 0.18, 0.57, 0.11, 0.72, 0.16)
    ..cubicTo(0.82, 0.21, 0.98, 0.18, 1.00, 0.31)
    ..cubicTo(1.02, 0.43, 0.82, 0.41, 0.71, 0.44)
    ..cubicTo(0.54, 0.48, 0.53, 0.69, 0.41, 0.67)
    ..cubicTo(0.30, 0.65, 0.24, 0.58, 0.16, 0.70)
    ..quadraticBezierTo(0.01, 1.06, 0.00, 0.94)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: profile
            ? const [Color(0xFFFEFEFD), Color(0xFFF6F8FB), Color(0xFFB5C4D4)]
            : [_white, _white, Color.lerp(_white, tint, 0.22)!],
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
      profile ? _profileLeftDrift : _leftDrift,
      0,
      profile
          ? math.min(size.width * 0.34, 120.0)
          : math.min(size.width * 0.27, 80.0),
      size.height * (profile ? 1 : 0.94),
    );
    drawDrift(
      profile ? _profileRightDrift : _rightDrift,
      size.width,
      profile
          ? -math.min(size.width * 0.20, 68.0)
          : -math.min(size.width * 0.32, 102.0),
      size.height * (profile ? 0.76 : 1),
    );
  }

  @override
  bool shouldRepaint(_SnowCapPainter oldDelegate) =>
      oldDelegate.tint != tint ||
      oldDelegate.shadow != shadow ||
      oldDelegate.profile != profile;
}
