import '../../../data/config/app_config.dart';
import '../../../data/integrations/bp_elearn/models/bp_elearn_performance_dto.dart';

class PerformanceFormatters {
  PerformanceFormatters._();

  static const String defaultSubjectKey = 'totalmarks';
  static const String emptyDash = '-';

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static String monthName(int month) {
    if (month < 1 || month > 12) return month.toString();
    return _monthNames[month - 1];
  }

  static String formatNumber(double? value, {int decimals = 1}) {
    if (value == null) return emptyDash;
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(decimals);
  }

  static String formatScorePair(double? score, double? max) {
    if (score == null) return emptyDash;
    final s = formatNumber(score);
    if (max == null || max <= 0) return s;
    return '$s / ${formatNumber(max)}';
  }

  static String formatPercent(double? value) {
    if (value == null) return emptyDash;
    return '${formatNumber(value)}%';
  }

  static String formatValue(PerformanceValue? value) {
    if (value == null) return emptyDash;
    if (value.numeric != null) return formatNumber(value.numeric);
    final raw = value.raw?.trim();
    return (raw != null && raw.isNotEmpty) ? raw : emptyDash;
  }

  static String formatRank(int? rank, int? outOf) {
    if (rank == null || rank <= 0) return emptyDash;
    if (outOf == null || outOf <= 0) return '#$rank';
    return '#$rank / $outOf';
  }

  static String resolveOmrFullUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final base = AppConfig.apiBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final path = trimmed.replaceAll(RegExp(r'^/+'), '');
    if (base.isEmpty) return trimmed;
    return '$base/$path';
  }
}
