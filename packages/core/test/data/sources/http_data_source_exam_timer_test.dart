import 'package:core/data/data.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The backend's v2.3 StartAttemptView tests use PATCH to resume an attempt.
  test('resumes an exam timer with PATCH on the existing attempt', () async {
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
                'id': 123,
                'state': 'Running',
                'remaining_time': '1:52:00',
              },
            ),
          );
        },
      ),
    );

    final attempt = await HttpDataSource(dio: dio).startAttempt('123');

    expect(requests.single.method, 'PATCH');
    expect(requests.single.path, '/api/v2.3/attempts/123/start/');
    expect(attempt.activeId, 123);
    expect(attempt.remainingTime, '1:52:00');
  });

  test('mock resume returns the same attempt and timer checkpoint', () async {
    const source = MockDataSource();
    final checkpoint = await source.sendHeartbeat('123');
    final resumed = await source.startAttempt('123');

    expect(resumed.activeId, 123);
    expect(resumed.remainingTime, checkpoint.remainingTime);
  });
}
