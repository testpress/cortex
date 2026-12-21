import 'package:flutter/widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:skeletonizer/skeletonizer.dart';

const _skeletonLesson = DashboardContentDto(
  id: 'skeleton',
  title: 'Loading lesson title placeholder...',
  chapterTitle: 'Chapter title skeleton',
  contentType: DashboardContentType.video,
);

class LessonCardWidget extends StatefulWidget {
  final DashboardContentDto lesson;
  final bool isCompleted;
  final bool isResume;
  final bool compact;

  const LessonCardWidget({
    super.key,
    required this.lesson,
    this.isCompleted = false,
    this.isResume = false,
    this.compact = false,
  });

  @override
  State<LessonCardWidget> createState() => _LessonCardWidgetState();
}

class _LessonCardWidgetState extends State<LessonCardWidget>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final design = Design.of(context);
    final lesson = widget.lesson;
    final isCompleted = widget.isCompleted;
    final isResume =
        widget.isResume ||
        lesson.sectionType == DashboardSectionType.resumeLearning;
    final textMuted = design.colors.textSecondary.withValues(alpha: 0.7);
    final duration = lesson.totalDuration ?? lesson.remainingDuration;
    final hasChapter =
        lesson.chapterTitle != null && lesson.chapterTitle!.isNotEmpty;
    final hasDuration = duration != null && duration.isNotEmpty;

    final compact = widget.compact;
    final hasCoverImage =
        lesson.coverImage != null && lesson.coverImage!.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: design.colors.card,
        borderRadius: BorderRadius.circular(design.spacing.md),
        boxShadow: [
          BoxShadow(
            color: design.colors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cover Image Area
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (hasCoverImage)
                  CachedNetworkImage(
                    imageUrl: lesson.coverImage!,
                    fit: BoxFit.cover,
                    fadeInDuration: Duration.zero,
                    filterQuality: FilterQuality.high,
                    memCacheWidth: 400,
                    errorWidget: (context, url, error) =>
                        _buildFallbackThumbnail(design),
                  )
                else
                  _buildFallbackThumbnail(design),

                // Progress Badge for Resume
                if (isResume && lesson.progress != null && !isCompleted)
                  Positioned(
                    top: design.spacing.xs,
                    left: design.spacing.xs,
                    right: design.spacing.xs,
                    child: Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: _buildOverlayBadge(
                        design,
                        '${lesson.progress!.toInt()}%',
                      ),
                    ),
                  ),

                // Duration Badge (bottom-right of the image)
                if (!isResume && hasDuration)
                  Positioned(
                    bottom: design.spacing.xs,
                    left: design.spacing.xs,
                    right: design.spacing.xs,
                    child: Align(
                      alignment: AlignmentDirectional.bottomEnd,
                      child: _buildOverlayBadge(design, duration),
                    ),
                  ),
              ],
            ),
          ),
          // Content Area
          Expanded(
            child: Padding(
              padding: compact
                  ? EdgeInsets.all(design.spacing.sm)
                  // Preserved pre-PR phone card insets (no 9/10/12dp tokens in DesignSpacing).
                  : (isResume
                        ? const EdgeInsets.fromLTRB(12, 10, 12, 10)
                        : const EdgeInsets.fromLTRB(12, 9, 12, 9)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText.cardTitle(
                              lesson.title,
                              maxLines: compact ? 2 : 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (hasChapter) ...[
                              // Preserved 1dp phone title-to-chapter gap.
                              SizedBox(height: compact ? 2 : 1),
                              AppText.cardSubtitle(
                                lesson.chapterTitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Icon(
                        LucideIcons.chevronRight,
                        size: compact ? 14 : 16,
                        color: textMuted,
                      ),
                    ],
                  ),
                  if (isResume) ...[
                    // Metadata
                    if (lesson.remainingDuration != null ||
                        lesson.totalDuration != null) ...[
                      // Preserved 6dp phone metadata gap (no 6dp token in DesignSpacing).
                      SizedBox(height: compact ? design.spacing.xs : 6),
                      AppText.cardCaption(
                        (lesson.remainingDuration != null && !isCompleted)
                            ? '${lesson.remainingDuration!} left'
                            : (lesson.totalDuration ??
                                  lesson.remainingDuration!),
                        color: textMuted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    // Progress Bar
                    if (lesson.progress != null && !isCompleted) ...[
                      if (compact) ...[
                        const Spacer(),
                        SizedBox(height: design.spacing.xs),
                      ] else
                        // Preserved 10dp phone progress-bar top gap.
                        const SizedBox(height: 10),
                      AppSemantics.progressValue(
                        value: (lesson.progress! / 100).clamp(0.0, 1.0),
                        label: lesson.title,
                        child: Container(
                          height: 4,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: design.colors.surfaceVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          alignment: AlignmentDirectional.centerStart,
                          child: FractionallySizedBox(
                            widthFactor: (lesson.progress! / 100).clamp(
                              0.0,
                              1.0,
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: design.colors.primary,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackThumbnail(DesignConfig design) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [design.colors.surfaceVariant, design.colors.canvas],
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: design.colors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(LucideIcons.book, color: design.colors.primary, size: 20),
        ),
      ),
    );
  }

  Widget _buildOverlayBadge(DesignConfig design, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: design.colors.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(12),
      ),
      child: AppText.labelSmall(
        label,
        color: design.colors.textPrimary,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class LessonCardsSectionWidget extends StatelessWidget {
  static const double _cardContentHeightWithMetadata = 80.0;
  static const double _cardContentHeightCompact = 50.0;

  final List<DashboardContentDto> resumeLessons;
  final List<DashboardContentDto> whatsNewLessons;
  final List<DashboardContentDto> recentlyCompletedLessons;
  final bool isLoading;
  final VoidCallback? onResumeViewAll;
  final VoidCallback? onWhatsNewViewAll;
  final VoidCallback? onRecentlyCompletedViewAll;

  const LessonCardsSectionWidget({
    super.key,
    required this.resumeLessons,
    required this.whatsNewLessons,
    required this.recentlyCompletedLessons,
    this.isLoading = false,
    this.onResumeViewAll,
    this.onWhatsNewViewAll,
    this.onRecentlyCompletedViewAll,
  });

  Widget _buildCarouselSection(
    BuildContext context,
    String title,
    List<DashboardContentDto> lessons, {
    bool isCompleted = false,
    bool isResume = false,
    bool showMetadata = true,
    VoidCallback? onViewAll,
  }) {
    final isSkeleton = isLoading && lessons.isEmpty;
    if (lessons.isEmpty && !isSkeleton) return const SizedBox.shrink();

    final design = Design.of(context);
    final l10n = L10n.of(context);

    final horizontalPadding = design.spacing.lg;
    final itemCount = isSkeleton
        ? ThreeTileRowMetrics.tilesPerRow
        : lessons.length;

    return Skeletonizer(
      enabled: isSkeleton,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: AppSemantics.header(
                    label: title,
                    child: AppText.title(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (onViewAll != null && !isSkeleton) ...[
                  SizedBox(width: design.spacing.sm),
                  AppSemantics.button(
                    label: l10n.viewAllAction,
                    onTap: onViewAll,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onViewAll,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          widthFactor: 1.0,
                          child: AppText.labelSmall(
                            l10n.viewAllAction,
                            color: design.colors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: design.spacing.sm),
          ResponsiveHomeRow(
            tabletBuilder: (context, constraints) => HorizontalThreeTileRow(
              itemCount: itemCount,
              semanticsLabel: title,
              bottomMargin: design.spacing.md,
              heightBuilder: (context, tileWidth) => _calculateCardHeight(
                context,
                design,
                tileWidth,
                showMetadata: showMetadata,
              ),
              itemBuilder: (context, index, tileWidth, cardHeight) {
                return _buildLessonItem(
                  context,
                  design,
                  index: index,
                  isSkeleton: isSkeleton,
                  lessons: lessons,
                  isCompleted: isCompleted,
                  isResume: isResume,
                  compact: true,
                );
              },
            ),
            phoneBuilder: (context, constraints) {
              final textScaler = MediaQuery.textScalerOf(context);
              final itemWidth =
                  constraints.maxWidth *
                  ThreeTileRowMetrics.phoneCarouselViewportFraction;
              final baseContentHeight = showMetadata
                  ? _cardContentHeightWithMetadata
                  : _cardContentHeightCompact;
              final scale = textScaler.scale(1.0).clamp(1.0, double.infinity);
              final contentHeight = baseContentHeight * scale;
              final calculatedHeight =
                  (itemWidth / (16 / 9)) + contentHeight + design.spacing.md;

              return AppSemantics.scrollableList(
                itemCount: itemCount,
                label: title,
                child: AppCarousel(
                  itemCount: itemCount,
                  height: calculatedHeight,
                  viewportFraction:
                      ThreeTileRowMetrics.phoneCarouselViewportFraction,
                  padEnds: false,
                  itemPadding: EdgeInsets.only(left: design.spacing.md),
                  itemBuilder: (context, index) {
                    return Container(
                      margin: EdgeInsets.only(bottom: design.spacing.md),
                      child: _buildLessonItem(
                        context,
                        design,
                        index: index,
                        isSkeleton: isSkeleton,
                        lessons: lessons,
                        isCompleted: isCompleted,
                        isResume: isResume,
                        compact: false,
                      ),
                    );
                  },
                ),
              );
            },
          ),
          SizedBox(height: design.spacing.xs),
        ],
      ),
    );
  }

  Widget _buildLessonItem(
    BuildContext context,
    DesignConfig design, {
    required int index,
    required bool isSkeleton,
    required List<DashboardContentDto> lessons,
    required bool isCompleted,
    required bool isResume,
    required bool compact,
  }) {
    final lesson = isSkeleton ? _skeletonLesson : lessons[index];
    void openLesson() {
      if (!isSkeleton) {
        LessonRouter.navigateToLesson(
          context,
          id: lesson.id,
          type: lesson.contentType,
          extra: lesson.toLessonDto(),
        );
      }
    }

    return KeyedSubtree(
      key: ValueKey('${lesson.id}_$index'),
      child: AppSemantics.button(
        label: lesson.title,
        enabled: !isSkeleton,
        onTap: isSkeleton ? null : openLesson,
        child: AppFocusable(
          onTap: openLesson,
          borderRadius: BorderRadius.circular(design.spacing.md),
          child: ExcludeSemantics(
            excluding: isSkeleton,
            child: LessonCardWidget(
              lesson: lesson,
              isCompleted: isCompleted,
              isResume: isResume,
              compact: compact,
            ),
          ),
        ),
      ),
    );
  }

  double _calculateCardHeight(
    BuildContext context,
    DesignConfig design,
    double tileWidth, {
    required bool showMetadata,
  }) {
    final textScaler = MediaQuery.textScalerOf(context);
    final textHeight =
        (ThreeTileRowMetrics.scaledLineHeight(
              textScaler,
              design.typography.cardTitle,
              defaultSize: 14.0,
              defaultHeight: 1.2,
            ) *
            2) +
        ThreeTileRowMetrics.scaledLineHeight(
          textScaler,
          design.typography.cardSubtitle,
          defaultSize: 12.0,
          defaultHeight: 1.4,
        ) +
        (showMetadata
            ? ThreeTileRowMetrics.scaledLineHeight(
                textScaler,
                design.typography.cardCaption,
                defaultSize: 12.0,
                defaultHeight: 1.0,
              )
            : 0.0);

    // Fixed vertical chrome: card padding (spacing.sm*2) + title/subtitle gap (2)
    // + rounding buffer (4), plus resume caption gap (spacing.xs) + progress gap (spacing.xs) + bar (4).
    final baseChrome = (design.spacing.sm * 2) + 6.0;
    final fixedChromeHeight = showMetadata
        ? baseChrome + (design.spacing.xs * 2) + 4.0
        : baseChrome;
    final imageHeight = tileWidth / (16 / 9);
    return imageHeight + fixedChromeHeight + textHeight;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (AppConfig.showResumeSection)
          _buildCarouselSection(
            context,
            l10n.dashboardResumeTitle,
            resumeLessons,
            isResume: true,
            showMetadata: true,
            onViewAll: onResumeViewAll,
          ),
        if (AppConfig.showWhatsNewSection)
          _buildCarouselSection(
            context,
            AppConfig.whatsNewTitle.isNotEmpty
                ? AppConfig.whatsNewTitle
                : l10n.dashboardWhatsNewTitle,
            whatsNewLessons,
            isResume: false,
            showMetadata: false,
            onViewAll: onWhatsNewViewAll,
          ),
        if (AppConfig.showRecentlyCompletedSection)
          _buildCarouselSection(
            context,
            l10n.dashboardRecentlyCompletedTitle,
            recentlyCompletedLessons,
            isCompleted: true,
            isResume: false,
            showMetadata: false,
            onViewAll: onRecentlyCompletedViewAll,
          ),
      ],
    );
  }
}
