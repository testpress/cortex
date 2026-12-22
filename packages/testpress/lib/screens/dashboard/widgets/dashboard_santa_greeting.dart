import 'dart:math' as math;

import 'package:flutter/widgets.dart';

class DashboardSantaGreeting extends StatelessWidget {
  const DashboardSantaGreeting({super.key, this.onStarted});

  final VoidCallback? onStarted;

  static const _slotWidth = 96.0;
  static const _height = 64.0;
  // The sprite has 14 transparent pixels below the boots at its source height.
  static const footInset = _height * 14 / 256;
  static const _frameWidth = _height * 0.75;
  static const _wavePosition = 29.0;
  static const _walkStarts = 0.30;
  static const _waveStarts = 0.56;
  static const _walkResumes = 0.76;
  static const _steps = [0, 1, 2, 1];

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: SizedBox(
          width: _slotWidth,
          height: _height,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 6500),
            child: const Image(
              image: AssetImage(
                'assets/santa_greeting.png',
                package: 'testpress',
              ),
              fit: BoxFit.fill,
            ),
            builder: (context, progress, sheet) {
              final markStarted = onStarted;
              if (progress > _walkStarts && markStarted != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted) markStarted();
                });
              }
              if (progress == 1) return const SizedBox.shrink();
              final greeting =
                  progress >= _waveStarts && progress < _walkResumes;
              final entry =
                  ((progress - _walkStarts) / (_waveStarts - _walkStarts))
                      .clamp(0.0, 1.0);
              final exit = ((progress - _walkResumes) / (1 - _walkResumes))
                  .clamp(0.0, 1.0);
              final x =
                  _slotWidth -
                  (_slotWidth - _wavePosition) *
                      (Curves.easeOut.transform(entry) -
                          Curves.easeIn.transform(exit));
              final step = ((progress * 6500) / 210).floor() % _steps.length;
              final returning = progress >= _walkResumes;
              final waveProgress =
                  (progress - _waveStarts) / (_walkResumes - _waveStarts);

              return Stack(
                children: [
                  Positioned(
                    left: x,
                    width: _frameWidth,
                    height: _height,
                    child: greeting
                        ? _buildWave(sheet!, waveProgress)
                        : Transform.flip(
                            flipX: returning,
                            child: _buildFrame(sheet!, _steps[step]),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  static Widget _buildFrame(Widget sheet, int frame) => ClipRect(
    child: Stack(
      children: [
        Positioned(
          left: -frame * _frameWidth,
          width: _frameWidth * 4,
          height: _height,
          child: sheet,
        ),
      ],
    ),
  );

  static Widget _buildWave(Widget sheet, double progress) {
    final pose = _buildFrame(sheet, 3);
    final angle = math.sin(progress * 4 * math.pi) * 0.22;
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipPath(clipper: const _WaveHandClipper(body: true), child: pose),
        Transform.rotate(
          angle: angle,
          alignment: const Alignment(-0.62, -0.32),
          child: ClipPath(clipper: const _WaveHandClipper(), child: pose),
        ),
      ],
    );
  }
}

class _WaveHandClipper extends CustomClipper<Path> {
  const _WaveHandClipper({this.body = false});

  final bool body;

  @override
  Path getClip(Size size) {
    // Sprite frame four has the palm to the left of the beard, above the cuff.
    final palm = Path()
      ..addRect(
        Rect.fromLTRB(
          size.width * 0.07,
          size.height * 0.17,
          size.width * 0.30,
          size.height * (body ? 0.34 : 0.36),
        ),
      );
    return body
        ? Path.combine(
            PathOperation.difference,
            Path()..addRect(Offset.zero & size),
            palm,
          )
        : palm;
  }

  @override
  bool shouldReclip(_WaveHandClipper oldClipper) => oldClipper.body != body;
}
