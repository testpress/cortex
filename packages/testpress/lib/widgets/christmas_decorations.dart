import 'dart:async';
import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:core/data/data.dart' show AppConfig, cachedAuthFlagProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:profile/profile.dart' show OnboardingScreen;

import '../christmas_season.dart';
import '../navigation/app_route_visibility.dart';
import '../navigation/bootstrap_provider.dart';

const _sleighAspectRatio = 3.0;
const _sleighFlightHeight = 0.35;

/// Test-only override for [christmasDecorationsEnabled].
@visibleForTesting
bool? christmasDecorationsOverride;

bool get christmasDecorationsEnabled =>
    christmasDecorationsOverride ??
    isChristmasSeason(
      override: const String.fromEnvironment('CHRISTMAS_DECORATIONS'),
    );

final christmasDecorationsActiveProvider = Provider.autoDispose<bool>((ref) {
  final now = DateTime.now();
  final midnight = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(midnight.difference(now), ref.invalidateSelf);
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  ref.onDispose(lifecycle.dispose);
  return christmasDecorationsEnabled;
});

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
    return AppSearchBarDecoration(
      rightOverlayBuilder: (_) => const SearchBarChristmasOverlay(),
      child: _SleighSplash(
        enabled: signedIn && (path == '/home' || path == '/'),
        child: child,
      ),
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
      _drawSparkle(canvas, position, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_SleighSparkles oldDelegate) =>
      oldDelegate.flight != flight ||
      oldDelegate.sleighWidth != sleighWidth ||
      oldDelegate.color != color;
}

void _drawSparkle(Canvas canvas, Offset center, double radius, Paint paint) {
  final arm = radius * 0.25;
  final star = Path()
    ..moveTo(center.dx, center.dy - radius)
    ..lineTo(center.dx + arm, center.dy - arm)
    ..lineTo(center.dx + radius, center.dy)
    ..lineTo(center.dx + arm, center.dy + arm)
    ..lineTo(center.dx, center.dy + radius)
    ..lineTo(center.dx - arm, center.dy + arm)
    ..lineTo(center.dx - radius, center.dy)
    ..lineTo(center.dx - arm, center.dy - arm)
    ..close();
  canvas.drawPath(star, paint);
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

/// Renders a navigation tab icon with a crisp vector holly accent perched on
/// the active tab, bouncing cleanly into place on selection.
class ChristmasTabIcon extends StatefulWidget {
  const ChristmasTabIcon({
    super.key,
    required this.icon,
    this.activeIcon,
    required this.isActive,
    required this.color,
    required this.size,
  });

  final IconData icon;
  final IconData? activeIcon;
  final bool isActive;
  final Color color;
  final double size;

  @override
  State<ChristmasTabIcon> createState() => _ChristmasTabIconState();
}

class _ChristmasTabIconState extends State<ChristmasTabIcon>
    with SingleTickerProviderStateMixin {
  static const _restingTilt = 0.14;

  late final AnimationController _bounce;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ChristmasTabIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      if (_allowsMotion(context)) {
        _bounce.forward(from: 0);
      } else {
        _bounce.value = 1.0;
      }
    } else if (!widget.isActive) {
      _bounce.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseIcon = Icon(
      widget.isActive ? (widget.activeIcon ?? widget.icon) : widget.icon,
      size: widget.size,
      color: widget.color,
    );
    if (!widget.isActive) return baseIcon;

    final colors = Design.of(context).colors;
    final ornamentSize = widget.size * 0.65;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        baseIcon,
        Positioned(
          top: -widget.size * 0.20,
          right: -widget.size * 0.28,
          width: ornamentSize,
          height: ornamentSize,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: AnimatedBuilder(
                animation: _bounce,
                child: CustomPaint(
                  size: Size.square(ornamentSize),
                  painter: _HollyOrnamentPainter(
                    leafColor: colors.success,
                    berryColor: colors.error,
                  ),
                ),
                builder: (context, child) {
                  final t = _bounce.value;
                  final scale = t < 0.55
                      ? 0.35 + Curves.easeOutCubic.transform(t / 0.55) * 0.90
                      : 1.25 -
                            Curves.easeInOut.transform((t - 0.55) / 0.45) *
                                0.25;
                  final tilt =
                      _restingTilt + math.sin(t * math.pi * 2) * 0.18 * (1 - t);
                  return Transform.rotate(
                    angle: tilt,
                    alignment: Alignment.bottomLeft,
                    child: Transform.scale(
                      scale: scale,
                      alignment: Alignment.bottomLeft,
                      child: child,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HollyOrnamentPainter extends CustomPainter {
  const _HollyOrnamentPainter({
    required this.leafColor,
    required this.berryColor,
  });

  final Color leafColor;
  final Color berryColor;

  void _drawLeaf(Canvas canvas, Offset origin, double angle, double length) {
    canvas
      ..save()
      ..translate(origin.dx, origin.dy)
      ..rotate(angle);
    final leaf = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.35, -length * 0.34, length, 0)
      ..quadraticBezierTo(length * 0.35, length * 0.34, 0, 0)
      ..close();
    canvas.drawPath(leaf, Paint()..color = leafColor);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final joint = Offset(size.width * 0.30, size.height * 0.70);
    _drawLeaf(canvas, joint, -0.78, size.width * 0.68);
    _drawLeaf(canvas, joint, 0.22, size.width * 0.65);

    final berryPaint = Paint()..color = berryColor;
    final glintPaint = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.85);

    final b1 = Offset(joint.dx - size.width * 0.08, joint.dy - 0.5);
    final b2 = Offset(
      joint.dx + size.width * 0.18,
      joint.dy + size.height * 0.08,
    );
    final r1 = size.width * 0.15;
    final r2 = size.width * 0.13;

    canvas
      ..drawCircle(b1, r1, berryPaint)
      ..drawCircle(b1 + Offset(-r1 * 0.28, -r1 * 0.28), r1 * 0.28, glintPaint)
      ..drawCircle(b2, r2, berryPaint)
      ..drawCircle(b2 + Offset(-r2 * 0.28, -r2 * 0.28), r2 * 0.28, glintPaint);
  }

  @override
  bool shouldRepaint(_HollyOrnamentPainter oldDelegate) =>
      oldDelegate.leafColor != leafColor ||
      oldDelegate.berryColor != berryColor;
}

/// Paints a warm active-tab holiday glow and multi-color pops above the newly
/// selected tab on tap in the floating tab bar.
class ChristmasTabBarOverlay extends StatefulWidget {
  const ChristmasTabBarOverlay({
    super.key,
    required this.activeIndex,
    required this.itemCount,
  });

  final int activeIndex;
  final int itemCount;

  @override
  State<ChristmasTabBarOverlay> createState() => _ChristmasTabBarOverlayState();
}

class _ChristmasTabBarOverlayState extends State<ChristmasTabBarOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst;

  @override
  void initState() {
    super.initState();
    _burst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ChristmasTabBarOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activeIndex >= 0 &&
        widget.itemCount > 0 &&
        widget.activeIndex != oldWidget.activeIndex) {
      if (_allowsMotion(context)) {
        _burst.forward(from: 0);
      } else {
        _burst.stop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final palette = _christmasPalette(design);

    return RepaintBoundary(
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _ActiveTabGlowPainter(
              activeIndex: widget.activeIndex,
              itemCount: widget.itemCount,
              isDark: design.isDark,
              palette: palette,
            ),
          ),
          CustomPaint(
            painter: _TabSparklesPainter(
              burst: _burst,
              activeIndex: widget.activeIndex,
              itemCount: widget.itemCount,
              palette: palette,
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints a festive glow and tap pop burst for a landscape navigation rail item.
class ChristmasRailItemOverlay extends StatefulWidget {
  const ChristmasRailItemOverlay({
    super.key,
    required this.index,
    required this.isActive,
  });

  final int index;
  final bool isActive;

  @override
  State<ChristmasRailItemOverlay> createState() =>
      _ChristmasRailItemOverlayState();
}

class _ChristmasRailItemOverlayState extends State<ChristmasRailItemOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst;

  @override
  void initState() {
    super.initState();
    _burst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ChristmasRailItemOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive && _allowsMotion(context)) {
      _burst.forward(from: 0);
    } else if (!widget.isActive && oldWidget.isActive) {
      _burst.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return RepaintBoundary(
      child: CustomPaint(
        painter: _RailItemChristmasPainter(
          burst: _burst,
          index: widget.index,
          isActive: widget.isActive,
          isDark: design.isDark,
          palette: _christmasPalette(design),
        ),
      ),
    );
  }
}

List<Color> _christmasPalette(DesignConfig design) {
  final colors = design.colors;
  return [colors.error, colors.warning, colors.success, colors.primary];
}

void _paintActiveTabGlow(
  Canvas canvas,
  Offset center,
  double slotWidth,
  int colorIndex,
  bool isDark,
  List<Color> palette,
) {
  final glowRadius = math.min(slotWidth * 0.55, 42.0);
  final glowColor = palette[colorIndex % palette.length];
  canvas.drawCircle(
    center,
    glowRadius,
    Paint()
      ..color = glowColor.withValues(alpha: isDark ? 0.14 : 0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
  );
}

void _paintTabSparkles(
  Canvas canvas,
  Animation<double> burst,
  Offset origin,
  double spreadX,
  List<Color> palette,
) {
  if (!burst.isAnimating) return;

  final progress = burst.value;
  final fade = progress < 0.20
      ? progress / 0.20
      : math.max(0.0, (1 - progress) / 0.80);
  final paint = Paint();

  for (var index = 0; index < 10; index++) {
    final angle = -math.pi * 0.92 + index * (math.pi * 0.84 / 9);
    final distance =
        Curves.easeOut.transform(progress) *
        spreadX *
        (index.isEven ? 1.0 : 0.82);
    final dx = math.cos(angle) * distance;
    final dy = math.sin(angle) * distance * 0.88 - 4;
    final position = origin + Offset(dx, dy);
    final color = palette[index % palette.length];
    paint.color = color.withValues(alpha: fade * 0.95);

    if (index.isEven) {
      final radius = (2.6 + (index % 3) * 0.9) * (1 - progress * 0.30);
      _drawSparkle(canvas, position, radius, paint);
    } else {
      final dotRadius = (1.6 + (index % 3) * 0.5) * (1 - progress * 0.25);
      canvas.drawCircle(position, dotRadius, paint);
    }
  }
}

class _ActiveTabGlowPainter extends CustomPainter {
  const _ActiveTabGlowPainter({
    required this.activeIndex,
    required this.itemCount,
    required this.isDark,
    required this.palette,
  });

  final int activeIndex;
  final int itemCount;
  final bool isDark;
  final List<Color> palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || activeIndex < 0 || itemCount <= 0) return;

    final tabWidth = size.width / itemCount;
    _paintActiveTabGlow(
      canvas,
      Offset((activeIndex + 0.5) * tabWidth, size.height * 0.5),
      tabWidth,
      activeIndex,
      isDark,
      palette,
    );
  }

  @override
  bool shouldRepaint(_ActiveTabGlowPainter oldDelegate) =>
      oldDelegate.activeIndex != activeIndex ||
      oldDelegate.itemCount != itemCount ||
      oldDelegate.isDark != isDark ||
      oldDelegate.palette != palette;
}

class _TabSparklesPainter extends CustomPainter {
  _TabSparklesPainter({
    required this.burst,
    required this.activeIndex,
    required this.itemCount,
    required this.palette,
  }) : super(repaint: burst);

  final Animation<double> burst;
  final int activeIndex;
  final int itemCount;
  final List<Color> palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (!burst.isAnimating || activeIndex < 0 || itemCount <= 0) return;

    final tabWidth = size.width / itemCount;
    _paintTabSparkles(
      canvas,
      burst,
      Offset((activeIndex + 0.5) * tabWidth, 10),
      math.min(34.0, tabWidth * 0.42),
      palette,
    );
  }

  @override
  bool shouldRepaint(_TabSparklesPainter oldDelegate) =>
      oldDelegate.burst != burst ||
      oldDelegate.activeIndex != activeIndex ||
      oldDelegate.itemCount != itemCount ||
      oldDelegate.palette != palette;
}

class _RailItemChristmasPainter extends CustomPainter {
  _RailItemChristmasPainter({
    required this.burst,
    required this.index,
    required this.isActive,
    required this.isDark,
    required this.palette,
  }) : super(repaint: burst);

  final Animation<double> burst;
  final int index;
  final bool isActive;
  final bool isDark;
  final List<Color> palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    if (isActive) {
      _paintActiveTabGlow(
        canvas,
        Offset(size.width * 0.5, size.height * 0.5),
        size.width,
        index,
        isDark,
        palette,
      );
    }
    _paintTabSparkles(
      canvas,
      burst,
      Offset(size.width * 0.5, 16),
      math.min(30.0, size.width * 0.40),
      palette,
    );
  }

  @override
  bool shouldRepaint(_RailItemChristmasPainter oldDelegate) =>
      oldDelegate.burst != burst ||
      oldDelegate.index != index ||
      oldDelegate.isActive != isActive ||
      oldDelegate.isDark != isDark ||
      oldDelegate.palette != palette;
}

class DashboardSnowman extends StatelessWidget {
  const DashboardSnowman({super.key});

  static const _width = 144.0;
  static const _height = 132.0;
  static const _canvasWidth = 276.0;
  static const _canvasHeight = 155.25;

  @override
  Widget build(BuildContext context) {
    final motion = _allowsMotion(context);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: SizedBox(
            width: _width,
            height: _height,
            child: ClipRect(
              child: OverflowBox(
                maxWidth: _canvasWidth,
                maxHeight: _canvasHeight,
                child: Lottie.asset(
                  'assets/christmas_snowman.json',
                  package: 'testpress',
                  width: _canvasWidth,
                  height: _canvasHeight,
                  fit: BoxFit.contain,
                  animate: motion,
                  repeat: motion,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardDrawerSanta extends StatefulWidget {
  const DashboardDrawerSanta({super.key, required this.isOpen});

  final bool isOpen;

  @override
  State<DashboardDrawerSanta> createState() => _DashboardDrawerSantaState();
}

class _DashboardDrawerSantaState extends State<DashboardDrawerSanta>
    with SingleTickerProviderStateMixin {
  static const _slotWidth = 104.0;
  static const _santaHeight = 94.0;
  static const _edgeOverlap = 52.0;

  late final AnimationController _slide;
  late final Animation<double> _alignment;
  bool _startedInitialOpen = false;

  @override
  void initState() {
    super.initState();
    _slide = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    );
    _alignment = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: -1.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOutSine)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: -1.0,
        ).chain(CurveTween(curve: Curves.easeInOutSine)),
        weight: 50,
      ),
    ]).animate(_slide);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_startedInitialOpen && widget.isOpen) {
      _startedInitialOpen = true;
      _syncMotion();
    }
  }

  @override
  void didUpdateWidget(DashboardDrawerSanta oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen && !oldWidget.isOpen) {
      _syncMotion();
    } else if (!widget.isOpen && oldWidget.isOpen) {
      _slide.stop();
    }
  }

  void _syncMotion() {
    if (_allowsMotion(context)) {
      _slide.forward(from: 0);
    } else {
      _slide.stop();
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = _allowsMotion(context);
    final padding = MediaQuery.paddingOf(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: padding.top + 8,
          bottom: padding.bottom + 8,
          right: -_edgeOverlap,
          width: _slotWidth,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _slide,
              builder: (context, child) {
                final tilt = _slide.isAnimating
                    ? (_slide.value < 0.5 ? 0.10 : -0.10)
                    : 0.0;
                return Align(
                  alignment: Alignment(0, motion ? _alignment.value : -1.0),
                  child: Transform.rotate(angle: tilt, child: child),
                );
              },
              child: SizedBox(
                width: _slotWidth,
                height: _santaHeight,
                child: Lottie.asset(
                  'assets/christmas_drawer_santa.json',
                  package: 'testpress',
                  width: _slotWidth,
                  height: _santaHeight,
                  fit: BoxFit.contain,
                  animate: motion,
                  repeat: false,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SearchBarChristmasOverlay extends StatelessWidget {
  const SearchBarChristmasOverlay({super.key});

  static const _width = 108.0;
  static const _height = 134.0;

  @override
  Widget build(BuildContext context) {
    final motion = _allowsMotion(context);
    return RepaintBoundary(
      child: Lottie.asset(
        'assets/christmas_search_hanger.json',
        package: 'testpress',
        width: _width,
        height: _height,
        fit: BoxFit.contain,
        alignment: Alignment.topCenter,
        animate: motion,
        repeat: motion,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}
