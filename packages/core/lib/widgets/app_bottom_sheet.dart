import 'package:flutter/widgets.dart';
import '../design/design_provider.dart';
import '../shell/tab_bar_inset.dart';

/// A platform-neutral bottom sheet widget for the Cortex design system.
///
/// This provides a consistent bottom sheet experience without Material dependencies.
class AppBottomSheet extends StatefulWidget {
  const AppBottomSheet({
    super.key,
    required this.isOpen,
    required this.onClose,
    this.onAnimationComplete,
    this.animationDuration = const Duration(milliseconds: 300),
    required this.child,
  });

  final bool isOpen;
  final VoidCallback onClose;
  final VoidCallback? onAnimationComplete;
  final Duration animationDuration;
  final Widget child;

  @override
  State<AppBottomSheet> createState() => _AppBottomSheetState();
}

class _AppBottomSheetState extends State<AppBottomSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && !widget.isOpen) {
        widget.onAnimationComplete?.call();
      }
    });
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0.0, 1.0), end: Offset.zero).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
        );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.linear);

    if (widget.isOpen) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(AppBottomSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.animationDuration;
    if (widget.isOpen != oldWidget.isOpen) {
      if (widget.isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    return PopScope(
      canPop: !widget.isOpen,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (widget.isOpen) {
          widget.onClose();
        }
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          if (_controller.isDismissed && !widget.isOpen) {
            return const SizedBox.shrink();
          }

          return Stack(
            children: [
              // Backdrop
              GestureDetector(
                onTap: widget.onClose,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(color: design.colors.overlay),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onVerticalDragUpdate: (details) {
                        // Fluidly move the sheet with the drag
                        final screenHeight = MediaQuery.of(context).size.height;
                        if (screenHeight > 0) {
                          _controller.value =
                              (_controller.value -
                                      details.delta.dy / (screenHeight * 0.5))
                                  .clamp(0.0, 1.0);
                        }
                      },
                      onVerticalDragEnd: (details) {
                        final velocity = details.primaryVelocity ?? 0;
                        // Close if dragged down sufficiently or swiped down fast
                        if (_controller.value < 0.7 || velocity > 300) {
                          widget.onClose();
                        } else {
                          // Snap back to full open state
                          _controller.forward();
                        }
                      },
                      child: TabBarInset.restoreSystemInset(
                        context,
                        widget.child,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
