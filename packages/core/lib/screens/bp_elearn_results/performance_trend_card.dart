import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'performance_filter_bar.dart';
import 'performance_formatters.dart';

class PerformanceTrendCard extends StatefulWidget {
  final PerformanceFiltersData? filters;
  final PerformanceCardFilter currentFilter;
  final ValueChanged<PerformanceCardFilter> onFilterChanged;
  final AsyncValue<PerformanceDashboardData?> dashboardAsync;

  const PerformanceTrendCard({
    super.key,
    required this.filters,
    required this.currentFilter,
    required this.onFilterChanged,
    required this.dashboardAsync,
  });

  @override
  State<PerformanceTrendCard> createState() => _PerformanceTrendCardState();
}

class _PerformanceTrendCardState extends State<PerformanceTrendCard> {
  int? _selectedIndex;
  bool _showDataPoints = false;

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
            label: 'Score Trajectory Trend',
            child: AppText.cardTitle('Score Trajectory Trend'),
          ),
          SizedBox(height: design.spacing.sm),
          AppText.cardCaption('Y-axis: percentage of marks (0 - 100%)'),
          SizedBox(height: design.spacing.md),
          Row(
            children: [
              _LegendItem(color: design.colors.primary, label: 'Your Score'),
              SizedBox(width: design.spacing.md),
              _LegendItem(color: design.colors.success, label: 'Topper Mark'),
            ],
          ),
          SizedBox(height: design.spacing.md),
          PerformanceFilterBar(
            filters: widget.filters,
            current: widget.currentFilter,
            onChanged: (next) {
              setState(() => _selectedIndex = null);
              widget.onFilterChanged(next);
            },
          ),
          SizedBox(height: design.spacing.md),
          widget.dashboardAsync.when(
            data: (data) {
              final trend = data?.trend;
              if (trend == null || trend.labels.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: design.spacing.lg),
                  child: Center(
                    child: AppText.cardCaption(
                      'No trend data available for this selection.',
                    ),
                  ),
                );
              }
              return _buildChart(context, trend);
            },
            loading: () => Padding(
              padding: EdgeInsets.symmetric(vertical: design.spacing.xl),
              child: const Center(child: AppLoadingIndicator()),
            ),
            error: (err, _) => Padding(
              padding: EdgeInsets.symmetric(vertical: design.spacing.md),
              child: AppText.body(
                'Unable to load score trend.',
                color: design.colors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(BuildContext context, PerformanceTrend trend) {
    final design = Design.of(context);
    final count = trend.labels.length;
    final safeIdx = (_selectedIndex != null && _selectedIndex! < count)
        ? _selectedIndex!
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSemantics.container(
          label:
              'Score Trajectory Trend chart showing $count exam${count == 1 ? '' : 's'}',
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onTapDown: (details) {
                  if (count == 0) return;
                  const leftPad = 36.0;
                  const rightPad = 12.0;
                  final plotW = (constraints.maxWidth - leftPad - rightPad)
                      .clamp(1.0, 10000.0);
                  final dx = (details.localPosition.dx - leftPad).clamp(
                    0.0,
                    plotW,
                  );
                  final idx = count == 1
                      ? 0
                      : ((dx / plotW) * (count - 1)).round().clamp(
                          0,
                          count - 1,
                        );
                  setState(() => _selectedIndex = idx);
                },
                child: SizedBox(
                  height: 200,
                  width: constraints.maxWidth,
                  child: CustomPaint(
                    painter: _TrendLineChartPainter(
                      labels: trend.labels,
                      studentValues: trend.student,
                      topperValues: trend.topper,
                      selectedIndex: safeIdx,
                      studentColor: design.colors.primary,
                      topperColor: design.colors.success,
                      gridColor: design.colors.border,
                      labelColor: design.colors.textSecondary,
                      surfaceColor: design.colors.card,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (safeIdx != null) ...[
          SizedBox(height: design.spacing.sm),
          _TrendPointTooltip(
            label: trend.labels[safeIdx],
            studentPct: safeIdx < trend.student.length
                ? trend.student[safeIdx]
                : null,
            topperPct: safeIdx < trend.topper.length
                ? trend.topper[safeIdx]
                : null,
            meta: safeIdx < trend.meta.length ? trend.meta[safeIdx] : null,
          ),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (safeIdx == null)
              Expanded(
                child: AppText.cardCaption(
                  'Tap a point on the chart to inspect exam marks.',
                ),
              )
            else
              const Spacer(),
            AppSemantics.button(
              label: _showDataPoints ? 'Hide data points' : 'Show data points',
              onTap: () => setState(() => _showDataPoints = !_showDataPoints),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _showDataPoints = !_showDataPoints),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  child: Center(
                    child: AppText.xs(
                      _showDataPoints ? 'Hide points' : 'View points',
                      color: design.colors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_showDataPoints) ...[
          SizedBox(height: design.spacing.xs),
          for (var i = 0; i < count; i++)
            Padding(
              padding: EdgeInsets.only(bottom: design.spacing.xs),
              child: _TrendPointTooltip(
                label: trend.labels[i],
                studentPct: i < trend.student.length ? trend.student[i] : null,
                topperPct: i < trend.topper.length ? trend.topper[i] : null,
                meta: i < trend.meta.length ? trend.meta[i] : null,
              ),
            ),
        ],
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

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

class _TrendPointTooltip extends StatelessWidget {
  final String label;
  final double? studentPct;
  final double? topperPct;
  final PerformanceTrendMeta? meta;

  const _TrendPointTooltip({
    required this.label,
    required this.studentPct,
    required this.topperPct,
    required this.meta,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(design.spacing.sm),
      decoration: BoxDecoration(
        color: design.colors.surfaceVariant,
        borderRadius: BorderRadius.circular(design.radius.sm),
        border: Border.all(color: design.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText.label(
            meta?.examName?.isNotEmpty == true
                ? '${meta!.examName!} ($label)'
                : label,
            color: design.colors.textPrimary,
          ),
          SizedBox(height: design.spacing.xs),
          Row(
            children: [
              AppText.caption(
                'You: ${PerformanceFormatters.formatPercent(studentPct)}'
                '${meta?.mark != null ? ' (${PerformanceFormatters.formatScorePair(meta!.mark, meta?.max)})' : ''}',
                color: design.colors.primary,
              ),
              SizedBox(width: design.spacing.md),
              AppText.caption(
                'Topper: ${PerformanceFormatters.formatPercent(topperPct)}'
                '${meta?.topper != null ? ' (${PerformanceFormatters.formatScorePair(meta!.topper, meta?.max)})' : ''}',
                color: design.colors.success,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrendLineChartPainter extends CustomPainter {
  final List<String> labels;
  final List<double?> studentValues;
  final List<double?> topperValues;
  final int? selectedIndex;
  final Color studentColor;
  final Color topperColor;
  final Color gridColor;
  final Color labelColor;
  final Color surfaceColor;

  _TrendLineChartPainter({
    required this.labels,
    required this.studentValues,
    required this.topperValues,
    required this.selectedIndex,
    required this.studentColor,
    required this.topperColor,
    required this.gridColor,
    required this.labelColor,
    required this.surfaceColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 36.0;
    const rightPad = 12.0;
    const topPad = 12.0;
    const bottomPad = 24.0;

    final plotW = math.max(1.0, size.width - leftPad - rightPad);
    final plotH = math.max(1.0, size.height - topPad - bottomPad);

    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.6)
      ..strokeWidth = 1;

    // Horizontal grid lines at 0, 20, 40, 60, 80, 100
    for (final pct in [0, 20, 40, 60, 80, 100]) {
      final y = topPad + plotH * (1.0 - pct / 100.0);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + plotW, y),
        gridPaint,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: '$pct%',
          style: TextStyle(color: labelColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    final count = labels.length;
    if (count == 0) return;

    double xFor(int i) =>
        count == 1 ? leftPad + plotW / 2 : leftPad + (i / (count - 1)) * plotW;

    double yFor(double pct) =>
        topPad + plotH * (1.0 - pct.clamp(0.0, 100.0) / 100.0);

    // Draw X labels (up to 4 evenly spaced)
    final step = math.max(1, (count / 4).ceil());
    for (var i = 0; i < count; i += step) {
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(color: labelColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = (xFor(i) - tp.width / 2).clamp(leftPad, size.width - tp.width);
      tp.paint(canvas, Offset(x, topPad + plotH + 6));
    }

    if (selectedIndex != null && selectedIndex! < count) {
      final sx = xFor(selectedIndex!);
      canvas.drawLine(
        Offset(sx, topPad),
        Offset(sx, topPad + plotH),
        Paint()
          ..color = studentColor.withValues(alpha: 0.35)
          ..strokeWidth = 1.2,
      );
    }

    _drawSeries(canvas, topperValues, topperColor, xFor, yFor);
    _drawSeries(canvas, studentValues, studentColor, xFor, yFor);
  }

  void _drawSeries(
    Canvas canvas,
    List<double?> values,
    Color color,
    double Function(int) xFor,
    double Function(double) yFor,
  ) {
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    var hasMoved = false;
    for (var i = 0; i < labels.length && i < values.length; i++) {
      final val = values[i];
      if (val == null) {
        hasMoved = false;
        continue;
      }
      final pt = Offset(xFor(i), yFor(val));
      if (!hasMoved) {
        path.moveTo(pt.dx, pt.dy);
        hasMoved = true;
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(path, linePaint);

    final dotFill = Paint()..color = color;
    final dotStroke = Paint()
      ..color = surfaceColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var i = 0; i < labels.length && i < values.length; i++) {
      final val = values[i];
      if (val == null) continue;
      final pt = Offset(xFor(i), yFor(val));
      final radius = i == selectedIndex ? 5.0 : 3.5;
      canvas.drawCircle(pt, radius, dotFill);
      canvas.drawCircle(pt, radius, dotStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendLineChartPainter oldDelegate) {
    return oldDelegate.labels != labels ||
        oldDelegate.studentValues != studentValues ||
        oldDelegate.topperValues != topperValues ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.studentColor != studentColor ||
        oldDelegate.topperColor != topperColor;
  }
}
