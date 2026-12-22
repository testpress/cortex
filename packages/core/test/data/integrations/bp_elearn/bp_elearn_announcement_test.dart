import 'package:core/core.dart';
import 'package:core/data/config/app_config.dart';
import 'package:core/data/integrations/bp_elearn/bp_elearn_announcement_api_service.dart';
import 'package:core/data/integrations/bp_elearn/bp_elearn_announcement_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BPElearnAnnouncement DTO parsing and HTML sanitization', () {
    test('parses paginated announcement list response', () {
      final dto = BPElearnAnnouncementListResponseDto.fromJson({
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
          'days': 90,
          'page': 1,
          'pages': 1,
          'length': 10,
          'from': 1,
          'to': 2,
        },
      });

      expect(dto.total, 2);
      expect(dto.unread, 1);
      expect(dto.days, 90);
      expect(dto.page, 1);
      expect(dto.pages, 1);
      expect(dto.length, 10);
      expect(dto.from, 1);
      expect(dto.to, 2);
      expect(dto.data, hasLength(1));
      expect(dto.data.first.id, '6aa00c1cbb055');
      expect(dto.data.first.subject, 'NIFT ENTRANCE EXAM 2027');
      expect(dto.data.first.createdAt, '2026-10-22 10:18:31');
      expect(dto.data.first.read, isFalse);
    });

    test('converts HTML body to plain text with non-clickable URLs', () {
      final detail = BPElearnAnnouncementDetailDto.fromJson({
        'status': 'success',
        'data': {
          'id': '6aa00c1cbb055',
          'subject': 'NIFT ENTRANCE EXAM 2027',
          'created_at': '2026-10-22 10:18:31',
          'read': false,
          'message':
              '<p>VIEW :<br><a href="https://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg">https://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg</a></p><p>Notes &amp; Updates &#39;2027&#39;</p>',
        },
      });

      expect(
        detail.plainTextMessage,
        'VIEW :\nhttps://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg\nNotes & Updates \'2027\'',
      );
      expect(detail.plainTextMessage.contains('<a'), isFalse);
      expect(detail.plainTextMessage.contains('<p>'), isFalse);
    });

    test('preserves target URL when anchor label hides the URL', () {
      final plainText = erpAnnouncementHtmlToPlainText(
        '<p>Apply via <a href="https://brilliantpala.org/test">Portal</a></p>',
      );
      expect(plainText, 'Apply via Portal (https://brilliantpala.org/test)');
    });
  });

  group('BPElearnAnnouncementApiService', () {
    test(
      'sends POST /mobileapi/announcements with X-Api-Key and payload',
      () async {
        final dio = Dio();
        addTearDown(() => dio.close(force: true));

        RequestOptions? capturedRequest;
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              capturedRequest = options;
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
                          'read': true,
                        },
                      ],
                      'total': 1,
                      'unread': 0,
                      'days': 90,
                      'page': 1,
                      'pages': 1,
                      'length': 10,
                      'from': 1,
                      'to': 1,
                    },
                  },
                ),
              );
            },
          ),
        );

        final service = BPElearnAnnouncementApiService(dio, apiKey: 'test-key');
        final result = await service.fetchAnnouncements(
          studentNo: '698547',
          page: 2,
          length: 10,
        );

        expect(capturedRequest, isNotNull);
        expect(capturedRequest!.method, 'POST');
        expect(
          capturedRequest!.uri.toString(),
          'https://admissions.brilliantpala.org/mobileapi/announcements',
        );
        expect(capturedRequest!.headers['X-Api-Key'], 'test-key');
        expect(capturedRequest!.headers['Cache-Control'], 'no-store');
        expect(capturedRequest!.data, {
          'studentno': '698547',
          'page': 2,
          'length': 10,
          'days': 90,
          'unread': 0,
        });
        expect(result.data.single.subject, 'VITEEE 2027');
      },
    );

    test(
      'throws ApiException when API returns structured error JSON',
      () async {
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
                    statusCode: 404,
                    data: {
                      'status': 'error',
                      'code': 'student_not_found',
                      'message': 'Student not found.',
                    },
                  ),
                ),
              );
            },
          ),
        );

        final service = BPElearnAnnouncementApiService(
          dio,
          apiKey: 'secret-key',
        );

        await expectLater(
          () => service.fetchAnnouncements(studentNo: 'missing'),
          throwsA(
            isA<ApiException>()
                .having((e) => e.type, 'type', ApiErrorType.notFound)
                .having((e) => e.errorCode, 'errorCode', 'student_not_found')
                .having((e) => e.message, 'message', 'Student not found.')
                .having(
                  (e) => e.message.contains('secret-key'),
                  'leak',
                  isFalse,
                ),
          ),
        );
      },
    );

    test('calls announcement detail and mark-as-read endpoints', () async {
      final dio = Dio();
      addTearDown(() => dio.close(force: true));

      final endpoints = <String>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            endpoints.add(options.uri.path);
            if (options.uri.path.endsWith('/mobileapi/announcement')) {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'status': 'success',
                    'data': {
                      'id': 'a1',
                      'subject': 'Test',
                      'created_at': '2026-10-22 10:18:31',
                      'read': false,
                      'message': '<p>Body text</p>',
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

      final repo = BPElearnAnnouncementRepository(
        BPElearnAnnouncementApiService(dio, apiKey: 'key'),
      );

      final detail = await repo.getAnnouncementDetail(
        studentNo: '698547',
        id: 'a1',
      );
      final marked = await repo.markAsRead(studentNo: '698547', id: 'a1');

      expect(detail.plainTextMessage, 'Body text');
      expect(marked, isTrue);
      expect(endpoints, [
        '/mobileapi/announcement',
        '/mobileapi/announcementread',
      ]);
    });

    test('fails fast without HTTP call when ERP API key is missing', () async {
      final dio = Dio();
      addTearDown(() => dio.close(force: true));

      var requestCount = 0;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requestCount++;
            handler.reject(DioException(requestOptions: options));
          },
        ),
      );

      final service = BPElearnAnnouncementApiService(dio, apiKey: '');

      await expectLater(
        () => service.fetchAnnouncements(studentNo: '698547'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.errorCode,
            'errorCode',
            'missing_api_key',
          ),
        ),
      );
      expect(requestCount, 0);
    });

    test('uses configured baseUrl without trailing slash', () async {
      final dio = Dio();
      addTearDown(() => dio.close(force: true));

      Uri? capturedUri;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedUri = options.uri;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'status': 'success',
                  'data': {
                    'data': [],
                    'total': 0,
                    'unread': 0,
                    'days': 90,
                    'page': 1,
                    'pages': 0,
                    'length': 10,
                    'from': 0,
                    'to': 0,
                  },
                },
              ),
            );
          },
        ),
      );

      final service = BPElearnAnnouncementApiService(
        dio,
        baseUrl: 'https://staging.example.org/',
        apiKey: 'staging-key',
      );
      await service.fetchAnnouncements(studentNo: '698547');

      expect(
        capturedUri.toString(),
        'https://staging.example.org/mobileapi/announcements',
      );
    });
  });

  group('AppConfig ERP announcements gating', () {
    tearDown(() {
      AppConfig.showErpAnnouncementsOverride = null;
      AppConfig.bpErpApiKeyOverride = null;
      AppConfig.bpErpBaseUrlOverride = null;
    });

    test('disables feature when flag or API key is missing', () {
      AppConfig.bpErpApiKeyOverride = '';
      expect(AppConfig.showErpAnnouncements, isFalse);
      expect(AppConfig.bpErpBaseUrl, 'https://admissions.brilliantpala.org');

      AppConfig.bpErpBaseUrlOverride = 'https://staging.example.org';
      expect(AppConfig.bpErpBaseUrl, 'https://staging.example.org');
    });
  });

  group('BPElearnAnnouncement providers', () {
    test('throws unauthorized ApiException when user is null', () async {
      final container = ProviderContainer(
        overrides: [userProvider.overrideWith((ref) => Stream.value(null))],
      );
      addTearDown(container.dispose);

      await expectLater(
        () => container.read(bPElearnAnnouncementsProvider().future),
        throwsA(
          isA<ApiException>()
              .having((e) => e.type, 'type', ApiErrorType.unauthorized)
              .having(
                (e) => e.errorCode,
                'errorCode',
                'unauthenticated_student',
              ),
        ),
      );

      await expectLater(
        () => container.read(
          bPElearnAnnouncementDetailProvider(id: 'ann-1').future,
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.type, 'type', ApiErrorType.unauthorized)
              .having(
                (e) => e.errorCode,
                'errorCode',
                'unauthenticated_student',
              ),
        ),
      );
    });
  });
}
