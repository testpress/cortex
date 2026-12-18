import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Formatting utilities for custom exam history dates, remaining time, and labels.
class CustomExamHistoryFormatter {
  const CustomExamHistoryFormatter._();

  static const List<String> _difficultyOrder = [
    'Very Easy',
    'Easy',
    'Medium',
    'Hard',
    'Very Hard',
  ];

  /// Returns sorted unique difficulty labels across an attempt's questionnaires.
  static List<String> uniqueDifficulties(CustomExamAttemptDto item) {
    final set = <String>{};
    for (final q in item.questionnaires) {
      set.addAll(q.difficultyLevel);
    }
    final list = set.toList();
    list.sort((a, b) {
      final idxA = _difficultyOrder.indexOf(a);
      final idxB = _difficultyOrder.indexOf(b);
      return (idxA != -1 && idxB != -1) ? idxA.compareTo(idxB) : a.compareTo(b);
    });
    return list;
  }

  /// Returns unique question types across an attempt's questionnaires.
  static List<String> uniqueQuestionTypes(CustomExamAttemptDto item) {
    final set = <String>{};
    for (final q in item.questionnaires) {
      set.addAll(q.questionTypes);
    }
    return set.toList();
  }

  /// Formats the attempt metadata summary (question count, difficulties, optional types).
  static String formatMeta(
    CustomExamAttemptDto item, {
    bool withTypes = false,
  }) {
    final diffs = uniqueDifficulties(item).join(', ');
    final base = diffs.isNotEmpty
        ? '${item.calculatedTotalQuestions} questions · $diffs'
        : '${item.calculatedTotalQuestions} questions';
    if (!withTypes) return base;
    final types = uniqueQuestionTypes(item).join(', ');
    return types.isNotEmpty ? '$base · $types' : base;
  }

  /// Resolves the localized display title for an attempt.
  static String resolveTitle(AppLocalizations l10n, String title) {
    return title.isNotEmpty ? title : l10n.customExamTitle;
  }

  /// Resolves the localized display group header for an attempt, deriving a
  /// time-based bucket from [item.date] when [item.group] is empty.
  static String resolveGroup(
    AppLocalizations l10n,
    CustomExamAttemptDto item, {
    String? locale,
    DateTime? now,
  }) {
    if (item.group != null && item.group!.isNotEmpty) return item.group!;
    if (item.isRunning) return l10n.customExamHistoryGroupInProgress;

    final parsed = DateTime.tryParse(item.date?.trim() ?? '');
    if (parsed == null) return l10n.customExamHistoryGroupThisWeek;

    final local = parsed.toLocal();
    final current = now ?? DateTime.now();
    final currentDay = DateTime(current.year, current.month, current.day);
    final itemDay = DateTime(local.year, local.month, local.day);
    final diffDays = currentDay.difference(itemDay).inDays;

    if (diffDays <= 6) {
      return l10n.customExamHistoryGroupThisWeek;
    }
    if (local.year == current.year && local.month == current.month) {
      final monthName = DateFormat('MMMM', locale).format(local);
      return l10n.customExamHistoryGroupEarlierInMonth(monthName);
    }
    return DateFormat('MMMM yyyy', locale).format(local);
  }

  /// Formats [item.date] using the active [BuildContext] locale and [AppLocalizations].
  static String formatItemDate(
    BuildContext context,
    CustomExamAttemptDto item,
  ) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return formatDate(
      item.date,
      isRunning: item.isRunning,
      locale: locale,
      formatToday: l10n.customExamHistoryTodayTime,
      formatYesterday: l10n.customExamHistoryYesterdayTime,
    );
  }

  /// Formats date for display in custom exam attempt cards.
  ///
  /// For Running attempts: "today, 3:40 PM", "yesterday, 7:15 PM", or "26 Nov, 1:59 PM".
  /// For Completed attempts: "25 Nov" (or "dd MMM" / "dd MMM yyyy" if different year).
  /// If [rawDate] is already formatted (not ISO 8601), it is returned as is.
  static String formatDate(
    String? rawDate, {
    required bool isRunning,
    String? locale,
    String Function(String time)? formatToday,
    String Function(String time)? formatYesterday,
    DateTime? now,
  }) {
    if (rawDate == null || rawDate.trim().isEmpty) return '';

    final trimmed = rawDate.trim();
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null) {
      // Already formatted (e.g. from mock data or pre-formatted string)
      return trimmed;
    }

    final local = parsed.toLocal();
    final current = now ?? DateTime.now();

    if (isRunning) {
      final isToday =
          local.year == current.year &&
          local.month == current.month &&
          local.day == current.day;

      final yesterday = current.subtract(const Duration(days: 1));
      final isYesterday =
          local.year == yesterday.year &&
          local.month == yesterday.month &&
          local.day == yesterday.day;

      final timeStr = DateFormat('h:mm a', locale).format(local);

      if (isToday) {
        return formatToday != null ? formatToday(timeStr) : 'today, $timeStr';
      } else if (isYesterday) {
        return formatYesterday != null
            ? formatYesterday(timeStr)
            : 'yesterday, $timeStr';
      } else if (local.year == current.year) {
        return DateFormat('dd MMM, h:mm a', locale).format(local);
      } else {
        return DateFormat('dd MMM yyyy, h:mm a', locale).format(local);
      }
    } else {
      if (local.year == current.year) {
        return DateFormat('dd MMM', locale).format(local);
      } else {
        return DateFormat('dd MMM yyyy', locale).format(local);
      }
    }
  }

  /// Formats remaining time (e.g. "00:18:32" or "1112" seconds -> "18:32").
  /// Returns empty string if duration is null, empty, or non-positive.
  static String formatRemainingTime(String? rawTime) {
    if (rawTime == null || rawTime.trim().isEmpty) return '';

    final trimmed = rawTime.trim();

    // If it's already "mm:ss" or "hh:mm:ss"
    if (trimmed.contains(':')) {
      final parts = trimmed.split(':');
      if (parts.length == 3) {
        final hours = int.tryParse(parts[0]) ?? 0;
        final minutes = int.tryParse(parts[1]) ?? 0;
        final seconds = int.tryParse(parts[2]) ?? 0;
        if (hours > 0) {
          final hStr = hours.toString().padLeft(2, '0');
          final mStr = minutes.toString().padLeft(2, '0');
          final sStr = seconds.toString().padLeft(2, '0');
          return '$hStr:$mStr:$sStr';
        } else {
          final mStr = minutes.toString().padLeft(2, '0');
          final sStr = seconds.toString().padLeft(2, '0');
          return '$mStr:$sStr';
        }
      }
      return trimmed;
    }

    // Try parsing total seconds (number)
    final secondsTotal =
        int.tryParse(trimmed) ?? double.tryParse(trimmed)?.toInt();
    if (secondsTotal != null && secondsTotal > 0) {
      final hours = secondsTotal ~/ 3600;
      final minutes = (secondsTotal % 3600) ~/ 60;
      final seconds = secondsTotal % 60;

      if (hours > 0) {
        final hStr = hours.toString().padLeft(2, '0');
        final mStr = minutes.toString().padLeft(2, '0');
        final sStr = seconds.toString().padLeft(2, '0');
        return '$hStr:$mStr:$sStr';
      } else {
        final mStr = minutes.toString().padLeft(2, '0');
        final sStr = seconds.toString().padLeft(2, '0');
        return '$mStr:$sStr';
      }
    }

    return trimmed;
  }
}
