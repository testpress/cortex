import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../data/providers/user_provider.dart';
import '../data/services/read_only_pdf_cache_service.dart';
import '../data/services/sentry_service.dart';
import '../design/design_provider.dart';
import '../localization/l10n_helper.dart';
import '../motion/accessibility_motion.dart';
import '../network/network_utils.dart';
import 'app_error_view.dart';
import 'app_text.dart';
import 'pdf_password_dialog.dart';
import 'watermark_overlay.dart';

class AppPdfViewer extends ConsumerStatefulWidget {
  final String? url;
  final File? file;
  final String? readOnlyLessonId;
  final ValueChanged<double>? onProgressChanged;
  @visibleForTesting
  final Widget Function(Uint8List bytes)? readOnlyViewerBuilder;

  const AppPdfViewer.network({
    super.key,
    required String this.url,
    this.onProgressChanged,
  }) : file = null,
       readOnlyLessonId = null,
       readOnlyViewerBuilder = null;

  const AppPdfViewer.file({
    super.key,
    required File this.file,
    this.onProgressChanged,
  }) : url = null,
       readOnlyLessonId = null,
       readOnlyViewerBuilder = null;

  /// Loads a Read-Only Mode PDF via [ReadOnlyPdfCacheService] so previously
  /// viewed lessons remain readable offline inside app-private storage.
  const AppPdfViewer.readOnly({
    super.key,
    required String this.url,
    required String this.readOnlyLessonId,
    this.onProgressChanged,
    @visibleForTesting this.readOnlyViewerBuilder,
  }) : file = null;

  @visibleForTesting
  static bool isSameResource(AppPdfViewer oldW, AppPdfViewer newW) {
    if (oldW.file?.path != newW.file?.path) return false;
    if (oldW.readOnlyLessonId != newW.readOnlyLessonId) return false;
    if (oldW.url == newW.url) return true;
    if (oldW.url == null || newW.url == null) return false;

    // Compare URLs ignoring query params (which change on refreshed pre-signed CloudFront tokens)
    final uriOld = Uri.tryParse(oldW.url!);
    final uriNew = Uri.tryParse(newW.url!);
    if (uriOld != null && uriNew != null) {
      return uriOld.scheme == uriNew.scheme &&
          uriOld.host == uriNew.host &&
          uriOld.path == uriNew.path;
    }
    return false;
  }

  @override
  ConsumerState<AppPdfViewer> createState() => _AppPdfViewerState();
}

class _AppPdfViewerState extends ConsumerState<AppPdfViewer>
    with AutomaticKeepAliveClientMixin {
  late PdfViewerController _controller;

  String? _error;
  bool _isLoading = true;
  bool _isVisible = false;
  String _watermarkText = '';
  Uint8List? _memoryBytes;
  Widget? _pdfViewerWidget;

  int _requestId = 0;
  double _lastProgress = -1;
  int _pageCount = 1;
  int _passwordAttempts = 0;
  bool _isPasswordError = false;

  @override
  bool get wantKeepAlive => true;

  // ---------------- INIT ----------------

  @override
  void initState() {
    super.initState();
    _initController();
    _load();
  }

  void _initController() {
    _controller = PdfViewerController();
    _controller.addListener(_trackProgress);
  }

  @override
  void didUpdateWidget(covariant AppPdfViewer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!AppPdfViewer.isSameResource(oldWidget, widget)) {
      _resetViewer();
      _load();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_trackProgress);
    _clearMemoryBytes();
    super.dispose();
  }

  // ---------------- LOAD FLOW ----------------

  Future<void> _load() async {
    final id = ++_requestId;
    _prepareState();

    final sentry = ref.read(sentryServiceProvider);
    try {
      unawaited(_fetchWatermark(id));

      if (widget.readOnlyLessonId != null &&
          widget.url != null &&
          widget.url!.isNotEmpty) {
        final cacheService = ref.read(readOnlyPdfCacheServiceProvider);
        _memoryBytes = await cacheService.getOrFetchPdfBytes(
          lessonId: widget.readOnlyLessonId!,
          url: widget.url!,
        );
      } else if (widget.url != null && widget.url!.isNotEmpty) {
        final isConnected = await hasInternetConnection();
        if (!isConnected) {
          throw const ApiException(
            'No Internet Connection',
            type: ApiErrorType.noInternet,
          );
        }
      } else if (widget.file != null) {
        final file = widget.file!;
        final exists = await file.exists();
        final len = exists ? await file.length() : 0;
        if (!exists || len == 0) {
          throw FileSystemException('PDF file is missing or empty', file.path);
        }
      }

      if (!_isValidRequest(id)) return;

      _setupViewer(id);
    } catch (e, st) {
      if (e is! ApiException && e is! PdfPasswordException) {
        sentry.captureException(e, stackTrace: st);
      }
      if (!_isValidRequest(id)) return;

      _handleError(id, e);
    }
  }

  Future<void> _fetchWatermark(int id) async {
    final sentry = ref.read(sentryServiceProvider);
    try {
      final currentUser = await ref.read(userProvider.future);
      if (!_isValidRequest(id)) return;

      setState(() {
        _watermarkText = currentUser?.username ?? '';
      });
    } catch (e, st) {
      sentry.captureException(e, stackTrace: st);
    }
  }

  bool _isOffline = false;

  void _prepareState() {
    setState(() {
      _isLoading = true;
      _error = null;
      _isOffline = false;
      _isPasswordError = false;
      _isVisible = false;
      _watermarkText = '';
      _lastProgress = -1;
      _pageCount = 1;
      _passwordAttempts = 0;
      _clearMemoryBytes();
      _pdfViewerWidget = null;
    });
  }

  void _setupViewer(int id) {
    final design = Design.of(context);
    final params = PdfViewerParams(
      backgroundColor: design.colors.surface,
      limitRenderingCache: true,
      verticalCacheExtent: 0.5,
      horizontalCacheExtent: 0.5,
      maxImageBytesCachedOnMemory: 48 * 1024 * 1024,
      onePassRenderingSizeThreshold: 1500,
      behaviorControlParams: const PdfViewerBehaviorControlParams(
        trailingPageLoadingDelay: Duration(milliseconds: 250),
        pageImageCachingDelay: Duration(milliseconds: 200),
        partialImageLoadingDelay: Duration(milliseconds: 150),
      ),
      onViewerReady: (document, controller) {
        _onViewerReady(id, document);
      },
      onDocumentLoadFinished: (documentRef, loadSucceeded) {
        if (!loadSucceeded && _isValidRequest(id)) {
          _handleError(id, const ApiException('Failed to load PDF document'));
        }
      },
      errorBannerBuilder: (context, error, stackTrace, documentRef) {
        if (_isValidRequest(id)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _handleError(id, error);
          });
        }
        return const SizedBox.shrink();
      },
      viewerOverlayBuilder: (context, size, handleLinkTap) => [
        PdfViewerScrollThumb(
          controller: _controller,
          orientation: ScrollbarOrientation.right,
          thumbSize: const Size(68, 48),
          margin: 8,
          thumbBuilder: (context, thumbSize, pageNumber, controller) {
            if (pageNumber == null) return const SizedBox.shrink();
            final count = controller.isReady
                ? controller.pageCount
                : _pageCount;
            return Semantics(
              label: 'Page $pageNumber of $count',
              value: '$pageNumber of $count',
              slider: true,
              child: PdfScrollThumbPill(
                pageNumber: pageNumber,
                pageCount: count,
              ),
            );
          },
        ),
      ],
      pageOverlaysBuilder: (context, pageRect, page) {
        if (_watermarkText.isEmpty) return const [];
        return [
          WatermarkOverlay(
            text: _watermarkText,
            color: design.colors.onSurface.withValues(alpha: 0.15),
          ),
        ];
      },
    );

    setState(() {
      if (_memoryBytes != null) {
        _pdfViewerWidget = widget.readOnlyViewerBuilder != null
            ? widget.readOnlyViewerBuilder!(_memoryBytes!)
            : PdfViewer.data(
                _memoryBytes!,
                sourceName: 'readonly_${widget.readOnlyLessonId ?? 'pdf'}',
                controller: _controller,
                params: params,
                passwordProvider: _passwordProvider,
              );
      } else if (widget.url != null && widget.url!.isNotEmpty) {
        _pdfViewerWidget = PdfViewer.uri(
          Uri.parse(widget.url!),
          preferRangeAccess: true,
          controller: _controller,
          params: params,
          passwordProvider: _passwordProvider,
        );
      } else if (widget.file != null) {
        _pdfViewerWidget = PdfViewer.file(
          widget.file!.path,
          controller: _controller,
          params: params,
          passwordProvider: _passwordProvider,
        );
      }
    });
  }

  Future<String?> _passwordProvider() async {
    if (!mounted) return null;
    final isRetry = _passwordAttempts > 0;
    _passwordAttempts++;
    return await showPdfPasswordDialog(context, isRetry: isRetry);
  }

  Future<void> _handleError(int id, Object error) async {
    final isConnected = await hasInternetConnection();
    if (!_isValidRequest(id)) return;

    final isPassword = error is PdfPasswordException;

    setState(() {
      _isOffline =
          !isConnected ||
          (error is ApiException && error.type == ApiErrorType.noInternet);
      _isPasswordError = isPassword;
      _error = error.toString();
      _isLoading = false;
      _clearMemoryBytes();
      _pdfViewerWidget = null;
    });
  }

  bool _isValidRequest(int id) {
    return mounted && id == _requestId;
  }

  Widget _buildViewer() {
    final viewer = _pdfViewerWidget ?? const SizedBox.shrink();

    return Stack(
      children: [
        AnimatedOpacity(
          opacity: _isVisible ? 1 : 0,
          duration: MotionPreferences.duration(
            context,
            Design.of(context).motion.normal,
          ),
          child: viewer,
        ),
        if (!_isVisible) const AppPdfSkeleton(),
      ],
    );
  }

  Widget _buildError() {
    final l10n = L10n.of(context);
    final String title;
    final String message;

    if (_isOffline) {
      title = l10n.errorNoInternetTitle;
      message = l10n.errorGenericMessage;
    } else if (_isPasswordError) {
      title = l10n.pdfPasswordProtectedTitle;
      message = l10n.pdfPasswordRequiredMessage;
    } else {
      title = l10n.errorGenericTitle;
      message = l10n.errorGenericMessage;
    }

    return Center(
      child: AppErrorView(
        title: title,
        message: message,
        onRetry: () {
          _resetViewer();
          _load();
        },
      ),
    );
  }

  // ---------------- BUILD ----------------

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_isLoading && _pdfViewerWidget == null) {
      return const AppPdfSkeleton();
    }
    if (_error != null) {
      return _buildError();
    }

    return _buildViewer();
  }

  // ---------------- EVENTS ----------------

  void _onViewerReady(int id, PdfDocument document) {
    if (!_isValidRequest(id)) return;
    _pageCount = document.pages.length;
    _passwordAttempts = 0;

    if (mounted) {
      setState(() {
        _isVisible = true;
        _isLoading = false;
      });
    }
  }

  void _trackProgress() {
    if (_pageCount > 0 && _controller.isReady) {
      final pageNumber = _controller.pageNumber ?? 1;
      final progress = (pageNumber / _pageCount).clamp(0.0, 1.0);

      if ((progress - _lastProgress).abs() > 0.001) {
        _lastProgress = progress;
        widget.onProgressChanged?.call(progress);
      }
    }
  }

  // ---------------- HELPERS ----------------

  void _clearMemoryBytes() {
    _memoryBytes = null;
  }

  void _resetViewer() {
    _controller.removeListener(_trackProgress);
    _clearMemoryBytes();
    _passwordAttempts = 0;
    _initController();
  }
}

/// The pill widget shown inside the PDF scroll thumb.
///
/// Displays the current page number and total page count in a floating
/// rounded label, independently of [PdfViewerScrollThumb] and [AppPdfViewer].
@visibleForTesting
class PdfScrollThumbPill extends StatelessWidget {
  final int pageNumber;
  final int pageCount;

  const PdfScrollThumbPill({
    super.key,
    required this.pageNumber,
    required this.pageCount,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Align(
      alignment: Alignment.centerRight,
      child: OverflowBox(
        alignment: Alignment.centerRight,
        maxWidth: double.infinity,
        child: IntrinsicWidth(
          child: Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: design.colors.surfaceVariant.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: design.colors.border),
              boxShadow: design.shadows.floating,
            ),
            child: Center(
              child: AppText.caption(
                '$pageNumber / $pageCount',
                color: design.colors.onSurface,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Placeholder for a document while its pages are loading.
class AppPdfSkeleton extends StatelessWidget {
  const AppPdfSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Container(
      color: design.colors.surface,
      child: SkeletonizerConfig(
        data: SkeletonizerConfigData(
          effect: ShimmerEffect(
            baseColor: design.colors.skeleton,
            highlightColor: design.colors.onSkeleton,
          ),
        ),
        child: Skeletonizer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Bone.icon(), Bone.text(words: 3), Bone.icon()],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: const Bone(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
