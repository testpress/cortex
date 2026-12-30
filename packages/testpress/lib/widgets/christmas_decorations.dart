import 'dart:async';
import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:core/data/data.dart'
    show AppConfig, authProvider, cachedAuthFlagProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:profile/profile.dart' show OnboardingScreen;

import '../navigation/app_route_visibility.dart';
import '../navigation/bootstrap_provider.dart';

const _sleighAspectRatio = 3.0;
const _sleighFlightHeight = 0.35;

/// Test-only override for [christmasDecorationsEnabled] and [activeFestiveOccasionProvider].
@visibleForTesting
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

bool get christmasDecorationsEnabled =>
    christmasDecorationsOverride ??
    const String.fromEnvironment('CHRISTMAS_DECORATIONS') == 'true';

final christmasDecorationsActiveProvider = Provider.autoDispose<bool>((ref) {
  return ref.watch(activeFestiveOccasionProvider) == 'christmas';
});

class ChristmasSplash extends ConsumerStatefulWidget {
  const ChristmasSplash({super.key, required this.router, required this.child});

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<ChristmasSplash> createState() => _ChristmasSplashState();
}

class _ChristmasSplashState extends ConsumerState<ChristmasSplash> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onAppResume);
  }

  void _onAppResume() {
    if (!mounted) return;
    final isLoggedIn = ref.read(authProvider).asData?.value ?? false;
    if (isLoggedIn) {
      unawaited(ref.read(festiveCampaignProvider.notifier).refresh());
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(christmasDecorationsActiveProvider)) return widget.child;

    final bootstrap = ref.watch(bootstrapProvider);
    final signedIn =
        bootstrap == BootstrapState.authenticated ||
        (bootstrap == BootstrapState.loading &&
            ref.watch(cachedAuthFlagProvider));
    final path = appRoutePath(ref, widget.router);
    return AppSearchBarDecoration(
      overlayBuilder: (_, hasText) =>
          SearchBarChristmasOverlay(hasText: hasText),
      child: _SleighSplash(
        enabled: signedIn && (path == '/home' || path == '/'),
        child: widget.child,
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

final Path _unitSnowflakePath = _createUnitSnowflakePath();

Path _createUnitSnowflakePath() {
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

void _drawSnowflake(
  Canvas canvas,
  Offset center,
  double radius,
  Paint paint, {
  double rotation = 0.0,
}) {
  canvas
    ..save()
    ..translate(center.dx, center.dy)
    ..rotate(rotation)
    ..scale(radius)
    ..drawPath(_unitSnowflakePath, paint)
    ..restore();
}

class _SnowPainter extends CustomPainter {
  const _SnowPainter(this.progress, this.color);

  final double progress;
  final Color color;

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
      _drawSnowflake(
        canvas,
        Offset(x + drift, y * size.height),
        radius,
        paint,
        rotation: index + progress * (index.isEven ? 1.5 : -1.5),
      );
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

  static const _width = 104.0;
  static const _height = 92.0;
  static const _canvasWidth = 200.0;
  static const _canvasHeight = 112.5;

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
  static const _slotWidth = 112.0;
  static const _santaHeight = 100.0;
  static const _edgeOverlap = 44.0;

  late final AnimationController _slide;
  late final Animation<double> _alignment;
  bool _startedInitialOpen = false;
  bool? _lastMotion;

  @override
  void initState() {
    super.initState();
    _slide = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _alignment = Tween<double>(
      begin: -0.94,
      end: 0.94,
    ).animate(CurvedAnimation(parent: _slide, curve: Curves.easeInOutCubic));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = _allowsMotion(context);
    if ((!_startedInitialOpen || _lastMotion != motion) && widget.isOpen) {
      _startedInitialOpen = true;
      _lastMotion = motion;
      _syncMotion();
    } else {
      _lastMotion = motion;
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
    if (!widget.isOpen) return const SizedBox.shrink();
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
                final tilt = motion && _slide.isAnimating ? 0.08 : 0.0;
                return Align(
                  alignment: Alignment(0, motion ? _alignment.value : 0.94),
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

/// Paints pine sprigs, holly berries, ribbon, snow caps, snowflakes, red bow,
/// and softly swaying baubles over [AppSearchBar].
class SearchBarChristmasOverlay extends StatefulWidget {
  const SearchBarChristmasOverlay({super.key, this.hasText = false});

  final bool hasText;

  @override
  State<SearchBarChristmasOverlay> createState() =>
      _SearchBarChristmasOverlayState();
}

class _SearchBarChristmasOverlayState extends State<SearchBarChristmasOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sway;

  @override
  void initState() {
    super.initState();
    _sway = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_allowsMotion(context)) {
      if (!_sway.isAnimating) {
        _sway.repeat(reverse: true);
      }
    } else {
      _sway.stop();
    }
  }

  @override
  void dispose() {
    _sway.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final motion = _allowsMotion(context);
    return RepaintBoundary(
      child: CustomPaint(
        painter: _SearchBarChristmasPainter(
          sway: _sway,
          motion: motion,
          hasText: widget.hasText,
          isDark: design.isDark,
        ),
      ),
    );
  }
}

class _SearchBarChristmasPainter extends CustomPainter {
  _SearchBarChristmasPainter({
    required this.sway,
    required this.motion,
    required this.hasText,
    required this.isDark,
  }) : super(repaint: sway);

  static const _leafOutline = Color(0xFF0B3B1E);
  static const _leafDark = Color(0xFF14592F);
  static const _leafMid = Color(0xFF288547);
  static const _leafVein = Color(0xFF60C47C);
  static const _crimson = Color(0xFFD9232E);
  static const _crimsonDeep = Color(0xFF9E111B);
  static const _crimsonLight = Color(0xFFFF6666);
  static const _goldLight = Color(0xFFFFEC9E);
  static const _goldMid = Color(0xFFE5A620);
  static const _goldDark = Color(0xFFA06B08);
  static const _snowWhite = Color(0xFFFFFFFF);
  static const _snowRimLight = Color(0xFF9EC2E6);
  static const _snowRimDark = Color(0xFF7CA8D6);
  static const _iceBlue = Color(0xFF68A9E3);

  final Animation<double> sway;
  final bool motion;
  final bool hasText;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final swing = motion ? math.sin(sway.value * math.pi - math.pi / 2) : 0.0;
    _paintLeftCorner(canvas);
    _paintRightCorner(canvas, size, swing);
  }

  void _paintHollyLeaf(
    Canvas canvas,
    Offset base,
    double angle,
    double length, {
    double width = 13.0,
  }) {
    final w = width * 0.5;
    final leftSide = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.24, -w * 0.95, length * 0.36, -w * 0.55)
      ..quadraticBezierTo(length * 0.56, -w * 1.05, length * 0.68, -w * 0.52)
      ..quadraticBezierTo(length * 0.86, -w * 0.80, length, 0)
      ..close();
    final fullLeaf = Path()
      ..addPath(leftSide, Offset.zero)
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.24, w * 0.95, length * 0.36, w * 0.55)
      ..quadraticBezierTo(length * 0.56, w * 1.05, length * 0.68, w * 0.52)
      ..quadraticBezierTo(length * 0.86, w * 0.80, length, 0)
      ..close();

    canvas
      ..save()
      ..translate(base.dx, base.dy)
      ..rotate(angle);
    canvas.drawPath(fullLeaf, Paint()..color = _leafDark);
    canvas.drawPath(leftSide, Paint()..color = _leafMid);
    canvas.drawPath(
      fullLeaf,
      Paint()
        ..color = _leafOutline
        ..strokeWidth = 1.0
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    canvas.drawLine(
      Offset(length * 0.08, 0),
      Offset(length * 0.86, 0),
      Paint()
        ..color = _leafVein
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  void _paintSnowDrift(Canvas canvas, Path path) {
    canvas.drawPath(path, Paint()..color = _snowWhite);
    canvas.drawPath(
      path,
      Paint()
        ..color = isDark ? _snowRimDark : _snowRimLight
        ..strokeWidth = 1.1
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  void _paintLeftCorner(Canvas canvas) {
    // Bold scalloped holly leaves fanning around the top-left corner.
    _paintHollyLeaf(canvas, const Offset(15, 6), -2.42, 26, width: 14);
    _paintHollyLeaf(canvas, const Offset(17, 5), -1.78, 29, width: 15);
    _paintHollyLeaf(canvas, const Offset(20, 6), -1.08, 25, width: 13);

    // Bold curling red ribbon extending along the top border.
    final ribbon = Path()
      ..moveTo(26, 3)
      ..cubicTo(40, -7, 50, 7, 65, 1)
      ..cubicTo(74, -2, 82, 3, 88, 1);
    canvas.drawPath(
      ribbon,
      Paint()
        ..color = _crimsonDeep
        ..strokeWidth = 4.6
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      ribbon,
      Paint()
        ..color = _crimson
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Creamy snow caps following the top-left pill border.
    final leftSnow = Path()
      ..moveTo(2, 16)
      ..quadraticBezierTo(4, 2, 18, 0)
      ..quadraticBezierTo(30, -2, 38, 4)
      ..quadraticBezierTo(22, 8, 9, 17)
      ..close();
    _paintSnowDrift(canvas, leftSnow);

    final midSnow = Path()
      ..moveTo(52, 2)
      ..quadraticBezierTo(68, -3, 86, 2)
      ..quadraticBezierTo(69, 5, 52, 2)
      ..close();
    _paintSnowDrift(canvas, midSnow);

    // Three bright holly berries with crisp edge and highlight.
    const berries = [Offset(17, 1.5), Offset(23.5, 4), Offset(22.5, -2)];
    for (final center in berries) {
      canvas.drawCircle(center, 3.5, Paint()..color = _crimson);
      canvas.drawCircle(
        center,
        3.5,
        Paint()
          ..color = _crimsonDeep
          ..strokeWidth = 0.8
          ..style = PaintingStyle.stroke,
      );
      canvas.drawCircle(
        center + const Offset(-1.0, -1.0),
        1.0,
        Paint()..color = _snowWhite.withValues(alpha: 0.92),
      );
    }

    // Bottom-left ice-blue snowflake.
    _drawSnowflake(
      canvas,
      const Offset(14, 43),
      8.0,
      Paint()
        ..color = _iceBlue
        ..strokeWidth = 1.5 / 8.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  void _paintRightCorner(Canvas canvas, Size size, double swing) {
    final w = size.width;
    _drawSnowflake(
      canvas,
      Offset(w - (hasText ? 104 : 68), 14),
      7.0,
      Paint()
        ..color = _iceBlue
        ..strokeWidth = 1.4 / 7.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Bold bottom-right snow drift hugging the pill bottom edge.
    final rightSnow = Path()
      ..moveTo(w - 64, 47)
      ..quadraticBezierTo(w - 44, 40, w - 22, 46)
      ..quadraticBezierTo(w - 11, 47, w - 5, 43)
      ..quadraticBezierTo(w - 17, 50, w - 64, 47)
      ..close();
    _paintSnowDrift(canvas, rightSnow);

    // Scalloped holly leaves tucked under the top-right bow.
    _paintHollyLeaf(canvas, Offset(w - 18, 4), -2.68, 25, width: 13);
    _paintHollyLeaf(canvas, Offset(w - 16, 4), -0.32, 23, width: 12);
    _paintHollyLeaf(canvas, Offset(w - 13, 6), 0.42, 24, width: 12);

    // Larger gently swaying gold & snowflake-red baubles clear of X button.
    final baubleAnchor = Offset(w - (hasText ? 70 : 28), 3);
    _paintBaubles(canvas, baubleAnchor, swing);

    // Bold glossy red bow perched on the top-right corner.
    _paintRedBow(canvas, Offset(w - 16, 1));
  }

  void _paintBaubles(Canvas canvas, Offset anchor, double swing) {
    final cordPaint = Paint()
      ..color = _goldDark
      ..strokeWidth = 1.3;

    void drawBauble({
      required Offset pivotOffset,
      required double stringLength,
      required double radius,
      required double angle,
      required List<Color> gradientColors,
      required Color rimColor,
      bool drawSnowflake = false,
    }) {
      final pivot = anchor + pivotOffset;
      canvas
        ..save()
        ..translate(pivot.dx, pivot.dy)
        ..rotate(angle);

      final center = Offset(0, stringLength + radius);
      canvas.drawLine(Offset.zero, Offset(0, stringLength), cordPaint);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(0, stringLength + 0.5),
          width: 5.0,
          height: 3.0,
        ),
        Paint()..color = _goldDark,
      );

      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.35),
            colors: gradientColors,
          ).createShader(rect),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = rimColor
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke,
      );
      if (drawSnowflake) {
        final flakeRadius = radius * 0.58;
        _drawSnowflake(
          canvas,
          center,
          flakeRadius,
          Paint()
            ..color = _snowWhite
            ..strokeWidth = 1.4 / flakeRadius
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke,
        );
      } else {
        canvas.drawCircle(
          center + Offset(-radius * 0.32, -radius * 0.32),
          radius * 0.24,
          Paint()..color = _snowWhite.withValues(alpha: 0.78),
        );
      }
      canvas.restore();
    }

    drawBauble(
      pivotOffset: const Offset(-10, 1),
      stringLength: 9,
      radius: 8.2,
      angle: swing * 0.055,
      gradientColors: const [_goldLight, _goldMid, _goldDark],
      rimColor: _goldDark,
    );
    drawBauble(
      pivotOffset: const Offset(7, 1),
      stringLength: 14,
      radius: 10.0,
      angle: -swing * 0.045,
      gradientColors: const [_crimsonLight, _crimson, _crimsonDeep],
      rimColor: _crimsonDeep,
      drawSnowflake: true,
    );
  }

  void _paintRedBow(Canvas canvas, Offset center) {
    final fill = Paint()..color = _crimson;
    final shade = Paint()..color = _crimsonDeep;
    final outline = Paint()
      ..color = _crimsonDeep
      ..strokeWidth = 1.0
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final tails = Path()
      ..moveTo(center.dx - 1, center.dy + 3)
      ..quadraticBezierTo(
        center.dx - 8,
        center.dy + 14,
        center.dx - 11,
        center.dy + 20,
      )
      ..lineTo(center.dx - 4.5, center.dy + 16)
      ..close()
      ..moveTo(center.dx + 2, center.dy + 3)
      ..quadraticBezierTo(
        center.dx + 9,
        center.dy + 13,
        center.dx + 14,
        center.dy + 20,
      )
      ..lineTo(center.dx + 6, center.dy + 16)
      ..close();
    canvas.drawPath(tails, shade);

    final leftLoop = Path()
      ..moveTo(center.dx, center.dy + 1)
      ..cubicTo(
        center.dx - 16,
        center.dy - 12,
        center.dx - 19,
        center.dy + 8,
        center.dx,
        center.dy + 4,
      )
      ..close();
    final rightLoop = Path()
      ..moveTo(center.dx, center.dy + 1)
      ..cubicTo(
        center.dx + 16,
        center.dy - 12,
        center.dx + 19,
        center.dy + 8,
        center.dx,
        center.dy + 4,
      )
      ..close();
    canvas.drawPath(leftLoop, fill);
    canvas.drawPath(leftLoop, outline);
    canvas.drawPath(rightLoop, fill);
    canvas.drawPath(rightLoop, outline);
    canvas.drawCircle(center + const Offset(0, 2.5), 3.8, shade);
    canvas.drawCircle(center + const Offset(-0.8, 1.6), 1.8, fill);
  }

  @override
  bool shouldRepaint(_SearchBarChristmasPainter oldDelegate) =>
      oldDelegate.sway != sway ||
      oldDelegate.motion != motion ||
      oldDelegate.hasText != hasText ||
      oldDelegate.isDark != isDark;
}
