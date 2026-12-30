import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../design/design_provider.dart';
import '../accessibility/app_semantics.dart';
import '../accessibility/app_focusable.dart';
import '../localization/l10n_helper.dart';
import 'app_text.dart';
import 'app_header.dart';
import 'app_back_button.dart';

class AppDrawerItem {
  final IconData icon;
  final String label;
  final VoidCallback action;
  final bool isRed;
  final bool disabled;
  final bool isMuted;
  final bool keepMenuOpen;

  const AppDrawerItem({
    required this.icon,
    required this.label,
    required this.action,
    this.isRed = false,
    this.disabled = false,
    this.isMuted = false,
    this.keepMenuOpen = false,
  });
}

class AppDrawerSection {
  final List<AppDrawerItem> items;
  const AppDrawerSection({required this.items});
}

class AppDrawer extends StatefulWidget {
  const AppDrawer({
    super.key,
    required this.isOpen,
    required this.onClose,
    required this.sections,
    this.title = 'Menu',
    this.fullPage = false,
    this.slideFromRight = false,
    this.edgeOverlayBuilder,
    this.footer,
  });

  final bool isOpen;
  final VoidCallback onClose;
  final List<AppDrawerSection> sections;
  final String title;
  final bool fullPage;
  final bool slideFromRight;

  /// Optional non-interactive seasonal overlay rendered over the drawer panel.
  final WidgetBuilder? edgeOverlayBuilder;

  /// Optional footer widget rendered below all drawer sections.
  final Widget? footer;

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer>
    with SingleTickerProviderStateMixin {
  static const double _maxWidthFactor = 0.85;

  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation =
        Tween<Offset>(
          begin: Offset(widget.slideFromRight ? 1.0 : -1.0, 0.0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
        );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.linear);

    if (widget.isOpen) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(AppDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen != oldWidget.isOpen) {
      if (widget.isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }

    if (widget.slideFromRight != oldWidget.slideFromRight) {
      _slideAnimation =
          Tween<Offset>(
            begin: Offset(widget.slideFromRight ? 1.0 : -1.0, 0.0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
          );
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

          return LayoutBuilder(
            builder: (context, constraints) {
              final availableWidth = constraints.hasBoundedWidth
                  ? constraints.maxWidth
                  : MediaQuery.sizeOf(context).width;
              final maxDrawerWidth = availableWidth * _maxWidthFactor;
              final drawerWidth = design.layout.drawerWidth > maxDrawerWidth
                  ? maxDrawerWidth
                  : design.layout.drawerWidth;

              return Stack(
                children: [
                  // Backdrop (only if not fullPage)
                  if (!widget.fullPage)
                    GestureDetector(
                      onTap: widget.onClose,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Container(color: design.colors.overlay),
                      ),
                    ),
                  // Drawer Container
                  Align(
                    alignment: widget.slideFromRight
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Container(
                        width: widget.fullPage ? double.infinity : drawerWidth,
                        decoration: BoxDecoration(
                          color: design.colors.surface,
                          boxShadow: widget.fullPage
                              ? null
                              : [
                                  BoxShadow(
                                    color: design.colors.shadow,
                                    blurRadius: 16,
                                    offset: Offset(
                                      widget.slideFromRight ? -8 : 8,
                                      0,
                                    ),
                                  ),
                                ],
                          border: widget.fullPage
                              ? null
                              : Border(
                                  left: widget.slideFromRight
                                      ? BorderSide(
                                          color: design.colors.border,
                                          width: design.isDark ? 0 : 1,
                                        )
                                      : BorderSide.none,
                                  right: !widget.slideFromRight
                                      ? BorderSide(
                                          color: design.colors.border,
                                          width: design.isDark ? 0 : 1,
                                        )
                                      : BorderSide.none,
                                ),
                        ),
                        child: Builder(
                          builder: (context) {
                            final content = SafeArea(
                              child: Column(
                                children: [
                                  // Header
                                  _buildHeader(context),
                                  // Scrollable content
                                  Expanded(
                                    child: ListView.separated(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      itemCount:
                                          widget.sections.length +
                                          (widget.footer != null ? 1 : 0),
                                      separatorBuilder: (context, index) {
                                        if (index >=
                                            widget.sections.length - 1) {
                                          return const SizedBox(height: 8);
                                        }
                                        return Container(
                                          height: 1,
                                          margin: const EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                          color: design.colors.border,
                                        );
                                      },
                                      itemBuilder: (context, index) {
                                        if (index >= widget.sections.length) {
                                          return widget.footer!;
                                        }
                                        return _buildSection(
                                          context,
                                          widget.sections[index],
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            );
                            final overlayBuilder = widget.edgeOverlayBuilder;
                            if (overlayBuilder == null) return content;

                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                content,
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: ExcludeSemantics(
                                      child: overlayBuilder(context),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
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

  Widget _buildHeader(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final isRight = widget.slideFromRight;

    return AppHeader(
      title: widget.title,
      backgroundColor: design.colors.surface,
      leading: (widget.fullPage && !isRight)
          ? AppBackButton(onTap: widget.onClose)
          : null,
      actions: [
        if (widget.fullPage && isRight)
          AppSemantics.button(
            label: l10n.commonBackSemantic,
            onTap: widget.onClose,
            child: AppFocusable(
              onTap: widget.onClose,
              padding: const EdgeInsets.all(13),
              child: Padding(
                padding: const EdgeInsets.only(top: 2), // Optical alignment
                child: Icon(
                  LucideIcons.arrowRight,
                  size: 22,
                  color: design.colors.textPrimary,
                ),
              ),
            ),
          )
        else if (!widget.fullPage)
          AppSemantics.button(
            label: l10n.labelClose,
            onTap: widget.onClose,
            child: AppFocusable(
              onTap: widget.onClose,
              padding: const EdgeInsets.all(13),
              child: Padding(
                padding: const EdgeInsets.only(top: 2), // Optical alignment
                child: Icon(
                  LucideIcons.x,
                  size: 22,
                  color: design.colors.textSecondary,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSection(BuildContext context, AppDrawerSection section) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: section.items
            .map((item) => _buildItem(context, item))
            .toList(),
      ),
    );
  }

  Widget _buildItem(BuildContext context, AppDrawerItem item) {
    final design = Design.of(context);
    final isSubtle = item.disabled || item.isMuted;
    final iconColor = isSubtle
        ? design.colors.textTertiary
        : item.isRed
        ? design.colors.error
        : design.colors.textSecondary;
    final textColor = isSubtle
        ? design.colors.textTertiary
        : item.isRed
        ? design.colors.error
        : design.colors.textPrimary;

    return Semantics(
      button: true,
      label: item.label,
      enabled: !item.disabled,
      child: GestureDetector(
        onTap: item.disabled
            ? null
            : () {
                item.action();
                if (!item.keepMenuOpen) widget.onClose();
              },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
          child: Row(
            children: [
              Icon(item.icon, size: 20, color: iconColor),
              const SizedBox(width: 12),
              Expanded(child: AppText.body(item.label, color: textColor)),
            ],
          ),
        ),
      ),
    );
  }
}
