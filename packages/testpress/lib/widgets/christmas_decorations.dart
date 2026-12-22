import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:core/data/data.dart' show AppConfig, cachedAuthFlagProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:profile/profile.dart' show OnboardingScreen;

import '../christmas_season.dart';
import '../navigation/app_route_visibility.dart';
import '../navigation/bootstrap_provider.dart';

const _sleighAspectRatio = 3.0;
const _sleighFlightHeight = 0.35;

bool get christmasDecorationsEnabled => isChristmasSeason(
  override: const String.fromEnvironment('CHRISTMAS_DECORATIONS'),
);

class ChristmasSplash extends ConsumerWidget {
  const ChristmasSplash({super.key, required this.router, required this.child});

  final GoRouter router;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!christmasDecorationsEnabled) return child;

    final bootstrap = ref.watch(bootstrapProvider);
    final signedIn =
        bootstrap == BootstrapState.authenticated ||
        (bootstrap == BootstrapState.loading &&
            ref.watch(cachedAuthFlagProvider));
    final path = appRoutePath(ref, router);
    return _SleighSplash(
      enabled: signedIn && (path == '/home' || path == '/'),
      child: child,
    );
  }
}

class _SleighSplash extends StatefulWidget {
  const _SleighSplash({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<_SleighSplash> createState() => _SleighSplashState();
}

class _SleighSplashState extends State<_SleighSplash>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 1800);
  static const _sleigh = AssetImage(
    'assets/santa_sleigh.png',
    package: 'testpress',
  );
  bool _assetsReady = false;
  bool _startupDecided = false;
  bool _showSleigh = false;
  late final AnimationController _flight;

  @override
  void initState() {
    super.initState();
    _flight = AnimationController(vsync: this, duration: _duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() => _showSleigh = false);
        }
      });
  }

  @override
  void dispose() {
    _flight.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateFlight();
  }

  @override
  void didUpdateWidget(_SleighSplash oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateFlight();
  }

  void _updateFlight() {
    final firstFrame = !_startupDecided;
    _startupDecided = true;
    if (!widget.enabled || !_allowsMotion(context)) {
      _flight.stop();
      _showSleigh = false;
      return;
    }
    if (!firstFrame) return;
    _showSleigh = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareSleigh());
  }

  Future<void> _prepareSleigh() async {
    if (!mounted || !_showSleigh) return;
    await Future.wait([
      precacheImage(_sleigh, context),
      precacheImage(
        const AssetImage(AppConfig.splashScreenImage),
        context,
        onError: (_, _) {}, // A client may only supply an institute logo.
      ),
    ]);
    if (!mounted || !_showSleigh) return;
    setState(() => _assetsReady = true);
    _flight.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(offstage: _showSleigh, child: widget.child),
        if (_showSleigh)
          Stack(
            fit: StackFit.expand,
            children: [
              const RepaintBoundary(child: OnboardingScreen()),
              if (_assetsReady)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = math.min(156.0, constraints.maxWidth * 0.34);
                    return ClipRect(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          RepaintBoundary(
                            child: CustomPaint(
                              painter: _SleighSparkles(
                                _flight,
                                width,
                                Design.of(context).colors.warning,
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.topLeft,
                            child: AnimatedBuilder(
                              animation: _flight,
                              child: RepaintBoundary(
                                child: Image(
                                  image: _sleigh,
                                  width: width,
                                  height: width / _sleighAspectRatio,
                                  excludeFromSemantics: true,
                                ),
                              ),
                              builder: (context, child) => Transform.translate(
                                offset: _flightOffset(
                                  constraints.biggest,
                                  width,
                                  _flight.value,
                                ),
                                child: child,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
      ],
    );
  }
}

Offset _flightOffset(Size bounds, double width, double progress) => Offset(
  (bounds.width + width) * progress - width,
  bounds.height * _sleighFlightHeight - width / _sleighAspectRatio / 2,
);

class _SleighSparkles extends CustomPainter {
  _SleighSparkles(this.flight, this.sleighWidth, this.color)
    : super(repaint: flight);

  final Animation<double> flight;
  final double sleighWidth;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var index = 0; index < 9; index++) {
      final progress = flight.value - (index + 1) * 0.015;
      if (progress <= 0) break;

      final position =
          _flightOffset(size, sleighWidth, progress) +
          Offset(
            18,
            sleighWidth / _sleighAspectRatio / 2 + math.sin(index * 2.4) * 12,
          );
      final radius = 1.8 + (index % 3) * 1.1;
      final fade = math.min(1.0, (1 - flight.value) * 12);
      paint.color = color.withValues(alpha: fade * (0.8 - index * 0.065));
      final star = Path()
        ..moveTo(position.dx, position.dy - radius)
        ..lineTo(position.dx + radius * 0.25, position.dy - radius * 0.25)
        ..lineTo(position.dx + radius, position.dy)
        ..lineTo(position.dx + radius * 0.25, position.dy + radius * 0.25)
        ..lineTo(position.dx, position.dy + radius)
        ..lineTo(position.dx - radius * 0.25, position.dy + radius * 0.25)
        ..lineTo(position.dx - radius, position.dy)
        ..lineTo(position.dx - radius * 0.25, position.dy - radius * 0.25)
        ..close();
      canvas.drawPath(star, paint);
    }
  }

  @override
  bool shouldRepaint(_SleighSparkles oldDelegate) =>
      oldDelegate.flight != flight ||
      oldDelegate.sleighWidth != sleighWidth ||
      oldDelegate.color != color;
}

bool _allowsMotion(BuildContext context) =>
    MotionPreferences.shouldAnimate(context) &&
    !MediaQuery.disableAnimationsOf(context);

class DashboardSnow extends StatelessWidget {
  const DashboardSnow({super.key});

  @override
  Widget build(BuildContext context) {
    if (!_allowsMotion(context)) return const SizedBox.shrink();

    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(seconds: 7),
            builder: (context, progress, _) {
              if (progress == 1) return const SizedBox.shrink();
              return CustomPaint(
                painter: _SnowPainter(
                  progress,
                  Design.of(context).colors.textSecondary,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SnowPainter extends CustomPainter {
  const _SnowPainter(this.progress, this.color);

  static final _flake = _createFlake();

  final double progress;
  final Color color;

  static Path _createFlake() {
    final path = Path();
    for (var arm = 0; arm < 6; arm++) {
      final angle = arm * math.pi / 3;
      final direction = Offset(math.cos(angle), math.sin(angle));
      final perpendicular = Offset(-direction.dy, direction.dx);
      final fork = direction * 0.58;
      final left = direction * 0.78 + perpendicular * 0.24;
      final right = direction * 0.78 - perpendicular * 0.24;
      path
        ..moveTo(0, 0)
        ..lineTo(direction.dx, direction.dy)
        ..moveTo(left.dx, left.dy)
        ..lineTo(fork.dx, fork.dy)
        ..lineTo(right.dx, right.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final opacity = math.min(1.0, (1 - progress) * 5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.17
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color.withValues(alpha: 0.48 * opacity);
    final random = math.Random(57);
    for (var index = 0; index < 20; index++) {
      final x = random.nextDouble() * size.width;
      final speed = 0.45 + random.nextDouble() * 0.65;
      final y = (random.nextDouble() + progress * speed) % 1;
      final drift = math.sin(progress * 7 + index) * 12;
      final radius = 4 + random.nextDouble() * 4;
      canvas
        ..save()
        ..translate(x + drift, y * size.height)
        ..rotate(index + progress * (index.isEven ? 1.5 : -1.5))
        ..scale(radius)
        ..drawPath(_flake, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_SnowPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
