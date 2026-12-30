import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:core/data/integrations/bp_elearn/bp_elearn_exam_api_service.dart';
import 'package:core/data/integrations/bp_elearn/bp_elearn_exam_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePerformanceRepository extends BPElearnExamRepository {
  _FakePerformanceRepository()
    : super(BPElearnExamApiService(Dio(), apiKey: 'test-key'));

  @override
  Future<PerformanceFiltersData> getPerformanceFilters({
    required String studentNo,
    String? type,
    dynamic year,
  }) async {
    return PerformanceFiltersData(
      types: const ['Model', 'Weekly', 'Screening Test'],
      type: type ?? 'Model',
      years: const [2026, 2025],
      year: const PerformanceValue(raw: '2026', numeric: 2026),
      subjects: const {'physics': 'PHY', 'chemistry': 'CHE'},
      months: const [3, 4],
      pageSize: 5,
    );
  }

  @override
  Future<PerformanceOverviewData> getPerformanceOverview({
    required String studentNo,
    String? type,
    int? year,
    int? month,
    String? subject,
  }) async {
    if ((type ?? '').toLowerCase().contains('screen')) {
      return PerformanceOverviewData(
        history: PerformanceHistoryData(
          total: 1,
          page: 1,
          pages: 1,
          length: 5,
          from: 1,
          to: 1,
          data: const [
            PerformanceHistoryRow(
              examId: 's1',
              date: '15-Mar-2026',
              examName: 'Screening Test 1',
              type: 'Screening Test',
              total: 410,
              maxMarks: 500,
              rollNo: 'SCR-009',
              eStatus: 'Qualified',
              scholarEarn: '50%',
            ),
          ],
        ),
      );
    }

    return PerformanceOverviewData(
      dashboard: const PerformanceDashboardData(
        summary: PerformanceSummary(
          totalExams: 8,
          bestScore: 660,
          bestMax: 720,
          bestDate: '26-Mar-2026',
          avgScore: 610,
          avgPercent: 84.7,
          bestRank: 5,
          bestRankOutOf: 1000,
        ),
        trend: PerformanceTrend(
          labels: ['10-Mar-2026', '26-Mar-2026'],
          student: [80.0, 91.7],
          topper: [95.0, 98.0],
          meta: [
            PerformanceTrendMeta(
              examName: 'Model 1',
              mark: 576,
              topper: 684,
              max: 720,
            ),
            PerformanceTrendMeta(
              examName: 'Model 2',
              mark: 660,
              topper: 705,
              max: 720,
            ),
          ],
        ),
        rank: PerformanceRank(bestRank: 5, appeared: 1000, percentile: 99.5),
        focus: [
          PerformanceFocus(
            subject: 'physics',
            subjectName: 'Physics',
            percent: 58.0,
            priority: 'high',
            priorityLabel: 'High Priority',
            topperPercent: 92.0,
            note: 'Review mechanics.',
          ),
        ],
      ),
      leaderboard: const PerformanceLeaderboardData(
        avgGap: 35.0,
        data: [
          PerformanceLeaderboardRow(
            date: '26-Mar-2026',
            score: 660,
            topper: 705,
            outOf: 720,
            gap: 45,
            gapPercent: 6.4,
            progress: 93.6,
            grade: 'A+',
            rank: 5,
            appeared: 1000,
          ),
        ],
      ),
      subjectboard: const PerformanceSubjectBoardData(
        columns: [PerformanceSubjectColumn(key: 'physics', label: 'PHY')],
        data: [
          PerformanceSubjectBoardRow(
            date: '26-Mar-2026',
            score: 660,
            maxMarks: 720,
            gap: 45,
            rank: 5,
            appeared: 1000,
            parts: {
              'physics': PerformanceSubjectPart(
                your: PerformanceValue(raw: '160', numeric: 160),
                topper: PerformanceValue(raw: '175', numeric: 175),
              ),
            },
          ),
        ],
      ),
      history: const PerformanceHistoryData(
        total: 1,
        page: 1,
        pages: 1,
        length: 5,
        from: 1,
        to: 1,
        data: [
          PerformanceHistoryRow(
            examId: 'm1',
            date: '26-Mar-2026',
            examName: 'Model Exam 2',
            type: 'Model',
            total: 660,
            maxMarks: 720,
            percent: 91.7,
            rank: 5,
            appeared: 1000,
            eRight: '165',
            eWrong: '5',
          ),
        ],
      ),
    );
  }
}

void main() {
  setUpAll(() async {
    await LocalizationProvider.initializeDateFormatting();
  });

  Widget buildTestApp() {
    return ProviderScope(
      overrides: [
        userProvider.overrideWith(
          (ref) => Stream.value(
            const UsersTableData(
              id: '1',
              name: 'Student',
              username: '698547',
              email: 'student@example.com',
            ),
          ),
        ),
        bPElearnExamRepositoryProvider.overrideWithValue(
          _FakePerformanceRepository(),
        ),
      ],
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              final locale = LocalizationProvider.of(context).locale;
              return WidgetsApp(
                color: const Color(0xFF000000),
                locale: locale,
                localizationsDelegates: LocalizationProvider.delegates,
                pageRouteBuilder:
                    <T>(RouteSettings settings, WidgetBuilder builder) =>
                        PageRouteBuilder<T>(
                          settings: settings,
                          pageBuilder: (_, _, _) => builder(context),
                        ),
                home: const BPElearnMyResultsScreen(),
              );
            },
          ),
        ),
      ),
    );
  }

  testWidgets(
    'renders performance dashboard sections and switches to Screening Test',
    (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Total Exams'), findsOneWidget);
      expect(find.text('Score Trajectory Trend'), findsOneWidget);
      expect(find.text('Rank Analysis'), findsOneWidget);
      expect(find.text('Topper Comparison Leaderboard'), findsOneWidget);
      expect(find.text('Subject-Wise Performance Comparison'), findsOneWidget);
      expect(find.text('Focus Areas & Improvement Plan'), findsOneWidget);
      expect(find.text('Exam History'), findsOneWidget);
      expect(find.text('Model Exam 2'), findsOneWidget);

      await tester.tap(find.text('Screening Test'));
      await tester.pumpAndSettle();

      expect(find.text('Score Trajectory Trend'), findsNothing);
      expect(find.text('Screening Test 1'), findsOneWidget);
      expect(find.text('SCR-009'), findsOneWidget);
    },
  );
}
