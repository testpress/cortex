import 'package:core/data/data.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HttpDataSource custom test history and rename', () {
    test('getCustomTestHistory parses bare list response', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://testpress.example'));
      addTearDown(() => dio.close(force: true));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: [
                  {'id': 1, 'title': 'Attempt A', 'state': 'Running'},
                ],
              ),
            );
          },
        ),
      );

      final items = await HttpDataSource(dio: dio).getCustomTestHistory('101');
      expect(items.single.id, 1);
      expect(items.single.title, 'Attempt A');
    });

    test('getCustomTestHistory parses paginated results map', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://testpress.example'));
      addTearDown(() => dio.close(force: true));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {
                  'results': [
                    {'id': 2, 'title': 'Attempt B', 'state': 'Completed'},
                  ],
                },
              ),
            );
          },
        ),
      );

      final items = await HttpDataSource(dio: dio).getCustomTestHistory('101');
      expect(items.single.id, 2);
      expect(items.single.title, 'Attempt B');
    });

    test(
      'getCustomTestHistory returns empty list for unexpected JSON',
      () async {
        final dio = Dio(BaseOptions(baseUrl: 'https://testpress.example'));
        addTearDown(() => dio.close(force: true));
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              handler.resolve(
                Response(
                  requestOptions: request,
                  statusCode: 200,
                  data: {'unexpected': true},
                ),
              );
            },
          ),
        );

        final items = await HttpDataSource(
          dio: dio,
        ).getCustomTestHistory('101');
        expect(items, isEmpty);
      },
    );

    test(
      'renameCustomTest sends PATCH with title and parses userexam_id',
      () async {
        final dio = Dio(BaseOptions(baseUrl: 'https://testpress.example'));
        addTearDown(() => dio.close(force: true));
        final requests = <RequestOptions>[];
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              requests.add(request);
              handler.resolve(
                Response(
                  requestOptions: request,
                  statusCode: 200,
                  data: {
                    'id': 3,
                    'userexam_id': 134,
                    'title': 'Renamed Test',
                    'state': 'Running',
                  },
                ),
              );
            },
          ),
        );

        final item = await HttpDataSource(
          dio: dio,
        ).renameCustomTest('101', '3', 'Renamed Test');

        expect(requests.single.method, 'PATCH');
        expect(requests.single.path, '/api/v3/courses/101/custom-test/3/');
        expect(requests.single.data, {'title': 'Renamed Test'});
        expect(item.id, 3);
        expect(item.userExamId, 134);
        expect(item.title, 'Renamed Test');
      },
    );
  });
}
