import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';

import 'login_branding.dart';

/// Shared responsive container for login screens that renders an optional
/// institute background image with readable scrim/card contrast and falls back
/// gracefully to the default solid surface and [LoginBranding].
class LoginBackgroundShell extends StatefulWidget {
  const LoginBackgroundShell({
    super.key,
    required this.formContent,
    this.fallbackAlignment = Alignment.center,
    this.topLeftAction,
  });

  final Widget formContent;
  final AlignmentGeometry fallbackAlignment;
  final Widget? topLeftAction;

  @override
  State<LoginBackgroundShell> createState() => _LoginBackgroundShellState();
}

class _LoginBackgroundShellState extends State<LoginBackgroundShell> {
  AssetBundle? _lastBundle;
  String? _lastPath;
  Future<bool>? _assetExistsFuture;

  Future<bool> _probeAsset(AssetBundle bundle, String assetPath) {
    if (identical(_lastBundle, bundle) &&
        _lastPath == assetPath &&
        _assetExistsFuture != null) {
      return _assetExistsFuture!;
    }
    _lastBundle = bundle;
    _lastPath = assetPath;
    _assetExistsFuture = _checkAssetExists(bundle, assetPath);
    return _assetExistsFuture!;
  }

  Future<bool> _checkAssetExists(AssetBundle bundle, String assetPath) async {
    if (assetPath.isEmpty) return false;
    try {
      await bundle.load(assetPath);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final bundle = DefaultAssetBundle.of(context);
    final isBrilliantPala = AppConfig.isBrilliantPala;

    return ColoredBox(
      color: design.colors.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final isTablet = DeviceOrientationHelper.isTablet(size);
          final isLandscape = constraints.maxWidth > constraints.maxHeight;
          final imagePath = AppConfig.loginBackgroundImagePath(
            isTablet: isTablet,
            isLandscape: isLandscape,
          );

          return FutureBuilder<bool>(
            future: _probeAsset(bundle, imagePath),
            builder: (context, snapshot) {
              final hasBackgroundImage = snapshot.data == true;
              final isWaitingBrilliantPala =
                  isBrilliantPala &&
                  snapshot.connectionState == ConnectionState.waiting;
              final hideBranding =
                  isBrilliantPala &&
                  (hasBackgroundImage || isWaitingBrilliantPala);

              final formCard = Container(
                width: double.infinity,
                constraints: BoxConstraints(maxWidth: isTablet ? 440 : 400),
                padding: EdgeInsets.all(design.spacing.lg),
                decoration: hasBackgroundImage
                    ? BoxDecoration(
                        color: design.colors.card.withValues(
                          alpha: design.isDark ? 0.94 : 0.92,
                        ),
                        borderRadius: design.radius.card,
                        border: Border.all(
                          color: design.colors.border.withValues(alpha: 0.85),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF000000,
                            ).withValues(alpha: design.isDark ? 0.35 : 0.14),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      )
                    : BoxDecoration(
                        color: design.colors.card,
                        borderRadius: design.radius.card,
                      ),
                child: widget.formContent,
              );

              final topLogoSpacer =
                  (constraints.maxHeight * (isLandscape ? 0.24 : 0.21)).clamp(
                    110.0,
                    220.0,
                  );

              final scrollContent = SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: design.spacing.md,
                  right: design.spacing.md,
                  top: hideBranding ? topLogoSpacer : design.spacing.md,
                  bottom: design.spacing.xl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!hideBranding) ...[
                      const LoginBranding(),
                      SizedBox(height: design.spacing.xxl),
                    ],
                    formCard,
                  ],
                ),
              );

              return Stack(
                fit: StackFit.expand,
                children: [
                  if (hasBackgroundImage) ...[
                    Positioned.fill(
                      child: Image.asset(
                        imagePath,
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                        errorBuilder: (_, _, _) =>
                            ColoredBox(color: design.colors.surface),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ColoredBox(
                          color: design.isDark
                              ? const Color(0xFF000000).withValues(alpha: 0.45)
                              : const Color(0xFFFFFFFF).withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                  ],
                  SafeArea(
                    bottom: !hasBackgroundImage,
                    child: Stack(
                      children: [
                        Align(
                          alignment: hideBranding
                              ? Alignment.topCenter
                              : widget.fallbackAlignment,
                          child: scrollContent,
                        ),
                        if (widget.topLeftAction != null)
                          Positioned(
                            top: design.spacing.md,
                            left: design.spacing.md,
                            child: hasBackgroundImage
                                ? DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: design.colors.card.withValues(
                                        alpha: 0.88,
                                      ),
                                      borderRadius: design.radius.button,
                                      border: Border.all(
                                        color: design.colors.border,
                                      ),
                                    ),
                                    child: widget.topLeftAction!,
                                  )
                                : widget.topLeftAction!,
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
