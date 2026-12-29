import 'package:core/core.dart';
import 'package:core/data/integrations/bp_elearn/bp_elearn_exam_api_service.dart';
import 'package:core/data/integrations/bp_elearn/bp_elearn_exam_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Performance Analysis DTOs', () {
    test('PerformanceValue handles numeric and text values', () {
      final numVal = PerformanceValue.fromJson(165.5);
      expect(numVal.numeric, 165.5);
      expect(numVal.isText, isFalse);

      final textVal = PerformanceValue.fromJson('AB');
      expect(textVal.raw, 'AB');
      expect(textVal.numeric, isNull);
      expect(textVal.isText, isTrue);
    });

    test('PerformanceOverviewData parses full payload cleanly', () {
      final overview = PerformanceOverviewData.fromJson({
        'dashboard': {
          'summary': {
            'total_exams': 4,
            'best_score': 640,
            'best_max': 720,
            'best_date': '26-Mar-2026',
            'avg_score': 590.5,
            'avg_percent': 82.0,
            'best_rank': 3,
            'best_rank_outof': 500,
          },
          'trend': {
            'labels': ['10-Mar-2026', '26-Mar-2026'],
            'student': [78.0, 88.9],
            'topper': [95.0, 98.5],
            'meta': [
              {'examname': 'Model 1', 'mark': 561, 'topper': 684, 'max': 720},
            ],
          },
          'rank': {'best_rank': 3, 'appeared': 500, 'percentile': 99.4},
          'focus': [
            {
              'subject': 'physics',
              'subject_name': 'Physics',
              'percent': 58.2,
              'priority': 'high',
              'prioritylabel': 'High Priority',
              'note': 'Needs more practice',
            },
          ],
        },
        'leaderboard': {
          'avg_gap': 42.5,
          'data': [
            {
              'date': '26-Mar-2026',
              'score': 640,
              'topper': 690,
              'outof': 720,
              'gap': 50,
              'gap_percent': 7.2,
              'progress': 92.8,
              'grade': 'A+',
              'rank': 3,
              'appeared': 500,
            },
          ],
        },
        'subjectboard': {
          'columns': [
            {'key': 'physics', 'label': 'PHY', 'max': 180},
          ],
          'data': [
            {
              'date': '26-Mar-2026',
              'score': 640,
              'maxmarks': 720,
              'gap': 50,
              'rank': 3,
              'appeared': 500,
              'parts': {
                'physics': {'your': 155, 'topper': 175},
              },
            },
          ],
        },
        'history': {
          'total': 12,
          'page': 1,
          'pages': 3,
          'length': 5,
          'from': 1,
          'to': 5,
          'data': [
            {
              'examid': '101',
              'date': '26-Mar-2026',
              'examname': 'Model Exam 4',
              'type': 'Model',
              'physics': '155',
              'total': 640,
              'maxmarks': 720,
              'percent': 88.9,
              'eright': '160',
              'ewrong': '10',
              'omr_url': 'https://example.com/omr.pdf',
            },
          ],
        },
      });

      expect(overview.dashboard?.summary?.totalExams, 4);
      expect(overview.dashboard?.trend?.labels.length, 2);
      expect(overview.dashboard?.focus.single.displayName, 'Physics');
      expect(overview.leaderboard?.avgGap, 42.5);
      expect(overview.subjectboard?.columns.single.key, 'physics');
      expect(overview.history?.data.single.hasAnswerBreakdown, isTrue);
      expect(
        overview.history?.data.single.resolvedOmrUrl,
        'https://example.com/omr.pdf',
      );
    });
  });

  group('Performance Analysis API & Repository', () {
    test(
      'retries 503 with backoff and succeeds on subsequent attempt',
      () async {
        final dio = Dio();
        addTearDown(() => dio.close(force: true));

        var attempts = 0;
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              attempts++;
              expect(options.headers['X-Api-Key'], 'test-key');
              if (attempts < 3) {
                handler.reject(
                  DioException(
                    requestOptions: options,
                    type: DioExceptionType.badResponse,
                    response: Response(
                      requestOptions: options,
                      statusCode: 503,
                      data: {
                        'status': 'error',
                        'code': 'not_configured',
                        'message': 'Temporarily unavailable',
                      },
                    ),
                  ),
                );
                return;
              }
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'status': 'success',
                    'data': {
                      'types': ['Model', 'Weekly', 'Screening Test'],
                      'type': 'Model',
                      'years': [2026, 2025],
                      'year': 2026,
                      'subjects': {'physics': 'PHY'},
                      'months': [3, 4],
                      'page_size': 5,
                    },
                  },
                ),
              );
            },
          ),
        );

        final service = BPElearnExamApiService(
          dio,
          apiKey: 'test-key',
          initialRetryDelay: Duration.zero,
        );
        final repo = BPElearnExamRepository(service);
        final filters = await repo.getPerformanceFilters(studentNo: '123456');

        expect(attempts, 3);
        expect(filters.types, ['Model', 'Weekly', 'Screening Test']);
        expect(filters.resolvedYear, 2026);
      },
    );

    test(
      'does not retry 404 student_not_found and preserves Retry-After on 429',
      () async {
        final dio = Dio();
        addTearDown(() => dio.close(force: true));

        var attempts = 0;
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              attempts++;
              if (attempts == 1) {
                handler.reject(
                  DioException(
                    requestOptions: options,
                    type: DioExceptionType.badResponse,
                    response: Response(
                      requestOptions: options,
                      statusCode: 404,
                      data: {
                        'status': 'error',
                        'code': 'student_not_found',
                        'message': 'No active student',
                      },
                    ),
                  ),
                );
                return;
              }
              handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.badResponse,
                  response: Response(
                    requestOptions: options,
                    statusCode: 429,
                    headers: Headers.fromMap({
                      'retry-after': ['42'],
                    }),
                    data: {
                      'status': 'error',
                      'code': 'rate_limited',
                      'message': 'Too many calls',
                    },
                  ),
                ),
              );
            },
          ),
        );

        final service = BPElearnExamApiService(
          dio,
          apiKey: 'test-key',
          initialRetryDelay: Duration.zero,
        );

        await expectLater(
          () => service.fetchPerformanceOverview(studentNo: '000'),
          throwsA(
            isA<ApiException>().having(
              (e) => e.type,
              'type',
              ApiErrorType.notFound,
            ),
          ),
        );
        expect(attempts, 1);

        await expectLater(
          () => service.fetchPerformanceOverview(studentNo: '123'),
          throwsA(
            isA<ApiException>()
                .having((e) => e.type, 'type', ApiErrorType.rateLimited)
                .having((e) => e.data?['retry_after'], 'retry_after', 42),
          ),
        );
      },
    );
  });
}
