import 'package:core/data/data.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Announcement DTOs and DataSource', () {
    test('parses PaginatedResponseDto<AnnouncementSummary>', () {
      final page = PaginatedResponseDto<AnnouncementSummary>.fromJson({
        'count': 2,
        'next': 'https://example.test/api/v3/student-announcements/?page=2',
        'previous': null,
        'results': [
          {
            'id': '6aa00c1cbb055',
            'subject': 'NIFT ENTRANCE EXAM 2027',
            'created_at': '2026-10-22 10:18:31',
            'read': false,
          },
        ],
      }, AnnouncementSummary.fromJson);

      expect(page.count, 2);
      expect(page.next, isNotNull);
      expect(page.results, hasLength(1));
      expect(page.results.first.id, '6aa00c1cbb055');
      expect(page.results.first.subject, 'NIFT ENTRANCE EXAM 2027');
      expect(page.results.first.createdAt, '2026-10-22 10:18:31');
      expect(page.results.first.read, isFalse);
    });

    test('AnnouncementDetail exposes plain-text message', () {
      final detail = AnnouncementDetail.fromJson({
        'id': '6aa00c1cbb055',
        'subject': 'NIFT ENTRANCE EXAM 2027',
        'created_at': '2026-10-22 10:18:31',
        'read': false,
        'message':
            '<p>VIEW :<br><a href="https://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg">https://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg</a></p>',
      });

      expect(
        detail.plainTextMessage,
        'VIEW :\nhttps://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg',
      );
    });

    test(
      'HttpDataSource hits student announcement endpoints cleanly',
      () async {
        final dio = Dio();
        addTearDown(() => dio.close(force: true));

        final requests = <RequestOptions>[];
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests.add(options);
              if (options.path == ApiEndpoints.studentAnnouncements) {
                handler.resolve(
                  Response(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'count': 1,
                      'next': null,
                      'previous': null,
                      'results': [
                        {
                          'id': 'a1',
                          'subject': 'VITEEE 2027',
                          'created_at': '2026-10-21 17:01:36',
                          'read': false,
                        },
                      ],
                    },
                  ),
                );
                return;
              }
              if (options.path ==
                  ApiEndpoints.studentAnnouncementDetail('a1')) {
                handler.resolve(
                  Response(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'id': 'a1',
                      'subject': 'VITEEE 2027',
                      'created_at': '2026-10-21 17:01:36',
                      'read': false,
                      'message': 'VIEW :\nhttps://example.test/notice',
                    },
                  ),
                );
                return;
              }
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {'id': 'a1', 'read': true},
                ),
              );
            },
          ),
        );

        final source = HttpDataSource(dio: dio);

        final list = await source.getStudentAnnouncements(page: 2);
        expect(list.results.single.subject, 'VITEEE 2027');
        expect(requests.last.method, 'GET');
        expect(requests.last.path, '/api/v3/student-announcements/');
        expect(requests.last.queryParameters['page'], 2);

        final detail = await source.getStudentAnnouncement('a1');
        expect(detail.plainTextMessage, 'VIEW :\nhttps://example.test/notice');
        expect(requests.last.method, 'GET');
        expect(requests.last.path, '/api/v3/student-announcements/a1/');

        await source.markStudentAnnouncementRead('a1');
        expect(requests.last.method, 'PUT');
        expect(requests.last.path, '/api/v3/student-announcements/a1/read/');
      },
    );

    test(
      'MockDataSource returns list/detail and validates missing id',
      () async {
        const source = MockDataSource();

        final list = await source.getStudentAnnouncements(page: 1);
        expect(list.results, isNotEmpty);

        final detail = await source.getStudentAnnouncement(
          list.results.first.id,
        );
        expect(detail.id, list.results.first.id);

        await expectLater(
          () => source.getStudentAnnouncement('missing-id'),
          throwsA(isA<ApiException>()),
        );
      },
    );
  });

  group('AppConfig.isBrilliantPala', () {
    tearDown(() {
      AppConfig.isBrilliantPalaOverride = null;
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

    test(
      'drives showExamResults and showBrilliantPalaAnnouncements together',
      () {
        AppConfig.isBrilliantPalaOverride = false;
        expect(AppConfig.isBrilliantPala, isFalse);
        expect(AppConfig.showExamResults, isFalse);
        expect(AppConfig.showBrilliantPalaAnnouncements, isFalse);

        AppConfig.isBrilliantPalaOverride = true;
        expect(AppConfig.isBrilliantPala, isTrue);
        expect(AppConfig.showExamResults, isTrue);
        expect(AppConfig.showBrilliantPalaAnnouncements, isTrue);
      },
    );
  });
}
