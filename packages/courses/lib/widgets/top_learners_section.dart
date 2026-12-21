import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../screens/leaderboard/top_learners_screen.dart';
import 'leaderboard/leaderboard_list_item.dart';

/// A section showing top-performing students on the dashboard.
const _dummyLearner = LearnerDto(
  id: 'skeleton',
  rank: 1,
  name: 'Student Name',
  avatar: '',
  points: 1200,
);

// Preserved from pre-PR phone layout (no 200dp height token in DesignSpacing).
const double _kCarouselHeight = 200;
const double _kCurveHeight = 114;
const double _kCompactCurveHeight = 82;
// Chosen so name text falls just below the curved background section.
const double _kAvatarTextSpacing = 39;
const double _kCompactAvatarTextSpacing = 18;
const double _kSmallBadgeSize = 24;
const double _kCompactSmallBadgeSize = 20;
const double _kLargeBadgeSize = 28;
const double _kCompactLargeBadgeSize = 22;
const double _kCompactBreakpoint = 130;

class TopLearnersSection extends StatelessWidget {
  const TopLearnersSection({
    super.key,
    required this.topLearners,
    required this.otherLearners,
    this.isLoading = false,
    this.title,
  });

  final List<LearnerDto> topLearners;
  final List<LearnerDto> otherLearners;
  final bool isLoading;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final isSkeleton =
        isLoading && topLearners.isEmpty && otherLearners.isEmpty;
    if (!isSkeleton && topLearners.isEmpty && otherLearners.isEmpty) {
      return const SizedBox.shrink();
    }

    final design = Design.of(context);
    return ResponsiveHomeRow(
      tabletBuilder: (context, constraints) => _buildContent(
        design,
        isSkeleton: isSkeleton,
        isTablet: true,
      ),
      phoneBuilder: (context, constraints) => _buildContent(
        design,
        isSkeleton: isSkeleton,
        isTablet: false,
      ),
    );
  }

  Widget _buildContent(
    DesignConfig design, {
    required bool isSkeleton,
    required bool isTablet,
  }) {
    final sectionPadding = isTablet ? design.spacing.lg : design.spacing.md;

    return Skeletonizer(
      enabled: isSkeleton,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: design.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(
              horizontalPadding: sectionPadding,
              title: title,
            ),
            // Preserved 12dp phone header-to-carousel gap (between spacing.sm and spacing.md).
            const SizedBox(height: 12),
            _LearnersCarousel(
              learners:
                  isSkeleton ? List.filled(3, _dummyLearner) : topLearners,
              isTablet: isTablet,
            ),
            if (otherLearners.isNotEmpty || isSkeleton) ...[
              SizedBox(height: design.spacing.md),
              _LeaderboardCard(
                learners:
                    isSkeleton ? List.filled(5, _dummyLearner) : otherLearners,
                horizontalPadding: sectionPadding,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section Components
// ─────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.horizontalPadding,
    this.title,
  });

  final double horizontalPadding;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final displayTitle = (title != null && title!.isNotEmpty)
        ? title!
        : (AppConfig.topLearnersSectionTitle.isNotEmpty
            ? AppConfig.topLearnersSectionTitle
            : l10n.topLearnersTitle);

    void openTopLearners() {
      Navigator.of(
        context,
        rootNavigator: true,
      ).push(AppRoute(page: const TopLearnersScreen()));
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: AppSemantics.header(
              label: displayTitle,
              child: AppText.title(
                displayTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          SizedBox(width: design.spacing.sm),
          AppSemantics.button(
            label: l10n.viewAllAction,
            onTap: openTopLearners,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: openTopLearners,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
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
      ),
    );
  }
}

class _LearnersCarousel extends StatelessWidget {
  const _LearnersCarousel({required this.learners, required this.isTablet});
  final List<LearnerDto> learners;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    if (isTablet) {
      return HorizontalThreeTileRow(
        itemCount: learners.length,
        semanticsLabel: L10n.of(context).topLearnersTitle,
        heightBuilder: (context, tileWidth) =>
            _calculateCardHeight(context, design, tileWidth),
        itemBuilder: (context, index, tileWidth, cardHeight) {
          final learner = learners[index];
          return KeyedSubtree(
            key: ValueKey('${learner.id}_$index'),
            child: _LearnerCard(learner: learner, tileWidth: tileWidth),
          );
        },
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = design.spacing.md * 2;
        // Preserved 12dp phone inter-card gap (between spacing.sm and spacing.md).
        final totalGap = 12.0 * math.max(0, learners.length - 1);
        final availableWidthForCards =
            constraints.maxWidth - horizontalPadding - totalGap;
        // Intentional fixed 160dp floor on phones (~2 tiles per row) so cards
        // do not shrink when 3+ learners are shown.
        final cardWidth = math.max(
          ThreeTileRowMetrics.phoneMinLearnerCardWidth,
          availableWidthForCards / math.max(1, learners.length),
        );
        final cardHeight = math.max(
          _kCarouselHeight,
          _calculateCardHeight(context, design, cardWidth),
        );

        return SizedBox(
          height: cardHeight,
          child: AppSemantics.scrollableList(
            itemCount: learners.length,
            label: L10n.of(context).topLearnersTitle,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: design.spacing.md),
              itemCount: learners.length,
              // Matches totalGap (12dp phone inter-card spacing).
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final learner = learners[index];
                return SizedBox(
                  key: ValueKey('${learner.id}_$index'),
                  width: cardWidth,
                  child: _LearnerCard(learner: learner, tileWidth: cardWidth),
                );
              },
            ),
          ),
        );
      },
    );
  }

  double _calculateCardHeight(
    BuildContext context,
    DesignConfig design,
    double tileWidth,
  ) {
    final isCompact = tileWidth < _kCompactBreakpoint;
    final cardPadding = isCompact ? design.spacing.sm : design.spacing.md;
    final topSpacing = design.spacing.sm;
    final avatarRingSize = isCompact ? 48.0 : 64.0;
    final avatarTextSpacing =
        isCompact ? _kCompactAvatarTextSpacing : _kAvatarTextSpacing;
    final namePointsGap = isCompact ? design.spacing.xs : design.spacing.sm;

    final textScaler = MediaQuery.textScalerOf(context);
    final nameHeight = ThreeTileRowMetrics.scaledLineHeight(
      textScaler,
      design.typography.subtitle,
      defaultSize: 16.0,
      defaultHeight: 1.3,
    );
    final pointsHeight = ThreeTileRowMetrics.scaledLineHeight(
      textScaler,
      design.typography.labelBold,
      defaultSize: 14.0,
      defaultHeight: 1.2,
    );

    return (cardPadding * 2) +
        topSpacing +
        avatarRingSize +
        avatarTextSpacing +
        namePointsGap +
        nameHeight +
        pointsHeight +
        6.0;
  }
}

class _LeaderboardCard extends StatelessWidget {
  const _LeaderboardCard({
    required this.learners,
    required this.horizontalPadding,
  });
  final List<LearnerDto> learners;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Container(
        decoration: BoxDecoration(
          color: design.colors.card,
          borderRadius: BorderRadius.circular(24),
          boxShadow: design.shadows.surfaceSoft,
        ),
        child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: learners.length,
          separatorBuilder: (_, __) => RowDivider(color: design.colors.divider),
          itemBuilder: (context, index) =>
              LeaderboardListItem(learner: learners[index]),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Item Layouts
// ─────────────────────────────────────────────────────────────────────────────

class _LearnerCard extends StatelessWidget {
  const _LearnerCard({required this.learner, required this.tileWidth});
  final LearnerDto learner;
  final double tileWidth;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final isCompact = tileWidth < _kCompactBreakpoint;
    final curveHeight = isCompact ? _kCompactCurveHeight : _kCurveHeight;
    final avatarRingSize = isCompact ? 48.0 : 64.0;
    final avatarSize = isCompact ? 42.0 : 56.0;
    final smallBadgeSize =
        isCompact ? _kCompactSmallBadgeSize : _kSmallBadgeSize;
    final largeBadgeSize =
        isCompact ? _kCompactLargeBadgeSize : _kLargeBadgeSize;
    final cardPadding = isCompact ? design.spacing.sm : design.spacing.md;
    final avatarTextSpacing =
        isCompact ? _kCompactAvatarTextSpacing : _kAvatarTextSpacing;
    final topSpacing = design.spacing.sm;
    final namePointsGap = isCompact ? design.spacing.xs : design.spacing.sm;

    Color badgeBgColor;
    Color badgeTextColor;
    Color cardTopBgColor;
    IconData rankIcon;
    final Color rankForeground =
        design.isDark ? design.colors.textInverse : design.colors.textPrimary;
    switch (learner.rank) {
      case 1:
        badgeBgColor = design.colors.rank1;
        badgeTextColor = rankForeground;
        cardTopBgColor = design.colors.rank1.withValues(alpha: 0.12);
        rankIcon = LucideIcons.crown;
        break;
      case 2:
        badgeBgColor = design.colors.rank2;
        badgeTextColor = rankForeground;
        cardTopBgColor = design.colors.rank2.withValues(alpha: 0.25);
        rankIcon = LucideIcons.crown;
        break;
      case 3:
        badgeBgColor = design.colors.rank3;
        badgeTextColor = rankForeground;
        cardTopBgColor = design.colors.rank3.withValues(alpha: 0.12);
        rankIcon = LucideIcons.crown;
        break;
      default:
        badgeBgColor = design.colors.surfaceVariant;
        badgeTextColor = design.colors.textPrimary;
        cardTopBgColor = design.colors.surfaceVariant.withValues(alpha: 0.5);
        rankIcon = LucideIcons.star;
    }

    return AppSemantics.container(
      label: '${learner.name}, ${learner.points} points',
      child: Container(
        decoration: BoxDecoration(
          color: design.colors.card,
          borderRadius: BorderRadius.circular(24),
          boxShadow: design.shadows.surfaceSoft,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: curveHeight,
                decoration: BoxDecoration(
                  color: cardTopBgColor,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.elliptical(150, 60),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(cardPadding),
              child: Column(
                children: [
                  SizedBox(height: topSpacing),
                  Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: avatarRingSize,
                        height: avatarRingSize,
                        decoration: BoxDecoration(
                          color: cardTopBgColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (learner.rank == 1) ...[
                        Positioned(
                          top: isCompact ? 18 : 25,
                          left: isCompact ? -12 : -25,
                          child: Icon(
                            LucideIcons.sparkles,
                            size: isCompact ? 12 : 16,
                            color: design.colors.rank2.withValues(alpha: 0.6),
                          ),
                        ),
                        Positioned(
                          top: 5,
                          right: isCompact ? -10 : -20,
                          child: Icon(
                            LucideIcons.sparkle,
                            size: isCompact ? 10 : 14,
                            color: design.colors.rank1.withValues(alpha: 0.8),
                          ),
                        ),
                        Positioned(
                          bottom: 2,
                          left: isCompact ? -10 : -20,
                          child: Icon(
                            LucideIcons.sparkle,
                            size: isCompact ? 10 : 12,
                            color: design.colors.rank3.withValues(alpha: 0.7),
                          ),
                        ),
                        Positioned(
                          top: isCompact ? -10 : -15,
                          right: 5,
                          child: Icon(
                            LucideIcons.sparkles,
                            size: isCompact ? 8 : 10,
                            color: design.colors.rank1.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                      LearnerAvatar(
                        avatar: learner.avatar,
                        name: learner.name,
                        size: avatarSize,
                      ),
                      if (learner.rank <= 3)
                        Positioned(
                          bottom: isCompact ? -2 : -4,
                          right: isCompact ? -2 : -4,
                          child: Container(
                            width: smallBadgeSize,
                            height: smallBadgeSize,
                            decoration: BoxDecoration(
                              color: badgeBgColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: design.colors.card,
                                width: 2,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              rankIcon,
                              size: isCompact ? 10 : 12,
                              color: badgeTextColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: avatarTextSpacing),
                  AppText.subtitle(
                    learner.name,
                    color: design.colors.textPrimary,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: namePointsGap),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        LucideIcons.trophy,
                        size: 14,
                        color: design.colors.rank3,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: AppText.labelBold(
                          learner.points.toInt().toString(),
                          color: design.colors.textPrimary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: cardPadding,
              left: cardPadding,
              child: Container(
                width: largeBadgeSize,
                height: largeBadgeSize,
                decoration: BoxDecoration(
                  color: badgeBgColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: AppText.labelBold(
                  learner.rank.toString(),
                  color: badgeTextColor,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: isCompact ? 11 : 13,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
