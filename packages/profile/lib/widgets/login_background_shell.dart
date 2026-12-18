import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/foundation.dart';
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
  static const double _phoneCardMaxWidth = 400.0;
  static const double _tabletCardMaxWidth = 440.0;
  static const double _portraitTopSpacerRatio = 0.21;
  static const double _landscapeTopSpacerRatio = 0.24;
  static const double _minTopSpacer = 110.0;
  static const double _maxTopSpacer = 220.0;
  static const double _darkCardAlpha = 0.94;
  static const double _lightCardAlpha = 0.92;
  static const double _cardBorderAlpha = 0.85;
  static const double _darkScrimAlpha = 0.45;
  static const double _lightScrimAlpha = 0.08;
  static const double _actionChipAlpha = 0.88;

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
    } catch (error) {
      if (kDebugMode) {
        debugPrint(
          'LoginBackgroundShell: asset "$assetPath" unavailable ($error); falling back to surface background.',
        );
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final bundle = DefaultAssetBundle.of(context);
    final hideBrandingWhenActive = AppConfig.hideLoginBrandingOnBackground;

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
              final isWaitingWithHiddenBranding =
                  hideBrandingWhenActive &&
                  snapshot.connectionState == ConnectionState.waiting;
              final hideBranding =
                  hideBrandingWhenActive &&
                  (hasBackgroundImage || isWaitingWithHiddenBranding);

              final formCard = Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxWidth: isTablet ? _tabletCardMaxWidth : _phoneCardMaxWidth,
                ),
                padding: EdgeInsets.all(design.spacing.lg),
                decoration: hasBackgroundImage
                    ? BoxDecoration(
                        color: design.colors.card.withValues(
                          alpha: design.isDark
                              ? _darkCardAlpha
                              : _lightCardAlpha,
                        ),
                        borderRadius: design.radius.card,
                        border: Border.all(
                          color: design.colors.border.withValues(
                            alpha: _cardBorderAlpha,
                          ),
                        ),
                        boxShadow: design.shadows.floating,
                      )
                    : BoxDecoration(
                        color: design.colors.card,
                        borderRadius: design.radius.card,
                      ),
                child: widget.formContent,
              );

              final topLogoSpacer =
                  (constraints.maxHeight *
                          (isLandscape
                              ? _landscapeTopSpacerRatio
                              : _portraitTopSpacerRatio))
                      .clamp(_minTopSpacer, _maxTopSpacer);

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
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) =>
                            ColoredBox(color: design.colors.surface),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ColoredBox(
                          color: design.isDark
                              ? design.colors.overlay.withValues(
                                  alpha: _darkScrimAlpha,
                                )
                              : design.colors.card.withValues(
                                  alpha: _lightScrimAlpha,
                                ),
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
                                        alpha: _actionChipAlpha,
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
