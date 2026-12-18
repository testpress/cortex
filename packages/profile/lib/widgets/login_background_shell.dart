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

  AssetBundle? _bundle;
  final Map<String, bool> _assetAvailability = <String, bool>{};
  final Set<String> _inFlightPaths = <String>{};
  String? _lastVerifiedImagePath;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (!identical(_bundle, bundle)) {
      _bundle = bundle;
      _assetAvailability.clear();
      _inFlightPaths.clear();
      _lastVerifiedImagePath = null;
    }
    _preprobeConfiguredVariants(bundle);
  }

  void _preprobeConfiguredVariants(AssetBundle bundle) {
    final candidates = <String>{
      AppConfig.loginBackgroundMobilePath,
      AppConfig.loginBackgroundTabletPortraitPath,
      AppConfig.loginBackgroundTabletLandscapePath,
    };
    for (final path in candidates) {
      if (path.isNotEmpty) {
        _ensureProbed(bundle, path);
      }
    }
  }

  void _ensureProbed(AssetBundle bundle, String assetPath) {
    if (assetPath.isEmpty ||
        _assetAvailability.containsKey(assetPath) ||
        _inFlightPaths.contains(assetPath)) {
      return;
    }
    _inFlightPaths.add(assetPath);
    _checkAssetExists(bundle, assetPath).then((exists) {
      if (!mounted || !identical(_bundle, bundle)) return;
      _inFlightPaths.remove(assetPath);
      setState(() {
        _assetAvailability[assetPath] = exists;
        if (exists) {
          _lastVerifiedImagePath = assetPath;
        }
      });
    });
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
    final bundle = _bundle ?? DefaultAssetBundle.of(context);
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

          if (imagePath.isNotEmpty &&
              !_assetAvailability.containsKey(imagePath) &&
              !_inFlightPaths.contains(imagePath)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _ensureProbed(bundle, imagePath);
              }
            });
          }

          final availability = imagePath.isEmpty
              ? false
              : _assetAvailability[imagePath];
          final isWaitingProbe = imagePath.isNotEmpty && availability == null;
          final activeImagePath = availability == true
              ? imagePath
              : (isWaitingProbe ? _lastVerifiedImagePath : null);
          if (availability == true && _lastVerifiedImagePath != imagePath) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _lastVerifiedImagePath = imagePath;
            });
          }
          final hasBackgroundImage = activeImagePath != null;
          // Hide LoginBranding while resolving a configured background so it
          // does not flash briefly before the background artwork appears.
          final isWaitingWithHiddenBranding =
              hideBrandingWhenActive && isWaitingProbe && !hasBackgroundImage;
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
                      alpha: design.isDark ? _darkCardAlpha : _lightCardAlpha,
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
                    activeImagePath,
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
      ),
    );
  }
}
