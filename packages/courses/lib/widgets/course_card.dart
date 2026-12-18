import 'package:cached_network_image/cached_network_image.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Course card widget displaying course information and progress.
///
/// Refined to match the reference design with icon box and side-by-side progress.
class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.course,
    this.onTap,
    this.isSkeleton = false,
  });

  final CourseDto course;
  final VoidCallback? onTap;
  final bool isSkeleton;

  bool get _isMobileAllowed {
    if (course.allowedDevices.isEmpty) return true;
    return course.allowedDevices.any((d) => d.toLowerCase().contains('mobile'));
  }

  String get _allowedDevicesTitle {
    if (course.allowedDevices.isEmpty) return 'Available only on the web.';
    return 'Available only on the ${course.allowedDevices.join(' and ')}.';
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final iconContainerSize = design.spacing.xxxl;
    final fallbackIconSize = design.iconSize.xl;
    final iconBorderRadius = BorderRadius.circular(design.radius.lg);
    final hasImage = course.image != null && course.image!.isNotEmpty;
    final shortcutColors = design.shortcutPalette.atIndex(1);

    final fallbackIcon = Icon(
      LucideIcons.bookOpen,
      color: shortcutColors.foreground,
      size: fallbackIconSize,
    );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Skeleton.replace(
              width: iconContainerSize,
              height: iconContainerSize,
              replacement: Bone.square(
                size: iconContainerSize,
                borderRadius: iconBorderRadius,
              ),
              child: Container(
                width: iconContainerSize,
                height: iconContainerSize,
                decoration: BoxDecoration(
                  color: hasImage ? null : shortcutColors.background,
                  borderRadius: iconBorderRadius,
                ),
                child: ClipRRect(
                  borderRadius: iconBorderRadius,
                  child: hasImage
                      ? CachedNetworkImage(
                          imageUrl: course.image!,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) => fallbackIcon,
                        )
                      : fallbackIcon,
                ),
              ),
            ),
            SizedBox(width: design.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppText.cardTitle(
                          course.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        _isMobileAllowed
                            ? LucideIcons.chevronRight
                            : LucideIcons.lock,
                        color: design.colors.textSecondary.withValues(
                          alpha: 0.3,
                        ),
                        size: 20,
                      ),
                    ],
                  ),
                  SizedBox(height: design.spacing.xs),
                  AppText.caption(
                    '${L10n.of(context).curriculumChaptersCount(course.chapterCount)} · ${L10n.of(context).courseContentsCount(course.totalContents)}',
                    color: design.colors.textSecondary,
                  ),
                  if (course.requiresExternalRegistration) ...[
                    SizedBox(height: design.spacing.md),
                    AppSemantics.button(
                      label: '${course.enrollmentTitle}, ${course.title}',
                      onTap: onTap,
                      child: ExcludeSemantics(
                        child: AppButton(
                          label: course.enrollmentTitle,
                          variant: AppButtonVariant.secondary,
                          padding: EdgeInsets.symmetric(
                            horizontal: design.spacing.md,
                          ),
                          onPressed: onTap,
                        ),
                      ),
                    ),
                  ] else if (_isMobileAllowed) ...[
                    SizedBox(height: design.spacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: design.spacing.sm,
                        runSpacing: design.spacing.xs,
                        children: [
                          _ProgressStat(
                            value:
                                '${course.completedLessons ?? 0}/${course.totalContents}',
                            label: L10n.of(context).labelLessonsPlural,
                          ),
                          _ProgressStat(
                            value: course.formattedProgress,
                            label: L10n.of(context).labelCompleted,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: design.spacing.sm),
                    Semantics(
                      label: 'Course progress',
                      value: course.formattedProgress,
                      child: _ProgressBar(
                        progress:
                            ((course.progress ?? 0.0) / 100.0).clamp(0.0, 1.0),
                        color: design.colors.success,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (!_isMobileAllowed) ...[
          _buildRestrictedWarning(design),
        ],
      ],
    );

    final card = AppCard(
      showShadow: true,
      padding: EdgeInsets.all(design.spacing.md),
      child: Skeletonizer(
        enabled: isSkeleton,
        ignoreContainers: true,
        effect: ShimmerEffect(
          baseColor: design.colors.skeleton,
          highlightColor: design.colors.onSkeleton,
        ),
        child: body,
      ),
    );

    if (onTap == null || !_isMobileAllowed) {
      return card;
    }

    final semanticLabel = course.requiresExternalRegistration
        ? '${course.enrollmentTitle}, ${course.title}'
        : L10n.of(context).openCourse(course.title);

    return AppSemantics.button(
      label: semanticLabel,
      onTap: onTap!,
      child: AppFocusable(
        onTap: onTap,
        borderRadius: design.radius.card,
        child: card,
      ),
    );
  }

  Widget _buildRestrictedWarning(DesignConfig design) {
    return Container(
      margin: EdgeInsets.only(top: design.spacing.md),
      padding: EdgeInsets.symmetric(
        horizontal: design.spacing.sm,
        vertical: design.spacing.sm,
      ),
      decoration: BoxDecoration(
        color: design.colors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(design.radius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            LucideIcons.info,
            color: design.colors.warning,
            size: design.iconSize.lg,
          ),
          SizedBox(width: design.spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.cardTitle(
                  _allowedDevicesTitle,
                ),
                SizedBox(height: design.spacing.xs),
                AppText.cardSubtitle(
                  'This course is not available in the mobile app.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressStat extends StatelessWidget {
  const _ProgressStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        AppText.cardTitle(value, color: design.colors.textPrimary),
        SizedBox(width: design.spacing.xs),
        AppText.cardCaption(label, color: design.colors.textSecondary),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Container(
      height: 4,
      width: double.infinity,
      decoration: BoxDecoration(
        color: design.colors.border.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(design.radius.full),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(design.radius.full),
          ),
        ),
      ),
    );
  }
}
