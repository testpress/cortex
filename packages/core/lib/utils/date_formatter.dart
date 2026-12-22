import 'package:intl/intl.dart';

class DateFormatter {
  static String formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays >= 365) {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    } else if (difference.inDays >= 30) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else if (difference.inDays >= 7) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    } else if (difference.inDays >= 1) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours >= 1) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hr' : 'hrs'} ago';
    } else if (difference.inMinutes >= 1) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'min' : 'mins'} ago';
    } else {
      return 'just now';
    }
  }

  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date.toLocal());
  }

  static String formatFullDate(DateTime date, {String? locale}) {
    return DateFormat('dd MMM yyyy', locale).format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  /// Formats an API date or timestamp for a date-only label.
  static String? formatApiDate(String? value, {String? locale}) {
    final date = _parseLocalDate(value);
    return date == null ? null : formatFullDate(date, locale: locale);
  }

  /// Formats an API timestamp as a local date and time.
  static String? formatApiDateTime(String? value) {
    final date = _parseLocalDate(value);
    return date == null ? null : formatDateTime(date);
  }

  /// Formats a local date and time when the API timestamp is still in the future.
  static String? formatFutureApiDateTime(String? value) {
    final date = _parseLocalDate(value);
    return date != null && date.isAfter(DateTime.now())
        ? formatDateTime(date)
        : null;
  }

  /// Formats a start date string into "dd MMM yyyy, hh.mm a" (e.g., "10 Aug 2026, 11.38 AM").
  static String? formatStartDateTime(String? startStr) {
    final date = _parseLocalDate(startStr);
    return date == null
        ? null
        : DateFormat('dd MMM yyyy, hh.mm a').format(date);
  }

  static DateTime? _parseLocalDate(String? value) =>
      value == null ? null : DateTime.tryParse(value.trim())?.toLocal();
}
