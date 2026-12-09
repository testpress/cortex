import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../design/design_provider.dart';
import '../design/design_config.dart';
import '../accessibility/app_semantics.dart';
import '../motion/accessibility_motion.dart';
import 'app_text.dart';
import 'app_bottom_surface.dart';
import '../localization/l10n_helper.dart';
import '../accessibility/app_focusable.dart';

/// A premium, unified scaffold for lesson-like detail screens.
///
/// Provides a consistent header with actions and a sticky navigation footer
/// with "Next" and "Previous" capabilities. This ensures a seamless UX across
/// Videos, PDFs, HTML, and Exam content.
class LessonDetailShell extends StatelessWidget {
  const LessonDetailShell({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.isBookmarked = false,
    this.isDownloaded = false,
    this.isDownloading = false,
    this.showTitle = true,
    this.onBookmarkToggle,
    this.onMarkAsCompleted,
    this.onBack,
    this.onNext,
    this.onPrevious,
    this.onDownload,
    this.headerActions,
    this.bottomBar,
    this.progress,
    this.isCompleted = false,
    this.stickyFooter = true,
    this.backgroundColor,
  });

  /// The main title of the lesson.
  final String title;

  /// Whether to display the title and subtitle in the header.
  final bool showTitle;

  /// Optional subtitle (e.g. "Chapter 1 • Lesson 4").
  final String? subtitle;

  /// The specific content viewer (Video, PDF, Test, etc.).
  final Widget child;

  /// Whether the current lesson is bookmarked.
  final bool isBookmarked;

  /// Whether the current lesson content is already downloaded.
  final bool isDownloaded;

  /// Whether the lesson content is currently being downloaded.
  final bool isDownloading;

  /// Whether the current lesson is marked as completed.
  final bool isCompleted;

  /// Callback to toggle the bookmark state.
  final VoidCallback? onBookmarkToggle;

  /// Callback to mark the lesson as completed.
  final VoidCallback? onMarkAsCompleted;

  /// Callback for the back button.
  final VoidCallback? onBack;

  /// Callback for the "Next" action.
  final VoidCallback? onNext;

  /// Callback for the "Previous" action.
  final VoidCallback? onPrevious;

  /// Optional callback for content download.
  final VoidCallback? onDownload;

  /// Optional list of extra actions for the header.
  final List<Widget>? headerActions;

  /// Optional custom bottom bar (replaces the default navigation footer).
  final Widget? bottomBar;

  /// Optional progress value (0.0 to 1.0) for the top progress bar.
  final double? progress;

  /// Whether the footer should be fixed at the bottom.
  final bool stickyFooter;

  /// Optional background color override (defaults to design.colors.surface).
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    return Container(
      color: backgroundColor ?? design.colors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, design),
          if (progress != null) _buildProgressBar(design, progress!),

          Expanded(child: child),
          if (stickyFooter) _buildFooter(context),
        ],
      ),
    );
  }

  /// Exposed for children to use if [stickyFooter] is false.
  Widget buildFooter(BuildContext context) {
    return buildStaticFooter(context, onNext: onNext, onPrevious: onPrevious);
  }

  /// Static helper to build the navigation footer anywhere.
  ///
  /// Wrapped in [SafeArea] (top disabled) so the footer clears the system
  /// navigation bar on Android 15 edge-to-edge and iOS home-indicator devices.
  static Widget buildStaticFooter(
    BuildContext context, {
    VoidCallback? onNext,
    VoidCallback? onPrevious,
  }) {
    if (onNext == null && onPrevious == null) return const SizedBox.shrink();
    final l10n = L10n.of(context);
    final design = Design.of(context);

    return AppBottomSurface.footer(
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          design.spacing.md,
          design.spacing.md,
          design.spacing.md,
          0,
        ),
        child: onPrevious == null && onNext != null
            ? _buildNavButton(
                context,
                label: l10n.videoLessonContinueNext,
                icon: LucideIcons.chevronRight,
                onTap: onNext,
                isBack: false,
                fullWidth: true,
              )
            : Row(
                children: [
                  if (onPrevious != null) ...[
                    Expanded(
                      child: _buildNavButton(
                        context,
                        label: l10n.navigationPrevious,
                        icon: LucideIcons.chevronLeft,
                        onTap: onPrevious,
                        isBack: true,
                        fullWidth: true,
                      ),
                    ),
                    if (onNext != null) SizedBox(width: design.spacing.md),
                  ],
                  if (onNext != null)
                    Expanded(
                      child: _buildNavButton(
                        context,
                        label: l10n.navigationNext,
                        icon: LucideIcons.chevronRight,
                        onTap: onNext,
                        isBack: false,
                        fullWidth: true,
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  static Widget _buildNavButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback? onTap,
    bool isBack = false,
    bool fullWidth = false,
  }) {
    final design = Design.of(context);
    final isDisabled = onTap == null;
    final bgColor = isDisabled
        ? design.colors.surfaceVariant
        : (isBack ? design.colors.surfaceVariant : design.colors.textPrimary);
    final textColor = isDisabled
        ? design.colors.border
        : (isBack ? design.colors.textPrimary : design.colors.textInverse);
    final borderColor = isDisabled
        ? design.colors.border.withValues(alpha: 0.5)
        : (isBack ? const Color(0x00000000) : design.colors.textPrimary);

    return AppFocusable(
      onTap: isDisabled ? null : onTap,
      borderRadius: BorderRadius.circular(design.radius.md),
      child: Container(
        width: fullWidth ? double.infinity : null,
        padding: EdgeInsets.symmetric(
          horizontal: design.spacing.md,
          vertical: design.spacing.sm,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(design.radius.md),
          border: Border.all(color: borderColor, width: 1.0),
        ),
        child: Row(
          mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isBack) ...[
              Icon(icon, color: textColor, size: 18),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: AppText.body(
                label,
                color: textColor,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            if (!isBack) ...[
              const SizedBox(width: 8),
              Icon(icon, color: textColor, size: 18),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, DesignConfig design) {
    final topInset = MediaQuery.paddingOf(context).top;
    final l10n = L10n.of(context);
    final actions = [
      if (onMarkAsCompleted != null)
        _LessonHeaderAction(
          icon: LucideIcons.check,
          label: isCompleted ? l10n.statusCompleted : l10n.lessonMarkCompleted,
          onTap: onMarkAsCompleted,
          showLabel: true,
          color: isCompleted ? design.colors.success : null,
        ),
      if (onBookmarkToggle != null)
        _LessonHeaderAction(
          icon: isBookmarked ? LucideIcons.bookmarkOff : LucideIcons.bookmark,
          label: isBookmarked
              ? l10n.lessonBookmarkRemove
              : l10n.lessonBookmarkAdd,
          onTap: onBookmarkToggle,
          color: isBookmarked ? design.colors.primary : null,
        ),
      if (isDownloaded)
        _LessonHeaderAction(
          icon: LucideIcons.circleCheck,
          label: l10n.downloadedStatus,
          color: design.colors.success,
        )
      else if (isDownloading)
        _LessonHeaderAction(
          icon: LucideIcons.download,
          label: l10n.labelDownloading,
        )
      else if (onDownload != null)
        _LessonHeaderAction(
          icon: LucideIcons.download,
          label: l10n.lessonDownload,
          onTap: onDownload,
        ),
    ];
    final extraActions = headerActions ?? const <Widget>[];
    final actionCount = actions.length + extraActions.length;
    final back = onBack;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: design.colors.card,
        border: Border(
          bottom: BorderSide(color: design.colors.divider, width: 1),
        ),
      ),
      padding: EdgeInsetsDirectional.only(
        start: design.spacing.md,
        top: topInset + design.spacing.xs,
        end: actionCount > 1 ? design.spacing.sm : design.spacing.md,
        bottom: design.spacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: back == null
                      ? const SizedBox(height: 20)
                      : _LessonHeaderAction(
                          icon: LucideIcons.chevronLeft,
                          label: l10n.curriculumBackButton,
                          onTap: back,
                          showLabel: true,
                        ),
                ),
              ),
              if (actionCount == 1)
                Flexible(
                  flex: 2,
                  child: actions.isEmpty ? extraActions.single : actions.single,
                ),
              if (actionCount > 1)
                Builder(
                  builder: (buttonContext) => _LessonHeaderAction(
                    icon: LucideIcons.moreVertical,
                    label: l10n.lessonMoreActions,
                    onTap: () => _showActionsMenu(
                      buttonContext,
                      design,
                      actions,
                      extraActions,
                    ),
                  ),
                ),
            ],
          ),
          if (showTitle) ...[
            SizedBox(height: design.spacing.xs),
            AppText.headline(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (subtitle != null) ...[
              SizedBox(height: design.spacing.xs),
              AppText.cardCaption(subtitle!),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _showActionsMenu(
    BuildContext context,
    DesignConfig design,
    List<_LessonHeaderAction> actions,
    List<Widget> extraActions,
  ) async {
    final navigator = Navigator.of(context);
    final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
    final button = context.findRenderObject()! as RenderBox;
    final bottom = button
        .localToGlobal(Offset(0, button.size.height), ancestor: overlay)
        .dy;
    final l10n = L10n.of(context);

    final selected = await showGeneralDialog<VoidCallback>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: true,
      barrierLabel: l10n.labelClose,
      barrierColor: design.colors.transparent,
      transitionDuration: MotionPreferences.duration(
        context,
        design.motion.fast,
      ),
      pageBuilder: (menuContext, animation, secondaryAnimation) {
        return DesignProvider(
          config: design,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                top: bottom + design.spacing.xs,
                start: design.spacing.md,
                end: design.spacing.sm,
                bottom: design.spacing.md,
              ),
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: design.colors.card,
                      borderRadius: BorderRadius.circular(design.radius.md),
                      border: Border.all(color: design.colors.border),
                      boxShadow: design.shadows.floating,
                    ),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(design.spacing.xs),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final action in actions)
                            _LessonHeaderAction(
                              icon: action.icon,
                              label: action.label,
                              color: action.color,
                              showLabel: true,
                              inMenu: true,
                              onTap: action.onTap == null
                                  ? null
                                  : () => Navigator.of(
                                      menuContext,
                                    ).pop(action.onTap),
                            ),
                          ...extraActions,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    if (context.mounted) selected?.call();
  }

  Widget _buildProgressBar(DesignConfig design, double value) {
    return AppSemantics.progressValue(
      value: value,
      label: 'Lesson progress',
      child: Container(
        width: double.infinity,
        height: 3,
        color: design.colors.divider.withValues(alpha: 0.1),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.005, 1.0),
          child: Container(height: 3, color: design.colors.primary),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final customFooter = bottomBar;
    if (customFooter != null) {
      return AppBottomSurface.footer(child: customFooter);
    }
    return buildStaticFooter(context, onNext: onNext, onPrevious: onPrevious);
  }
}

class _LessonHeaderAction extends StatelessWidget {
  const _LessonHeaderAction({
    required this.icon,
    required this.label,
    this.onTap,
    this.color,
    this.showLabel = false,
    this.inMenu = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final bool showLabel;
  final bool inMenu;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final foreground =
        color ??
        (onTap == null
            ? design.colors.textSecondary
            : design.colors.textPrimary);
    final content = showLabel
        ? Padding(
            padding: EdgeInsets.symmetric(
              horizontal: inMenu ? design.spacing.sm : 0,
              vertical: design.spacing.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: design.iconSize.md, color: foreground),
                SizedBox(width: design.spacing.xs),
                Flexible(
                  child: AppText.label(
                    label,
                    color: foreground,
                    maxLines: inMenu ? null : 1,
                    overflow: inMenu ? null : TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )
        : Center(
            widthFactor: 1,
            child: Icon(icon, size: design.iconSize.md, color: foreground),
          );
    final target = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: Align(
        alignment: showLabel
            ? AlignmentDirectional.centerStart
            : Alignment.center,
        widthFactor: 1,
        heightFactor: 1,
        child: ExcludeSemantics(child: content),
      ),
    );
    return AppSemantics.button(
      label: label,
      enabled: onTap != null,
      onTap: onTap,
      child: onTap == null
          ? target
          : AppFocusable(
              onTap: onTap,
              borderRadius: BorderRadius.circular(design.radius.md),
              child: target,
            ),
    );
  }
}
