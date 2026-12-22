import 'package:core/core.dart';
import 'package:core/data/config/app_config.dart';
import 'package:core/data/integrations/bp_elearn/bp_elearn_exam_api_service.dart';
import 'package:core/data/integrations/bp_elearn/bp_elearn_exam_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Announcement DTOs', () {
    test('parses AnnouncementPage and AnnouncementDetail cleanly', () {
      final page = AnnouncementPage.fromJson({
        'status': 'success',
        'data': {
          'data': [
            {
              'id': '6aa00c1cbb055',
              'subject': 'NIFT ENTRANCE EXAM 2027',
              'created_at': '2026-10-22 10:18:31',
              'read': false,
            },
          ],
          'total': 2,
          'unread': 1,
          'page': 1,
          'pages': 1,
          'length': 10,
          'from': 1,
          'to': 2,
        },
      });

      expect(page.total, 2);
      expect(page.unread, 1);
      expect(page.page, 1);
      expect(page.pages, 1);
      expect(page.from, 1);
      expect(page.items.single.id, '6aa00c1cbb055');
      expect(page.items.single.subject, 'NIFT ENTRANCE EXAM 2027');

      final detail = AnnouncementDetail.fromJson({
        'status': 'success',
        'data': {
          'id': '6aa00c1cbb055',
          'subject': 'NIFT ENTRANCE EXAM 2027',
          'created_at': '2026-10-22 10:18:31',
          'read': false,
          'message':
              '<p>VIEW :<br><a href="https://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg">https://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg</a></p>',
        },
      });
      expect(
        detail.plainTextMessage,
        'VIEW :\nhttps://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg',
      );
    });
  });

  group('BPElearnExamApiService & BPElearnExamRepository announcements', () {
    test('fails fast when BRILLIANT_PALA_ERP_API_KEY is missing', () async {
      final dio = Dio();
      addTearDown(() => dio.close(force: true));

      final service = BPElearnExamApiService(dio, apiKey: '');
      await expectLater(
        () => service.fetchAnnouncements(studentNo: '698547'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.type,
            'type',
            ApiErrorType.unauthorized,
          ),
        ),
      );
    });

    test(
      'maps structured ERP error payloads and HTTP statuses to ApiErrorType',
      () async {
        final cases = <(String code, int statusCode, ApiErrorType expected)>[
          ('student_not_found', 404, ApiErrorType.notFound),
          ('unauthorized', 401, ApiErrorType.unauthorized),
          ('rate_limited', 429, ApiErrorType.rateLimited),
          ('not_configured', 503, ApiErrorType.serverError),
        ];

        for (final testCase in cases) {
          final dio = Dio();
          addTearDown(() => dio.close(force: true));

          dio.interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) {
                handler.reject(
                  DioException(
                    requestOptions: options,
                    type: DioExceptionType.badResponse,
                    response: Response(
                      requestOptions: options,
                      statusCode: testCase.$2,
                      data: {
                        'status': 'error',
                        'code': testCase.$1,
                        'message': 'ERP error: ${testCase.$1}',
                      },
                    ),
                  ),
                );
              },
            ),
          );

          final service = BPElearnExamApiService(dio, apiKey: 'test-key');
          await expectLater(
            () => service.fetchAnnouncements(studentNo: '698547'),
            throwsA(
              isA<ApiException>().having(
                (e) => e.type,
                'type',
                testCase.$3,
              ),
            ),
          );
        }
      },
    );

    test(
      'calls /mobileapi endpoints via admissions.brilliantpala.org',
      () async {
        final dio = Dio();
        addTearDown(() => dio.close(force: true));

        final requests = <RequestOptions>[];
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests.add(options);
              if (options.uri.path == '/mobileapi/announcements') {
                handler.resolve(
                  Response(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'status': 'success',
                      'data': {
                        'data': [
                          {
                            'id': 'a1',
                            'subject': 'VITEEE 2027',
                            'created_at': '2026-10-21 17:01:36',
                            'read': false,
                          },
                        ],
                        'total': 1,
                        'unread': 1,
                        'page': 1,
                        'pages': 1,
                        'length': 10,
                        'from': 1,
                        'to': 1,
                      },
                    },
                  ),
                );
                return;
              }
              if (options.uri.path == '/mobileapi/announcement') {
                handler.resolve(
                  Response(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'status': 'success',
                      'data': {
                        'id': 'a1',
                        'subject': 'VITEEE 2027',
                        'created_at': '2026-10-21 17:01:36',
                        'read': false,
                        'message': 'Notice body',
                      },
                    },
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
                    'data': {'id': 'a1', 'read': true},
                  },
                ),
              );
            },
          ),
        );

        final service = BPElearnExamApiService(dio, apiKey: 'test-key');
        final repo = BPElearnExamRepository(service);

        final page = await repo.getAnnouncements(studentNo: '698547', page: 2);
        expect(page.items.single.subject, 'VITEEE 2027');
        expect(requests.last.method, 'POST');
        expect(
          requests.last.uri.toString(),
          'https://admissions.brilliantpala.org/mobileapi/announcements',
        );
        expect(requests.last.headers['X-Api-Key'], 'test-key');

        final detail = await repo.getAnnouncementDetail(
          studentNo: '698547',
          id: 'a1',
        );
        expect(detail.plainTextMessage, 'Notice body');
        expect(
          requests.last.uri.toString(),
          'https://admissions.brilliantpala.org/mobileapi/announcement',
        );

        await repo.markAnnouncementRead(studentNo: '698547', id: 'a1');
        expect(
          requests.last.uri.toString(),
          'https://admissions.brilliantpala.org/mobileapi/announcementread',
        );
      },
    );
  });

  group('AppConfig.isBrilliantPala', () {
    tearDown(() {
      AppConfig.isBrilliantPalaOverride = null;
      AppConfig.brilliantPalaApiKeyOverride = null;
    });

    test('matches both Brilliant Pala domains and rejects other hosts', () {
      expect(
        AppConfig.isBrilliantPalaUrl('https://brilliantpalalms.testpress.in'),
        isTrue,
      );
      expect(
        AppConfig.isBrilliantPalaUrl('https://elearn.brilliantpala.org'),
        isTrue,
      );
      expect(
        AppConfig.isBrilliantPalaUrl('https://lmsdemo.testpress.in'),
        isFalse,
      );
      expect(AppConfig.isBrilliantPalaUrl(''), isFalse);
    });

    test('drives showExamResults and showBrilliantPalaAnnouncements', () {
      AppConfig.isBrilliantPalaOverride = false;
      AppConfig.brilliantPalaApiKeyOverride = 'test-key';
      expect(AppConfig.showExamResults, isFalse);
      expect(AppConfig.showBrilliantPalaAnnouncements, isFalse);

      AppConfig.isBrilliantPalaOverride = true;
      AppConfig.brilliantPalaApiKeyOverride = '';
      expect(AppConfig.showExamResults, isTrue);
      expect(AppConfig.showBrilliantPalaAnnouncements, isFalse);

      AppConfig.brilliantPalaApiKeyOverride = 'test-key';
      expect(AppConfig.showExamResults, isTrue);
      expect(AppConfig.showBrilliantPalaAnnouncements, isTrue);
    });
  });
}
