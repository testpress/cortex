import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../accessibility/app_semantics.dart';
import '../../data/services/sentry_service.dart';
import '../../design/design_config.dart';
import '../../design/design_provider.dart';
import '../../localization/l10n_helper.dart';
import '../../navigation/app_route.dart';
import '../app_loading_indicator.dart';
import '../app_toast.dart';

typedef CameraPermissionRequester = Future<bool> Function();
typedef AvailableCamerasLoader = Future<List<CameraDescription>> Function();
typedef CameraControllerFactory =
    CameraController Function(CameraDescription description);

/// Service that captures a still photo using an in-app camera viewfinder.
class AppInAppCamera {
  final CameraPermissionRequester _requestPermission;
  final AvailableCamerasLoader _loadCameras;
  final CameraControllerFactory _createController;

  /// Creates an [AppInAppCamera] with optional overrides for testing.
  AppInAppCamera({
    CameraPermissionRequester? requestPermission,
    AvailableCamerasLoader? loadCameras,
    CameraControllerFactory? createController,
  }) : _requestPermission = requestPermission ?? _defaultRequestPermission,
       _loadCameras = loadCameras ?? availableCameras,
       _createController = createController ?? _defaultCreateController;

  static Future<bool> _defaultRequestPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted || status.isLimited;
  }

  static CameraController _defaultCreateController(
    CameraDescription description,
  ) {
    return CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
  }

  /// Requests camera permission, opens [InAppCameraScreen], and returns the
  /// captured JPEG file path or `null` if cancelled, denied, or failed.
  Future<String?> capture(BuildContext context) async {
    try {
      final hasPermission = await _requestPermission();
      if (!context.mounted) return null;

      if (!hasPermission) {
        AppToast.show(
          context,
          message: L10n.of(context).inAppCameraPermissionDenied,
          isError: true,
        );
        return null;
      }

      return await Navigator.of(context, rootNavigator: true).push<String?>(
        AppRoute<String?>(
          page: InAppCameraScreen(
            loadCameras: _loadCameras,
            createController: _createController,
          ),
        ),
      );
    } catch (e, stackTrace) {
      await SentryService().captureException(
        e,
        stackTrace: stackTrace,
        tags: const {'component': 'app_in_app_camera'},
      );
      if (context.mounted) {
        AppToast.show(
          context,
          message: L10n.of(context).inAppCameraCaptureFailed,
          isError: true,
        );
      }
      return null;
    }
  }
}

/// Fullscreen dark camera viewfinder aligned with the legacy in-app camera.
class InAppCameraScreen extends StatefulWidget {
  final AvailableCamerasLoader loadCameras;
  final CameraControllerFactory createController;

  const InAppCameraScreen({
    super.key,
    required this.loadCameras,
    required this.createController,
  });

  @override
  State<InAppCameraScreen> createState() => _InAppCameraScreenState();
}

class _InAppCameraScreenState extends State<InAppCameraScreen>
    with WidgetsBindingObserver {
  // WCAG 2.5.5 minimum touch target matching legacy activity_in_app_camera.xml.
  static const double _closeButtonSize = 48.0;

  CameraController? _controller;
  bool _isInitializing = false;
  bool _isCapturing = false;
  bool _isDisposed = false;
  bool _isBackgrounded = false;
  bool _needsReinit = false;

  bool get _isReady =>
      _controller != null && _controller!.value.isInitialized && !_isDisposed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_initializeCamera());
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      unawaited(controller.dispose());
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      if (_isCapturing) return;
      _isBackgrounded = true;
      final controller = _controller;
      if (controller != null) {
        _controller = null;
        if (mounted) {
          setState(() {});
        }
        unawaited(controller.dispose());
      }
      return;
    }

    if (state == AppLifecycleState.resumed) {
      _isBackgrounded = false;
      final controller = _controller;
      if (controller == null || !controller.value.isInitialized) {
        if (_isInitializing) {
          _needsReinit = true;
        } else {
          unawaited(_initializeCamera());
        }
      }
    }
  }

  CameraDescription _selectCamera(List<CameraDescription> cameras) {
    return cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
  }

  Future<void> _initializeCamera() async {
    if (_isInitializing || _isDisposed || _isBackgrounded) return;
    _isInitializing = true;
    _needsReinit = false;

    CameraController? nextController;
    try {
      final cameras = await widget.loadCameras();
      if (_isDisposed || !mounted || _isBackgrounded) return;

      if (cameras.isEmpty) {
        _failAndClose();
        return;
      }

      nextController = widget.createController(_selectCamera(cameras));
      await nextController.initialize();
      if (_isDisposed || !mounted || _isBackgrounded) {
        await nextController.dispose();
        return;
      }

      final previous = _controller;
      setState(() => _controller = nextController);
      nextController = null;
      if (previous != null) {
        await previous.dispose();
      }
    } catch (e, stackTrace) {
      if (nextController != null) {
        await nextController.dispose();
      }
      await SentryService().captureException(
        e,
        stackTrace: stackTrace,
        tags: const {'component': 'app_in_app_camera'},
      );
      if (mounted && !_isDisposed && !_isBackgrounded) {
        _failAndClose();
      }
    } finally {
      _isInitializing = false;
      final controller = _controller;
      final shouldRestart =
          _needsReinit &&
          !_isDisposed &&
          mounted &&
          !_isBackgrounded &&
          (controller == null || !controller.value.isInitialized);
      _needsReinit = false;
      if (shouldRestart) {
        unawaited(_initializeCamera());
      }
    }
  }

  Future<void> _capturePhoto() async {
    if (_isCapturing || !_isReady) return;
    final controller = _controller;
    if (controller == null) return;

    setState(() => _isCapturing = true);
    try {
      final file = await controller.takePicture();
      if (!mounted || _isDisposed) return;
      Navigator.of(context).pop(file.path);
    } catch (e, stackTrace) {
      await SentryService().captureException(
        e,
        stackTrace: stackTrace,
        tags: const {'component': 'app_in_app_camera'},
      );
      if (mounted && !_isDisposed) {
        _failAndClose();
      }
    }
  }

  void _failAndClose() {
    AppToast.show(
      context,
      message: L10n.of(context).inAppCameraCaptureFailed,
      isError: true,
    );
    Navigator.of(context).pop();
  }

  void _close() {
    if (_isDisposed || !mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    // Keep a dark studio palette for the camera viewfinder even in light mode,
    // matching AppImageCropper and the legacy black viewfinder screen.
    final studioColors = design.isDark
        ? design.colors
        : DesignColors.dark(primary: design.colors.primary);

    return ColoredBox(
      color: studioColors.canvas,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_isReady)
            Center(child: CameraPreview(_controller!))
          else
            Center(child: AppLoadingIndicator(color: studioColors.textPrimary)),
          SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: design.spacing.md,
                  right: design.spacing.md,
                  child: AppSemantics.button(
                    label: l10n.inAppCameraCloseSemantic,
                    onTap: _close,
                    child: GestureDetector(
                      onTap: _close,
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      child: SizedBox(
                        width: _closeButtonSize,
                        height: _closeButtonSize,
                        child: Center(
                          child: Icon(
                            LucideIcons.x,
                            color: studioColors.textPrimary,
                            size: design.iconSize.lg,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: design.spacing.xxl,
                  child: Center(
                    child: _CameraShutterButton(
                      label: l10n.inAppCameraCaptureSemantic,
                      color: studioColors.textPrimary,
                      enabled: _isReady && !_isCapturing,
                      isCapturing: _isCapturing,
                      onTap: _capturePhoto,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraShutterButton extends StatelessWidget {
  // Legacy ic_shutter.xml / activity_in_app_camera.xml dimensions and stroke.
  static const double _size = 72;
  static const double _ringSize = 68;
  static const double _innerSize = 60;
  static const double _ringStrokeWidth = 2;
  static const double _capturingOpacity = 0.5;

  final String label;
  final Color color;
  final bool enabled;
  final bool isCapturing;
  final VoidCallback onTap;

  const _CameraShutterButton({
    required this.label,
    required this.color,
    required this.enabled,
    required this.isCapturing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppSemantics.button(
      label: label,
      enabled: enabled,
      onTap: enabled ? onTap : null,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        child: Opacity(
          opacity: isCapturing ? _capturingOpacity : 1.0,
          child: SizedBox(
            width: _size,
            height: _size,
            child: Center(
              child: Container(
                width: _ringSize,
                height: _ringSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: _ringStrokeWidth),
                ),
                child: Center(
                  child: Container(
                    width: _innerSize,
                    height: _innerSize,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
