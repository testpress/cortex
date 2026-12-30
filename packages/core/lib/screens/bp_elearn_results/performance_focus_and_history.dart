import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'performance_filter_bar.dart';
import 'performance_formatters.dart';

class PerformanceFocusSection extends StatelessWidget {
  final List<PerformanceFocus> focusList;

  const PerformanceFocusSection({super.key, required this.focusList});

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
            label: 'Focus Areas & Improvement Plan',
            child: AppText.cardTitle('Focus Areas & Improvement Plan'),
          ),
          SizedBox(height: design.spacing.sm),
          AppText.cardCaption(
            'Prioritised subjects based on score trends and gap to target',
          ),
          SizedBox(height: design.spacing.md),
          Row(
            children: [
              _LegendDot(color: design.colors.primary, label: 'Your Score'),
              SizedBox(width: design.spacing.md),
              _LegendDot(color: design.colors.success, label: 'Top Score'),
            ],
          ),
          SizedBox(height: design.spacing.md),
          if (focusList.isEmpty)
            AppText.cardCaption('No subject focus insights available.')
          else
            ...focusList.map((f) => _FocusCardItem(focus: f)),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: design.spacing.xs),
        AppText.cardCaption(label),
      ],
    );
  }
}

class _FocusCardItem extends StatelessWidget {
  final PerformanceFocus focus;

  const _FocusCardItem({required this.focus});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final priority = (focus.priority ?? '').toLowerCase();
    final accent = switch (priority) {
      'high' => design.colors.error,
      'medium' => design.colors.warning,
      _ => design.colors.success,
    };
    final pct = (focus.percent ?? 0).clamp(0.0, 100.0);

    return Container(
      margin: EdgeInsets.only(bottom: design.spacing.md),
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
              Icon(LucideIcons.triangleAlert, size: 16, color: accent),
              SizedBox(width: design.spacing.xs),
              Expanded(
                child: AppText.cardTitle(
                  focus.displayName.isNotEmpty
                      ? focus.displayName
                      : PerformanceFormatters.emptyDash,
                ),
              ),
              if (focus.priorityLabel != null &&
                  focus.priorityLabel!.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: design.spacing.sm,
                    vertical: design.spacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: design.radius.pill,
                  ),
                  child: AppText.xxs(
                    focus.priorityLabel!,
                    color: accent,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          SizedBox(height: design.spacing.xs),
          AppText.caption(
            'Score ${PerformanceFormatters.formatScorePair(focus.avg, focus.avgMax)} (${PerformanceFormatters.formatPercent(focus.percent)})',
            color: design.colors.textSecondary,
          ),
          AppText.caption(
            'Topper Score ${PerformanceFormatters.formatScorePair(focus.topperAvg, focus.avgMax)} (${PerformanceFormatters.formatPercent(focus.topperPercent)})',
            color: design.colors.textSecondary,
          ),
          SizedBox(height: design.spacing.sm),
          Row(
            children: [
              if (focus.note != null && focus.note!.isNotEmpty)
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: design.spacing.sm,
                      vertical: design.spacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(design.radius.sm),
                      border: Border.all(color: accent.withValues(alpha: 0.25)),
                    ),
                    child: AppText.caption(
                      focus.note!,
                      color: accent,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                )
              else
                const Spacer(),
              SizedBox(width: design.spacing.md),
              SizedBox(
                width: 52,
                height: 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(52, 52),
                      painter: _FocusRingPainter(
                        fraction: pct / 100.0,
                        activeColor: accent,
                        trackColor: design.colors.surfaceVariant,
                      ),
                    ),
                    AppText.xxs(
                      PerformanceFormatters.formatPercent(pct),
                      color: accent,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (focus.points.isNotEmpty) ...[
            SizedBox(height: design.spacing.sm),
            AppText.caption(
              'Score Trend (${focus.points.length} Exams)',
              color: design.colors.textPrimary,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: design.spacing.xs),
            SizedBox(
              height: 56,
              width: double.infinity,
              child: CustomPaint(
                painter: _FocusSparklinePainter(
                  points: focus.points,
                  lineColor: accent,
                  gridColor: design.colors.border,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  final double fraction;
  final Color activeColor;
  final Color trackColor;

  _FocusRingPainter({
    required this.fraction,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 5.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * fraction.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _FocusRingPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.activeColor != activeColor;
}

class _FocusSparklinePainter extends CustomPainter {
  final List<PerformanceFocusPoint> points;
  final Color lineColor;
  final Color gridColor;

  _FocusSparklinePainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    canvas.drawRect(
      Offset.zero & size,
      gridPaint..style = PaintingStyle.stroke,
    );

    final count = points.length;
    double xFor(int i) =>
        count == 1 ? size.width / 2 : (i / (count - 1)) * size.width;
    double yFor(double pct) =>
        size.height * (1.0 - pct.clamp(0.0, 100.0) / 100.0);

    final linePath = Path();
    final fillPath = Path();
    var moved = false;

    for (var i = 0; i < count; i++) {
      final v = points[i].value;
      if (v == null) continue;
      final pt = Offset(xFor(i), yFor(v));
      if (!moved) {
        linePath.moveTo(pt.dx, pt.dy);
        fillPath.moveTo(pt.dx, size.height);
        fillPath.lineTo(pt.dx, pt.dy);
        moved = true;
      } else {
        linePath.lineTo(pt.dx, pt.dy);
        fillPath.lineTo(pt.dx, pt.dy);
      }
    }

    if (moved) {
      fillPath.lineTo(size.width, size.height);
      fillPath.close();
      canvas.drawPath(
        fillPath,
        Paint()..color = lineColor.withValues(alpha: 0.12),
      );
      canvas.drawPath(
        linePath,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      for (var i = 0; i < count; i++) {
        final v = points[i].value;
        if (v == null) continue;
        canvas.drawCircle(
          Offset(xFor(i), yFor(v)),
          3,
          Paint()..color = lineColor,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FocusSparklinePainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.lineColor != lineColor;
}

class PerformanceHistoryCard extends StatelessWidget {
  final PerformanceFiltersData? filters;
  final PerformanceCardFilter currentFilter;
  final ValueChanged<PerformanceCardFilter> onFilterChanged;
  final ValueChanged<int> onPageChanged;
  final AsyncValue<PerformanceHistoryData?> historyAsync;
  final bool isScreeningTab;

  const PerformanceHistoryCard({
    super.key,
    required this.filters,
    required this.currentFilter,
    required this.onFilterChanged,
    required this.onPageChanged,
    required this.historyAsync,
    required this.isScreeningTab,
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
            label: 'Exam History',
            child: AppText.cardTitle('Exam History'),
          ),
          SizedBox(height: design.spacing.sm),
          AppText.cardCaption('Detailed results by exam date'),
          SizedBox(height: design.spacing.md),
          PerformanceFilterBar(
            filters: filters,
            current: currentFilter,
            onChanged: onFilterChanged,
          ),
          SizedBox(height: design.spacing.md),
          historyAsync.when(
            data: (data) {
              if (data == null || data.data.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: design.spacing.md),
                  child: AppText.cardCaption(
                    'No exam history found for this selection.',
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HistoryTable(
                    rows: data.data,
                    isScreeningTab: isScreeningTab,
                  ),
                  SizedBox(height: design.spacing.sm),
                  _HistoryPagination(
                    page: data.page,
                    pages: data.pages,
                    total: data.total,
                    from: data.from,
                    to: data.to,
                    onPageChanged: onPageChanged,
                  ),
                ],
              );
            },
            loading: () => Padding(
              padding: EdgeInsets.symmetric(vertical: design.spacing.lg),
              child: const Center(child: AppLoadingIndicator()),
            ),
            error: (_, _) => AppText.body(
              'Unable to load exam history.',
              color: design.colors.error,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTable extends StatelessWidget {
  final List<PerformanceHistoryRow> rows;
  final bool isScreeningTab;

  const _HistoryTable({required this.rows, required this.isScreeningTab});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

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
              const _HistoryHeader('Date'),
              const _HistoryHeader('Exam'),
              if (isScreeningTab) const _HistoryHeader('Roll No'),
              const _HistoryHeader('PHY', centered: true),
              const _HistoryHeader('CHE', centered: true),
              const _HistoryHeader('BIO', centered: true),
              const _HistoryHeader('MAT', centered: true),
              const _HistoryHeader('APT', centered: true),
              const _HistoryHeader('DRW', centered: true),
              const _HistoryHeader('P1', centered: true),
              const _HistoryHeader('P2', centered: true),
              const _HistoryHeader('Total', centered: true),
              const _HistoryHeader('Max', centered: true),
              const _HistoryHeader('Highest', centered: true),
              const _HistoryHeader('%', centered: true),
              const _HistoryHeader('Grade', centered: true),
              const _HistoryHeader('Rank', centered: true),
              if (isScreeningTab) ...[
                const _HistoryHeader('Out Of', centered: true),
                const _HistoryHeader('Status'),
                const _HistoryHeader('Scholar'),
                const _HistoryHeader('Remarks'),
              ],
              const _HistoryHeader('Appeared', centered: true),
              const _HistoryHeader('OMR', centered: true),
              const _HistoryHeader('Result', centered: true),
            ],
          ),
          ...rows.asMap().entries.map((entry) {
            final index = entry.key;
            final row = entry.value;
            final omrUrl = row.resolvedOmrUrl;
            final grade = row.grade?.trim();
            final hasGrade = grade != null && grade.isNotEmpty && grade != '-';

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
                _HistoryCell(row.date),
                _HistoryPadding(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 180),
                    child: AppText.xs(
                      row.examName?.trim().isNotEmpty == true
                          ? row.examName!.trim()
                          : PerformanceFormatters.emptyDash,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (isScreeningTab) _HistoryCell(row.rollNo),
                _HistoryCell(
                  PerformanceFormatters.formatValue(row.physics),
                  centered: true,
                ),
                _HistoryCell(
                  PerformanceFormatters.formatValue(row.chemistry),
                  centered: true,
                ),
                _HistoryCell(
                  PerformanceFormatters.formatValue(row.biology),
                  centered: true,
                ),
                _HistoryCell(
                  PerformanceFormatters.formatValue(row.maths),
                  centered: true,
                ),
                _HistoryCell(
                  PerformanceFormatters.formatValue(row.aptitude),
                  centered: true,
                ),
                _HistoryCell(
                  PerformanceFormatters.formatValue(row.drawing),
                  centered: true,
                ),
                _HistoryCell(
                  PerformanceFormatters.formatValue(row.p1),
                  centered: true,
                ),
                _HistoryCell(
                  PerformanceFormatters.formatValue(row.p2),
                  centered: true,
                ),
                _HistoryCell(
                  PerformanceFormatters.formatNumber(row.total),
                  centered: true,
                ),
                _HistoryCell(
                  PerformanceFormatters.formatNumber(row.maxMarks),
                  centered: true,
                ),
                _HistoryCell(
                  PerformanceFormatters.formatNumber(row.highest),
                  centered: true,
                ),
                _HistoryCell(
                  row.percent != null
                      ? PerformanceFormatters.formatNumber(row.percent)
                      : PerformanceFormatters.emptyDash,
                  centered: true,
                ),
                _HistoryPadding(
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
                _HistoryCell(
                  row.rank != null && row.rank! > 0
                      ? '${row.rank}'
                      : PerformanceFormatters.emptyDash,
                  centered: true,
                ),
                if (isScreeningTab) ...[
                  _HistoryCell(row.outOf, centered: true),
                  _HistoryCell(row.eStatus),
                  _HistoryCell(row.scholarEarn),
                  _HistoryPadding(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: AppText.xs(
                        row.remarks?.trim().isNotEmpty == true
                            ? row.remarks!.trim()
                            : PerformanceFormatters.emptyDash,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                _HistoryCell(
                  row.appeared != null && row.appeared! > 0
                      ? '${row.appeared}'
                      : PerformanceFormatters.emptyDash,
                  centered: true,
                ),
                _HistoryPadding(
                  child: omrUrl != null
                      ? Align(
                          alignment: Alignment.center,
                          child: _CompactTableAction(
                            label: 'OMR',
                            onTap: () => _openOmr(context, omrUrl),
                          ),
                        )
                      : AppText.xs(
                          PerformanceFormatters.emptyDash,
                          textAlign: TextAlign.center,
                        ),
                ),
                _HistoryPadding(
                  child: row.hasAnswerBreakdown
                      ? Align(
                          alignment: Alignment.center,
                          child: _CompactTableAction(
                            label: 'View',
                            onTap: () => _showBreakdownDialog(context, row),
                          ),
                        )
                      : AppText.xs(
                          PerformanceFormatters.emptyDash,
                          textAlign: TextAlign.center,
                        ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Future<void> _openOmr(BuildContext context, String rawUrl) async {
    final fullUrl = PerformanceFormatters.resolveOmrFullUrl(rawUrl);
    final uri = Uri.tryParse(fullUrl);
    if (uri == null) {
      AppToast.show(
        context,
        message: 'Unable to open OMR sheet.',
        isError: true,
      );
      return;
    }
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      AppToast.show(
        context,
        message: 'Unable to open OMR sheet.',
        isError: true,
      );
    }
  }

  Future<void> _showBreakdownDialog(
    BuildContext context,
    PerformanceHistoryRow row,
  ) {
    final design = Design.of(context);
    final duration = MotionPreferences.duration(context, design.motion.normal);
    const title = 'Exam Result Details';

    return showGeneralDialog<void>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: true,
      barrierLabel: title,
      barrierColor: design.colors.overlay,
      transitionDuration: duration,
      pageBuilder: (dialogContext, _, _) => DesignProvider(
        config: design,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(design.spacing.lg),
            child: ClipRRect(
              borderRadius: design.radius.card,
              child: Container(
                constraints: const BoxConstraints(maxHeight: 500),
                decoration: BoxDecoration(
                  color: design.colors.card,
                  borderRadius: design.radius.card,
                  boxShadow: design.shadows.floating,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: design.colors.textPrimary,
                      padding: EdgeInsets.fromLTRB(
                        design.spacing.md,
                        design.spacing.sm,
                        design.spacing.xs,
                        design.spacing.sm,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.lightbulb,
                            size: 18,
                            color: design.colors.accent2,
                          ),
                          SizedBox(width: design.spacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppSemantics.header(
                                  label: title,
                                  child: AppText.cardTitle(
                                    title,
                                    color: design.colors.textInverse,
                                  ),
                                ),
                                AppText.xs(
                                  'Correct / Incorrect Answer Breakdown',
                                  color: design.colors.textInverse.withValues(
                                    alpha: 0.72,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppSemantics.button(
                            label: 'Close',
                            onTap: () => Navigator.of(dialogContext).pop(),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => Navigator.of(dialogContext).pop(),
                              child: SizedBox(
                                width: 48,
                                height: 48,
                                child: Icon(
                                  LucideIcons.x,
                                  size: 18,
                                  color: design.colors.textInverse,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(design.spacing.md),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _MetricBox(
                                    label: 'Right Answers',
                                    value: row.eRight,
                                    accent: design.colors.success,
                                  ),
                                ),
                                SizedBox(width: design.spacing.xs),
                                Expanded(
                                  child: _MetricBox(
                                    label: 'Wrong Answers',
                                    value: row.eWrong,
                                    accent: design.colors.error,
                                  ),
                                ),
                                SizedBox(width: design.spacing.xs),
                                Expanded(
                                  child: _MetricBox(
                                    label: 'Total Answered',
                                    value: row.eAnswer,
                                    accent: design.colors.accent2,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: design.spacing.sm),
                            Row(
                              children: [
                                Expanded(
                                  child: _MetricBox(
                                    label: 'Unanswered',
                                    value: row.eUnanswered,
                                    accent: design.colors.warning,
                                  ),
                                ),
                                SizedBox(width: design.spacing.xs),
                                Expanded(
                                  child: _MetricBox(
                                    label: 'Cancelled',
                                    value: row.eCancelled,
                                    accent: design.colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: design.spacing.md),
                            Container(
                              padding: EdgeInsets.all(design.spacing.md),
                              decoration: BoxDecoration(
                                color: design.colors.card,
                                borderRadius: BorderRadius.circular(
                                  design.radius.md,
                                ),
                                border: Border.all(color: design.colors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText.labelSmall(
                                    'Incorrect Question Numbers',
                                    color: design.colors.textPrimary,
                                  ),
                                  SizedBox(height: design.spacing.sm),
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(design.spacing.sm),
                                    decoration: BoxDecoration(
                                      color: design.colors.error.withValues(
                                        alpha: 0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        design.radius.sm,
                                      ),
                                    ),
                                    child: AppText.xs(
                                      (row.eIncorrect != null &&
                                              row.eIncorrect!.trim().isNotEmpty)
                                          ? row.eIncorrect!.trim()
                                          : PerformanceFormatters.emptyDash,
                                      color: design.colors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryPadding extends StatelessWidget {
  final Widget child;

  const _HistoryPadding({required this.child});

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

class _HistoryCell extends StatelessWidget {
  final String? text;
  final bool centered;

  const _HistoryCell(this.text, {this.centered = false});

  @override
  Widget build(BuildContext context) {
    final trimmed = text?.trim();
    return _HistoryPadding(
      child: AppText.xs(
        (trimmed != null && trimmed.isNotEmpty)
            ? trimmed
            : PerformanceFormatters.emptyDash,
        textAlign: centered ? TextAlign.center : TextAlign.start,
      ),
    );
  }
}

class _HistoryHeader extends StatelessWidget {
  final String label;
  final bool centered;

  const _HistoryHeader(this.label, {this.centered = false});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return _HistoryPadding(
      child: AppText.xs(
        label,
        color: design.colors.textSecondary,
        maxLines: 2,
        textAlign: centered ? TextAlign.center : TextAlign.start,
      ),
    );
  }
}

class _CompactTableAction extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _CompactTableAction({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return AppSemantics.button(
      label: label,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(
            child: Container(
              height: 28,
              padding: EdgeInsets.symmetric(horizontal: design.spacing.sm),
              decoration: BoxDecoration(
                color: design.colors.card,
                borderRadius: BorderRadius.circular(design.radius.sm),
                border: Border.all(color: design.colors.border),
              ),
              alignment: Alignment.center,
              child: AppText.labelSmall(label, color: design.colors.onCard),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  final String label;
  final String? value;
  final Color accent;

  const _MetricBox({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final display = (value != null && value!.trim().isNotEmpty)
        ? value!.trim()
        : PerformanceFormatters.emptyDash;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: design.spacing.xs,
        vertical: design.spacing.sm,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(design.radius.md),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText.xxs(
            label,
            color: accent,
            style: const TextStyle(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: design.spacing.xs),
          AppText.title(display, color: accent, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _HistoryPagination extends StatelessWidget {
  final int page;
  final int pages;
  final int total;
  final int? from;
  final int? to;
  final ValueChanged<int> onPageChanged;

  const _HistoryPagination({
    required this.page,
    required this.pages,
    required this.total,
    required this.from,
    required this.to,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final safePages = pages < 1 ? 1 : pages;
    final rangeText = (from != null && to != null && total > 0)
        ? 'Showing $from-$to of $total'
        : 'Page $page of $safePages';

    return Padding(
      padding: EdgeInsets.only(top: design.spacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: AppText.cardCaption(
              rangeText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: design.spacing.sm),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PaginationNavChip(
                label: 'Previous',
                enabled: page > 1,
                onTap: () => onPageChanged(page - 1),
              ),
              SizedBox(width: design.spacing.xs),
              Semantics(
                label: 'Current page $page of $safePages',
                child: ExcludeSemantics(
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: design.spacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: design.colors.primary,
                      borderRadius: BorderRadius.circular(design.radius.sm),
                    ),
                    alignment: Alignment.center,
                    child: AppText.labelSmall(
                      '$page',
                      color: design.colors.onPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(width: design.spacing.xs),
              _PaginationNavChip(
                label: 'Next',
                enabled: page < safePages,
                onTap: () => onPageChanged(page + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaginationNavChip extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _PaginationNavChip({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return AppSemantics.button(
      label: label,
      enabled: enabled,
      onTap: enabled ? onTap : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(
            child: Container(
              height: 32,
              padding: EdgeInsets.symmetric(horizontal: design.spacing.sm),
              decoration: BoxDecoration(
                color: design.colors.card,
                borderRadius: BorderRadius.circular(design.radius.sm),
                border: Border.all(color: design.colors.border),
              ),
              alignment: Alignment.center,
              child: AppText.labelSmall(
                label,
                color: enabled
                    ? design.colors.onCard
                    : design.colors.textTertiary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
