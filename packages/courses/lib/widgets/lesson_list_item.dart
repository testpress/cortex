import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'lesson_status_badge.dart';
import 'scheduled_release_builder.dart';
import 'video_download_indicator.dart';

/// A list item for a lesson or content type in the filtered view.
///
/// Matches the reference implementation's shadow, padding, and typography.
class LessonListItem extends StatelessWidget {
  const LessonListItem({
    super.key,
    required this.lesson,
    this.onTap,
    this.isSkeleton = false,
  });

  final LessonDto lesson;
  final VoidCallback? onTap;
  final bool isSkeleton;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    // Exact colors from reference
    final typeTheme = switch (lesson.type) {
      LessonType.video ||
      LessonType.liveStream ||
      LessonType.videoConference ||
      LessonType.embedContent =>
        design.study.video,
      LessonType.pdf ||
      LessonType.notes ||
      LessonType.attachment =>
        design.study.pdf,
      LessonType.assessment || LessonType.assignment => design.study.assessment,
      LessonType.test => design.study.test,
      LessonType.unknown => design.study.video,
    };

    final icon = switch (lesson.type) {
      LessonType.video => LucideIcons.playCircle,
      LessonType.liveStream => LucideIcons.radio,
      LessonType.videoConference => LucideIcons.video,
      LessonType.embedContent => LucideIcons.code,
      LessonType.notes => LucideIcons.bookOpen,
      LessonType.attachment => LucideIcons.paperclip,
      LessonType.pdf => LucideIcons.fileText,
      LessonType.assessment => LucideIcons.clipboardCheck,
      LessonType.assignment => LucideIcons.fileCheck,
      LessonType.test => LucideIcons.award,
      LessonType.unknown => LucideIcons.helpCircle,
    };

    final formattedEnd =
        lesson.end != null ? TimeFormatter.formatDate(lesson.end!) : null;
    final l10n = L10n.of(context);

    final showBadge = LessonStatusBadge.shouldShow(
      status: lesson.progressStatus,
      type: lesson.type,
    );

    final guardedOnTap = isSkeleton
        ? null
        : () {
            if (lesson.isExpired) {
              AppToast.show(
                context,
                message: L10n.of(context).contentAccessEnded,
                isError: true,
              );
              return;
            }
            if (lesson.isLocked) {
              AppToast.show(
                context,
                message: L10n.of(context).completePreviousContentToUnlock,
                isError: true,
              );
              return;
            }
            onTap?.call();
          };

    return ScheduledReleaseBuilder(
      lesson: lesson,
      isSkeleton: isSkeleton,
      builder: (context, formattedRelease) {
        final buttonLabel = formattedRelease != null
            ? '${l10n.openDetailedLesson(lesson.title)}, ${l10n.contentAvailableOn(formattedRelease)}'
            : l10n.openDetailedLesson(lesson.title);

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: design.colors.card,
            borderRadius: BorderRadius.circular(12),
            boxShadow: design.shadows.surfaceSoft,
          ),
          clipBehavior: Clip.hardEdge,
          child: Skeletonizer(
            enabled: isSkeleton,
            ignoreContainers: true,
            effect: ShimmerEffect(
              baseColor: design.colors.skeleton,
              highlightColor: design.colors.onSkeleton,
            ),
            child: AppSemantics.button(
              label: buttonLabel,
              onTap: guardedOnTap ?? () {},
              child: AppFocusable(
                onTap: guardedOnTap,
                borderRadius: BorderRadius.circular(12),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Skeleton.replace(
                        width: 140,
                        height: 80,
                        replacement: DecoratedBox(
                          decoration: BoxDecoration(
                            color: design.colors.skeleton,
                          ),
                        ),
                        child: Container(
                          width: 140,
                          height: 80,
                          decoration: BoxDecoration(
                            color: lesson.image?.isNotEmpty == true
                                ? null
                                : typeTheme.background,
                          ),
                          child: lesson.image?.isNotEmpty == true
                              ? CachedNetworkImage(
                                  imageUrl: lesson.image!,
                                  width: 140,
                                  height: 80,
                                  memCacheWidth: 280,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    color: design.colors.skeleton,
                                  ),
                                  errorWidget: (context, url, error) => Center(
                                    child: Icon(icon,
                                        size: 24, color: typeTheme.foreground),
                                  ),
                                )
                              : Center(
                                  child: Icon(icon,
                                      size: 24, color: typeTheme.foreground),
                                ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppText.cardTitle(
                                lesson.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              AppText.cardSubtitle(
                                lesson.chapterTitle ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (!isSkeleton) ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    if (lesson.hasEnded) ...[
                                      Expanded(
                                        child: AppText.cardSubtitle(
                                          (formattedEnd != null &&
                                                  formattedEnd.isNotEmpty)
                                              ? L10n.of(context)
                                                  .accessExpiredOn(formattedEnd)
                                              : L10n.of(context).accessExpired,
                                          color: design.colors.textSecondary,
                                        ),
                                      ),
                                    ] else if (formattedRelease != null) ...[
                                      Expanded(
                                        child: AppText.cardCaption(
                                          L10n.of(context).contentAvailableOn(
                                              formattedRelease),
                                          color: design.colors.textSecondary,
                                        ),
                                      ),
                                    ] else ...[
                                      if (lesson.duration.isNotEmpty) ...[
                                        AppText.cardSubtitle(
                                          lesson.duration,
                                          color: design.colors.textSecondary,
                                        ),
                                        if (showBadge)
                                          SizedBox(width: design.spacing.sm),
                                      ],
                                      LessonStatusBadge(
                                        status: lesson.progressStatus,
                                        type: lesson.type,
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                              VideoDownloadIndicator(
                                lesson: lesson,
                                isSkeleton: isSkeleton,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Navigation Indicator
                      Padding(
                        padding: const EdgeInsets.only(top: 14, right: 16),
                        child: Icon(
                          switch (lesson) {
                            _ when lesson.isExpired =>
                              LucideIcons.calendarClock,
                            _ when lesson.isLocked => LucideIcons.lock,
                            _ when formattedRelease != null =>
                              LucideIcons.calendarClock,
                            _ => LucideIcons.chevronRight,
                          },
                          color: design.colors.textSecondary
                              .withValues(alpha: 0.5),
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
