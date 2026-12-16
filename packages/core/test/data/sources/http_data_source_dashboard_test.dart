import 'dart:convert';
import 'dart:typed_data';

import 'package:core/data/sources/http_data_source.dart';
import 'package:core/network/api_endpoints.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const jsonHeaders = {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  };

  group('HttpDataSource.getDashboard', () {
    late Dio dio;
    late List<RequestOptions> recordedRequests;

    setUp(() {
      recordedRequests = [];
      dio = Dio(BaseOptions(baseUrl: 'https://testpress.example'));
      dio.httpClientAdapter = _RecordingHttpClientAdapter((options) async {
        recordedRequests.add(options);
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{}),
          200,
          headers: jsonHeaders,
        );
      });
    });

    test('omits apple_iap query parameter by default', () async {
      final dataSource = HttpDataSource(dio: dio);

      await dataSource.getDashboard();

      expect(recordedRequests, hasLength(1));
      expect(recordedRequests.first.path, ApiEndpoints.dashboard);
      expect(
        recordedRequests.first.queryParameters.containsKey('apple_iap'),
        isFalse,
      );
    });

    test(
      'sends apple_iap=true query parameter when appleIap is true',
      () async {
        final dataSource = HttpDataSource(dio: dio);

        await dataSource.getDashboard(appleIap: true);

        expect(recordedRequests, hasLength(1));
        expect(recordedRequests.first.path, ApiEndpoints.dashboard);
        expect(recordedRequests.first.queryParameters['apple_iap'], 'true');
      },
    );
  });
}

class _RecordingHttpClientAdapter implements HttpClientAdapter {
  _RecordingHttpClientAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}
