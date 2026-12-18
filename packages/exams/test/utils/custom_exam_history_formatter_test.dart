import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:exams/utils/custom_exam_history_formatter.dart';

void main() {
  setUpAll(() async {
    await LocalizationProvider.initializeDateFormatting();
  });

  group('CustomExamHistoryFormatter.formatDate', () {
    final fixedNow = DateTime(2026, 11, 26, 17, 0, 0);

    test('preserves already formatted strings', () {
      expect(
        CustomExamHistoryFormatter.formatDate(
          'Today, 3:40 PM',
          isRunning: true,
        ),
        'Today, 3:40 PM',
      );
      expect(
        CustomExamHistoryFormatter.formatDate('25 Nov', isRunning: false),
        '25 Nov',
      );
    });

    test('formats running attempt on today as today, h:mm a', () {
      const isoToday = '2026-11-26T15:40:00';
      final formatted = CustomExamHistoryFormatter.formatDate(
        isoToday,
        isRunning: true,
        now: fixedNow,
      );
      expect(formatted, 'today, 3:40 PM');
    });

    test('formats running attempt on yesterday as yesterday, h:mm a', () {
      const isoYesterday = '2026-11-25T19:15:00';
      final formatted = CustomExamHistoryFormatter.formatDate(
        isoYesterday,
        isRunning: true,
        now: fixedNow,
      );
      expect(formatted, 'yesterday, 7:15 PM');
    });

    test('formats running attempt older in current year as dd MMM, h:mm a', () {
      const isoOlder = '2026-10-15T10:30:00';
      final formatted = CustomExamHistoryFormatter.formatDate(
        isoOlder,
        isRunning: true,
        now: fixedNow,
      );
      expect(formatted, '15 Oct, 10:30 AM');
    });

    test('formats completed attempt as dd MMM in same year', () {
      const isoCompleted = '2026-11-25T11:37:42.893935+05:30';
      final formatted = CustomExamHistoryFormatter.formatDate(
        isoCompleted,
        isRunning: false,
        now: fixedNow,
      );
      expect(formatted, '25 Nov');
    });

    test('formats completed attempt with year when different year', () {
      const isoPastYear = '2025-11-25T11:37:42';
      final formatted = CustomExamHistoryFormatter.formatDate(
        isoPastYear,
        isRunning: false,
        now: fixedNow,
      );
      expect(formatted, '25 Nov 2025');
    });

    test('handles null or empty gracefully', () {
      expect(CustomExamHistoryFormatter.formatDate(null, isRunning: true), '');
      expect(CustomExamHistoryFormatter.formatDate('', isRunning: false), '');
    });

    test('uses localized formatToday and formatYesterday callbacks', () {
      expect(
        CustomExamHistoryFormatter.formatDate(
          '2026-11-26T15:40:00',
          isRunning: true,
          locale: 'en',
          formatToday: (t) => 'hoy, $t',
          now: fixedNow,
        ),
        'hoy, 3:40 PM',
      );
      expect(
        CustomExamHistoryFormatter.formatDate(
          '2026-11-25T19:15:00',
          isRunning: true,
          locale: 'en',
          formatYesterday: (t) => 'ayer, $t',
          now: fixedNow,
        ),
        'ayer, 7:15 PM',
      );
    });
  });

  group('CustomExamHistoryFormatter.formatRemainingTime', () {
    test('normalizes 3-part hh:mm:ss with 0 hours to mm:ss', () {
      expect(
        CustomExamHistoryFormatter.formatRemainingTime('00:18:32'),
        '18:32',
      );
      expect(
        CustomExamHistoryFormatter.formatRemainingTime('01:15:30'),
        '01:15:30',
      );
    });

    test('preserves mm:ss', () {
      expect(CustomExamHistoryFormatter.formatRemainingTime('18:32'), '18:32');
    });

    test('parses total seconds into mm:ss or hh:mm:ss', () {
      expect(CustomExamHistoryFormatter.formatRemainingTime('1112'), '18:32');
      expect(
        CustomExamHistoryFormatter.formatRemainingTime('3661'),
        '01:01:01',
      );
    });

    test('handles null or empty gracefully', () {
      expect(CustomExamHistoryFormatter.formatRemainingTime(null), '');
      expect(CustomExamHistoryFormatter.formatRemainingTime(''), '');
    });
  });

  group('CustomExamHistoryFormatter.resolveGroup', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final fixedNow = DateTime(2026, 11, 26, 17, 0, 0);

    test('returns explicit group when present', () {
      const dto = CustomExamAttemptDto(
        id: 1,
        title: 'Test',
        state: 'Completed',
        group: 'Custom Group',
      );
      expect(
        CustomExamHistoryFormatter.resolveGroup(l10n, dto),
        'Custom Group',
      );
    });

    test('derives In progress for running attempts when group is empty', () {
      const dto = CustomExamAttemptDto(
        id: 1,
        title: 'Test',
        state: 'Running',
        date: '2026-11-26T15:00:00',
      );
      expect(
        CustomExamHistoryFormatter.resolveGroup(l10n, dto, now: fixedNow),
        'In progress',
      );
    });

    test('derives This week, Earlier in Month, and Month Year from date', () {
      const thisWeek = CustomExamAttemptDto(
        id: 1,
        title: 'A',
        state: 'Completed',
        date: '2026-11-22T10:00:00',
      );
      const earlierInMonth = CustomExamAttemptDto(
        id: 2,
        title: 'B',
        state: 'Completed',
        date: '2026-11-05T10:00:00',
      );
      const olderMonth = CustomExamAttemptDto(
        id: 3,
        title: 'C',
        state: 'Completed',
        date: '2026-10-15T10:00:00',
      );

      expect(
        CustomExamHistoryFormatter.resolveGroup(
          l10n,
          thisWeek,
          locale: 'en',
          now: fixedNow,
        ),
        'This week',
      );
      expect(
        CustomExamHistoryFormatter.resolveGroup(
          l10n,
          earlierInMonth,
          locale: 'en',
          now: fixedNow,
        ),
        'Earlier in November',
      );
      expect(
        CustomExamHistoryFormatter.resolveGroup(
          l10n,
          olderMonth,
          locale: 'en',
          now: fixedNow,
        ),
        'October 2026',
      );
    });
  });

  group('CustomExamHistoryFormatter.formatMeta', () {
    test('formats question count, sorted difficulties, and optional types', () {
      const dto = CustomExamAttemptDto(
        id: 1,
        title: 'Test',
        state: 'Completed',
        questionnaires: [
          CustomExamQuestionnaireDto(
            noOfQuestions: 20,
            difficultyLevel: ['Hard', 'Easy'],
            questionTypes: ['MCQ'],
          ),
          CustomExamQuestionnaireDto(
            noOfQuestions: 10,
            difficultyLevel: ['Medium'],
            questionTypes: ['Short Answer'],
          ),
        ],
      );

      expect(
        CustomExamHistoryFormatter.formatMeta(dto),
        '30 questions · Easy, Medium, Hard',
      );
      expect(
        CustomExamHistoryFormatter.formatMeta(dto, withTypes: true),
        '30 questions · Easy, Medium, Hard · MCQ, Short Answer',
      );
    });
  });
}
