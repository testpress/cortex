import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

import 'performance_formatters.dart';

class PerformanceStatsGrid extends StatelessWidget {
  final PerformanceSummary? summary;

  const PerformanceStatsGrid({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final s = summary;

    final items = [
      _StatCardData(
        icon: LucideIcons.fileText,
        label: 'Total Exams',
        value: s != null ? '${s.totalExams}' : PerformanceFormatters.emptyDash,
        subtitle: 'All mock attempts recorded',
        accent: design.colors.textPrimary,
      ),
      _StatCardData(
        icon: LucideIcons.trendingUp,
        label: 'Best Score',
        value: PerformanceFormatters.formatScorePair(s?.bestScore, s?.bestMax),
        subtitle: s?.bestDate?.isNotEmpty == true
            ? 'Achieved on ${s!.bestDate!}'
            : PerformanceFormatters.emptyDash,
        accent: design.colors.accent2,
      ),
      _StatCardData(
        icon: LucideIcons.activity,
        label: 'Average Score',
        value: PerformanceFormatters.formatNumber(s?.avgScore),
        subtitle: s?.avgPercent != null
            ? '${PerformanceFormatters.formatPercent(s!.avgPercent)} mean performance'
            : PerformanceFormatters.emptyDash,
        accent: design.colors.warning,
      ),
      _StatCardData(
        icon: LucideIcons.award,
        label: 'Best Rank',
        value: s?.bestRank != null
            ? '${s!.bestRank}'
            : PerformanceFormatters.emptyDash,
        subtitle: s?.bestRankOutOf != null
            ? 'Out of ${s!.bestRankOutOf} candidates'
            : PerformanceFormatters.emptyDash,
        accent: design.colors.success,
      ),
    ];

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _StatCard(data: items[0])),
            SizedBox(width: design.spacing.sm),
            Expanded(child: _StatCard(data: items[1])),
          ],
        ),
        SizedBox(height: design.spacing.sm),
        Row(
          children: [
            Expanded(child: _StatCard(data: items[2])),
            SizedBox(width: design.spacing.sm),
            Expanded(child: _StatCard(data: items[3])),
          ],
        ),
      ],
    );
  }
}

class _StatCardData {
  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color accent;

  const _StatCardData({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.accent,
  });
}

class _StatCard extends StatelessWidget {
  final _StatCardData data;

  const _StatCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return AppCard(
      padding: EdgeInsets.all(design.spacing.md),
      showShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText.caption(
                  data.label,
                  color: design.colors.textSecondary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(data.icon, size: 15, color: data.accent),
            ],
          ),
          SizedBox(height: design.spacing.sm),
          AppText.headline(
            data.value,
            color: design.colors.textPrimary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: design.spacing.xs),
          AppText.caption(
            data.subtitle,
            color: design.colors.textSecondary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class PerformanceRankCard extends StatelessWidget {
  final PerformanceRank? rank;

  const PerformanceRankCard({super.key, required this.rank});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final percentile = rank?.percentile;
    final bestRank = rank?.bestRank;
    final appeared = rank?.appeared;
    final hasRank = bestRank != null && bestRank > 0;

    return AppCard(
      padding: EdgeInsets.all(design.spacing.md),
      showShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSemantics.header(
            label: 'Rank Analysis',
            child: AppText.cardTitle('Rank Analysis'),
          ),
          SizedBox(height: design.spacing.sm),
          AppText.cardCaption(
            'Contextual breakdown of your standing among all participants',
          ),
          SizedBox(height: design.spacing.md),
          if (!hasRank && percentile == null)
            AppText.cardCaption('No rank data available for this selection.')
          else ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _RankAnalysisTile(
                      icon: LucideIcons.percent,
                      iconColor: design.colors.accent2,
                      value: percentile != null
                          ? 'Top ${PerformanceFormatters.formatPercent(percentile)}'
                          : PerformanceFormatters.emptyDash,
                      subtitle: 'Current Percentile Standing',
                    ),
                  ),
                  SizedBox(width: design.spacing.sm),
                  Expanded(
                    child: _RankAnalysisTile(
                      icon: LucideIcons.users,
                      iconColor: design.colors.success,
                      value: hasRank && appeared != null
                          ? '$bestRank / $appeared'
                          : PerformanceFormatters.formatRank(
                              bestRank,
                              appeared,
                            ),
                      subtitle: 'Ranked among all valid participants',
                    ),
                  ),
                ],
              ),
            ),
            if (hasRank && appeared != null && percentile != null) ...[
              SizedBox(height: design.spacing.sm),
              AppSemantics.header(
                label: 'Insight',
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(design.spacing.md),
                  decoration: BoxDecoration(
                    color: design.colors.card,
                    borderRadius: BorderRadius.circular(design.radius.md),
                    border: Border.all(color: design.colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.lightbulb,
                            size: 15,
                            color: design.colors.success,
                          ),
                          SizedBox(width: design.spacing.xs),
                          AppText.cardTitle('Insight'),
                        ],
                      ),
                      SizedBox(height: design.spacing.xs),
                      AppText.cardCaption(
                        'Your best valid position is $bestRank among $appeared participants, placing you ahead of ${PerformanceFormatters.formatPercent(percentile)} of the group.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _RankAnalysisTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String subtitle;

  const _RankAnalysisTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Container(
      padding: EdgeInsets.all(design.spacing.md),
      decoration: BoxDecoration(
        color: design.colors.card,
        borderRadius: BorderRadius.circular(design.radius.md),
        border: Border.all(color: design.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(design.spacing.xs),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(design.radius.sm),
            ),
            child: Icon(icon, size: 15, color: iconColor),
          ),
          SizedBox(height: design.spacing.sm),
          AppText.headline(value, maxLines: 1, overflow: TextOverflow.ellipsis),
          SizedBox(height: design.spacing.xs),
          AppText.cardCaption(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
