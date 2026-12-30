import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'performance_filter_bar.dart';
import 'performance_formatters.dart';

class PerformanceLeaderboardCard extends StatelessWidget {
  final PerformanceFiltersData? filters;
  final PerformanceCardFilter currentFilter;
  final ValueChanged<PerformanceCardFilter> onFilterChanged;
  final AsyncValue<PerformanceLeaderboardData?> leaderboardAsync;

  const PerformanceLeaderboardCard({
    super.key,
    required this.filters,
    required this.currentFilter,
    required this.onFilterChanged,
    required this.leaderboardAsync,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    return AppCard(
      padding: EdgeInsets.all(design.spacing.md),
      showShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSemantics.header(
            label: 'Topper Comparison Leaderboard',
            child: AppText.cardTitle('Topper Comparison Leaderboard'),
          ),
          SizedBox(height: design.spacing.sm),
          AppText.cardCaption('Student vs Topper by exam date'),
          SizedBox(height: design.spacing.md),
          PerformanceFilterBar(
            filters: filters,
            current: currentFilter,
            onChanged: onFilterChanged,
            showLimit: true,
          ),
          SizedBox(height: design.spacing.md),
          leaderboardAsync.when(
            data: (data) {
              if (data == null || data.data.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: design.spacing.md),
                  child: AppText.cardCaption(
                    'No topper comparison data available.',
                  ),
                );
              }
              return _LeaderboardTable(data: data);
            },
            loading: () => Padding(
              padding: EdgeInsets.symmetric(vertical: design.spacing.lg),
              child: const Center(child: AppLoadingIndicator()),
            ),
            error: (_, _) => AppText.body(
              'Unable to load topper comparison.',
              color: design.colors.error,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardTable extends StatelessWidget {
  final PerformanceLeaderboardData data;

  const _LeaderboardTable({required this.data});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final compLabel = data.comparisonSubjectLabel?.trim().isNotEmpty == true
        ? data.comparisonSubjectLabel!.trim()
        : 'Bio';

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: design.colors.surfaceVariant,
              borderRadius: BorderRadius.circular(design.radius.sm),
            ),
            children: [
              const _TableHeaderCell('Exam Date'),
              const _TableHeaderCell('Your Score', centered: true),
              const _TableHeaderCell('Topper', centered: true),
              const _TableHeaderCell('Phy', centered: true),
              const _TableHeaderCell('Che', centered: true),
              _TableHeaderCell(compLabel, centered: true),
              const _TableHeaderCell('Out of', centered: true),
              const _TableHeaderCell('Gap', centered: true),
              const _TableHeaderCell('Grade', centered: true),
              const _TableHeaderCell('Rank', centered: true),
              const _TableHeaderCell('Appeared', centered: true),
              const _TableHeaderCell('Progress'),
            ],
          ),
          ...data.data.asMap().entries.map((entry) {
            final index = entry.key;
            final row = entry.value;
            final compVal = row.comparisonSubject ?? row.biology ?? row.maths;
            final grade = row.grade?.trim();
            final hasGrade = grade != null && grade.isNotEmpty && grade != '-';
            final progress = (row.progress ?? 0).clamp(0.0, 100.0);
            final gapPct = row.gapPercent ?? 0.0;
            final gap = row.gap;
            final gapColor = (gap != null && gap > 0)
                ? design.colors.error
                : design.colors.success;

            return TableRow(
              decoration: BoxDecoration(
                color: index.isOdd
                    ? design.colors.surfaceVariant.withValues(alpha: 0.4)
                    : design.colors.card,
                border: Border(
                  bottom: BorderSide(color: design.colors.divider),
                ),
              ),
              children: [
                _TableTextCell(row.date),
                _TableTextCell(
                  PerformanceFormatters.formatNumber(row.score),
                  bold: true,
                  centered: true,
                ),
                _TableTextCell(
                  PerformanceFormatters.formatNumber(row.topper),
                  centered: true,
                ),
                _TableTextCell(
                  PerformanceFormatters.formatValue(row.physics),
                  centered: true,
                ),
                _TableTextCell(
                  PerformanceFormatters.formatValue(row.chemistry),
                  centered: true,
                ),
                _TableTextCell(
                  PerformanceFormatters.formatValue(compVal),
                  centered: true,
                ),
                _TableTextCell(
                  PerformanceFormatters.formatNumber(row.outOf),
                  centered: true,
                ),
                _TableCellPadding(
                  child: gap != null
                      ? Align(
                          alignment: Alignment.center,
                          child: AppBadge(
                            label: PerformanceFormatters.formatNumber(gap),
                            backgroundColor: gapColor.withValues(alpha: 0.14),
                            foregroundColor: gapColor,
                          ),
                        )
                      : AppText.xs(
                          PerformanceFormatters.emptyDash,
                          textAlign: TextAlign.center,
                        ),
                ),
                _TableCellPadding(
                  child: hasGrade
                      ? Align(
                          alignment: Alignment.center,
                          child: AppBadge(
                            label: grade,
                            backgroundColor: design.colors.success.withValues(
                              alpha: 0.14,
                            ),
                            foregroundColor: design.colors.success,
                            isPill: true,
                          ),
                        )
                      : AppText.xs(
                          PerformanceFormatters.emptyDash,
                          textAlign: TextAlign.center,
                        ),
                ),
                _TableTextCell(
                  row.rank != null && row.rank! > 0
                      ? '${row.rank}'
                      : PerformanceFormatters.emptyDash,
                  centered: true,
                ),
                _TableTextCell(
                  row.appeared != null && row.appeared! > 0
                      ? '${row.appeared}'
                      : PerformanceFormatters.emptyDash,
                  centered: true,
                ),
                _TableCellPadding(
                  child: SizedBox(
                    width: 112,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: Container(
                            height: 5,
                            width: double.infinity,
                            color: design.colors.border,
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: progress / 100.0,
                              child: Container(color: design.colors.success),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        AppText.xxs(
                          '${PerformanceFormatters.formatNumber(progress)}% · ${PerformanceFormatters.formatNumber(gapPct)}% gap',
                          color: design.colors.textSecondary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class PerformanceSubjectBoardCard extends StatelessWidget {
  final PerformanceFiltersData? filters;
  final PerformanceCardFilter currentFilter;
  final ValueChanged<PerformanceCardFilter> onFilterChanged;
  final AsyncValue<PerformanceSubjectBoardData?> subjectBoardAsync;

  const PerformanceSubjectBoardCard({
    super.key,
    required this.filters,
    required this.currentFilter,
    required this.onFilterChanged,
    required this.subjectBoardAsync,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    return AppCard(
      padding: EdgeInsets.all(design.spacing.md),
      showShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSemantics.header(
            label: 'Subject-Wise Performance Comparison',
            child: AppText.cardTitle('Subject-Wise Performance Comparison'),
          ),
          SizedBox(height: design.spacing.sm),
          AppText.cardCaption('Detailed subject marks breakdown vs toppers'),
          SizedBox(height: design.spacing.md),
          PerformanceFilterBar(
            filters: filters,
            current: currentFilter,
            onChanged: onFilterChanged,
            showLimit: true,
          ),
          SizedBox(height: design.spacing.md),
          subjectBoardAsync.when(
            data: (data) {
              if (data == null || data.data.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: design.spacing.md),
                  child: AppText.cardCaption(
                    'No subject board data available.',
                  ),
                );
              }
              return _SubjectBoardTable(data: data);
            },
            loading: () => Padding(
              padding: EdgeInsets.symmetric(vertical: design.spacing.lg),
              child: const Center(child: AppLoadingIndicator()),
            ),
            error: (_, _) => AppText.body(
              'Unable to load subject board.',
              color: design.colors.error,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectBoardTable extends StatelessWidget {
  final PerformanceSubjectBoardData data;

  const _SubjectBoardTable({required this.data});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final cols = data.columns;
    const colW = 64.0;
    final groupW = cols.length * colW;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Grouped header row
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: design.spacing.sm,
              vertical: design.spacing.xs,
            ),
            decoration: BoxDecoration(
              color: design.colors.surfaceVariant,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(design.radius.sm),
                topRight: Radius.circular(design.radius.sm),
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: 86),
                const SizedBox(width: 72),
                if (cols.isNotEmpty) ...[
                  SizedBox(
                    width: groupW,
                    child: AppText.xs(
                      'Your Marks',
                      color: design.colors.textSecondary,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(
                    width: groupW,
                    child: AppText.xs(
                      'Topper Marks',
                      color: design.colors.textSecondary,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(width: 54 + 64 + 54 + 60),
              ],
            ),
          ),
          // Sub-column header row
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: design.spacing.sm,
              vertical: design.spacing.xs,
            ),
            decoration: BoxDecoration(
              color: design.colors.surfaceVariant,
              border: Border(bottom: BorderSide(color: design.colors.divider)),
            ),
            child: Row(
              children: [
                const _HeaderCell('Exam Date', width: 86),
                const _HeaderCell('Exam Type', width: 72, centered: true),
                ...cols.map(
                  (c) => _HeaderCell(
                    c.label ?? c.key ?? '',
                    width: colW,
                    centered: true,
                  ),
                ),
                ...cols.map(
                  (c) => _HeaderCell(
                    c.label ?? c.key ?? '',
                    width: colW,
                    centered: true,
                  ),
                ),
                const _HeaderCell('Rank', width: 54, centered: true),
                const _HeaderCell('Appeared', width: 64, centered: true),
                const _HeaderCell('Grade', width: 54, centered: true),
                const _HeaderCell('Gap', width: 60, centered: true),
              ],
            ),
          ),
          ...data.data.asMap().entries.map((entry) {
            final index = entry.key;
            final row = entry.value;
            final grade = row.grade?.trim();
            final hasGrade = grade != null && grade.isNotEmpty && grade != '-';
            final gap = row.gap;
            final gapColor = (gap != null && gap > 0)
                ? design.colors.error
                : design.colors.success;

            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: design.spacing.sm,
                vertical: design.spacing.sm + 2,
              ),
              decoration: BoxDecoration(
                color: index.isOdd
                    ? design.colors.surfaceVariant.withValues(alpha: 0.4)
                    : design.colors.card,
                border: Border(
                  bottom: BorderSide(color: design.colors.divider),
                ),
              ),
              child: Row(
                children: [
                  _CompactCell(row.date, 86),
                  SizedBox(
                    width: 72,
                    child: Padding(
                      padding: EdgeInsets.only(right: design.spacing.sm),
                      child: row.type != null && row.type!.isNotEmpty
                          ? Align(
                              alignment: Alignment.center,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: design.spacing.sm,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: design.colors.success.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: design.radius.pill,
                                ),
                                child: AppText.xxs(
                                  row.type!,
                                  color: design.colors.success,
                                ),
                              ),
                            )
                          : AppText.xs(
                              PerformanceFormatters.emptyDash,
                              textAlign: TextAlign.center,
                            ),
                    ),
                  ),
                  ...cols.map((c) {
                    final part = row.parts[c.key];
                    return _CompactCell(
                      PerformanceFormatters.formatValue(part?.your),
                      colW,
                      bold: true,
                      centered: true,
                    );
                  }),
                  ...cols.map((c) {
                    final part = row.parts[c.key];
                    return _CompactCell(
                      PerformanceFormatters.formatValue(part?.topper),
                      colW,
                      centered: true,
                    );
                  }),
                  _CompactCell(
                    row.rank != null && row.rank! > 0
                        ? '${row.rank}'
                        : PerformanceFormatters.emptyDash,
                    54,
                    centered: true,
                  ),
                  _CompactCell(
                    row.appeared != null && row.appeared! > 0
                        ? '${row.appeared}'
                        : PerformanceFormatters.emptyDash,
                    64,
                    centered: true,
                  ),
                  SizedBox(
                    width: 54,
                    child: Padding(
                      padding: EdgeInsets.only(right: design.spacing.sm),
                      child: hasGrade
                          ? Align(
                              alignment: Alignment.center,
                              child: AppBadge(
                                label: grade,
                                backgroundColor: design.colors.success
                                    .withValues(alpha: 0.14),
                                foregroundColor: design.colors.success,
                                isPill: true,
                              ),
                            )
                          : AppText.xs(
                              PerformanceFormatters.emptyDash,
                              textAlign: TextAlign.center,
                            ),
                    ),
                  ),
                  SizedBox(
                    width: 60,
                    child: Padding(
                      padding: EdgeInsets.only(right: design.spacing.sm),
                      child: gap != null
                          ? Align(
                              alignment: Alignment.center,
                              child: AppBadge(
                                label: PerformanceFormatters.formatNumber(gap),
                                backgroundColor: gapColor.withValues(
                                  alpha: 0.14,
                                ),
                                foregroundColor: gapColor,
                              ),
                            )
                          : AppText.xs(
                              PerformanceFormatters.emptyDash,
                              textAlign: TextAlign.center,
                            ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _TableCellPadding extends StatelessWidget {
  final Widget child;

  const _TableCellPadding({required this.child});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: design.spacing.sm,
        vertical: design.spacing.sm + 2,
      ),
      child: child,
    );
  }
}

class _TableHeaderCell extends StatelessWidget {
  final String label;
  final bool centered;

  const _TableHeaderCell(this.label, {this.centered = false});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return _TableCellPadding(
      child: AppText.xs(
        label,
        color: design.colors.textSecondary,
        maxLines: 2,
        textAlign: centered ? TextAlign.center : TextAlign.start,
      ),
    );
  }
}

class _TableTextCell extends StatelessWidget {
  final String? text;
  final bool bold;
  final bool centered;

  const _TableTextCell(this.text, {this.bold = false, this.centered = false});

  @override
  Widget build(BuildContext context) {
    final trimmed = text?.trim();
    return _TableCellPadding(
      child: AppText.xs(
        (trimmed != null && trimmed.isNotEmpty)
            ? trimmed
            : PerformanceFormatters.emptyDash,
        style: bold ? const TextStyle(fontWeight: FontWeight.w600) : null,
        textAlign: centered ? TextAlign.center : TextAlign.start,
      ),
    );
  }
}

class _CompactCell extends StatelessWidget {
  final String? text;
  final double width;
  final bool bold;
  final bool centered;

  const _CompactCell(
    this.text,
    this.width, {
    this.bold = false,
    this.centered = false,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final trimmed = text?.trim();
    return SizedBox(
      width: width,
      child: Padding(
        padding: EdgeInsets.only(right: design.spacing.sm),
        child: AppText.xs(
          (trimmed != null && trimmed.isNotEmpty)
              ? trimmed
              : PerformanceFormatters.emptyDash,
          style: bold ? const TextStyle(fontWeight: FontWeight.w600) : null,
          textAlign: centered ? TextAlign.center : TextAlign.start,
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String label;
  final double width;
  final bool centered;

  const _HeaderCell(this.label, {required this.width, this.centered = false});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return SizedBox(
      width: width,
      child: Padding(
        padding: EdgeInsets.only(right: design.spacing.sm),
        child: AppText.xs(
          label,
          color: design.colors.textSecondary,
          maxLines: 2,
          textAlign: centered ? TextAlign.center : TextAlign.start,
        ),
      ),
    );
  }
}
