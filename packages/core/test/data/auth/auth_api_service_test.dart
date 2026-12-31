import 'dart:convert';
import 'dart:typed_data';

import 'package:core/data/auth/auth_api_service.dart';
import 'package:core/data/auth/types/auth_exception.dart';
import 'package:core/data/auth/types/otp_delivery_channel.dart';
import 'package:core/data/auth/types/registration_field.dart';
import 'package:core/data/exceptions/api_exception.dart';
import 'package:core/network/auth_interceptor.dart';
import 'package:core/data/services/sentry_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AuthApiService service;
  late Object? requestPayload;
  late Map<String, dynamic> responsePayload;
  late RequestOptions request;
  late int statusCode;

  setUp(() {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    responsePayload = {};
    statusCode = 200;
    dio.interceptors.add(AuthInterceptor(getToken: () async => 'stored-token'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          requestPayload = options.data;
          final response = Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: statusCode,
            data: responsePayload,
          );
          if (statusCode >= 400) {
            handler.reject(
              DioException.badResponse(
                requestOptions: options,
                statusCode: statusCode,
                response: response,
              ),
            );
          } else {
            handler.resolve(response);
          }
        },
      ),
    );
    service = AuthApiService(dio: dio, sentryService: SentryService());
  });

  group('Native registration', () {
    test('fetches ordered mixed field types without an auth header', () async {
      responsePayload = {
        'fields': [
          for (final (id, type, order) in [
            ('677', 15, 3),
            ('username', 'text', 0),
            ('email', 'email', 1),
            ('password', 'password', 2),
          ])
            {
              'id': id,
              'label': id,
              'type': type,
              'required': true,
              'order': order,
              'options': [],
            },
        ],
      };
      final fields = await service.fetchRegistrationForm();
      expect(request.method, 'GET');
      expect(request.path, '/api/v2.3/registration-form/');
      expect(request.headers['Authorization'], isNull);
      expect(fields.map((field) => field.id), [
        'username',
        'email',
        'password',
        '677',
      ]);
      expect(fields.last.type, RegistrationFieldType.decision);
    });

    test(
      'preserves custom field errors and sends boolean consent as JSON',
      () async {
        statusCode = 400;
        responsePayload = {
          'custom_fields': {
            '677': ['This field is required.'],
          },
        };
        await expectLater(
          service.register(
            username: 'student',
            email: 'student@example.test',
            password: 'password123',
            firstName: 'Student',
            customFields: {'677': false},
          ),
          throwsA(
            isA<ApiException>().having(
              (error) => error.data,
              'data',
              responsePayload,
            ),
          ),
        );
        expect(request.path, '/api/v2.3/register/');
        expect(requestPayload, {
          'username': 'student',
          'email': 'student@example.test',
          'password': 'password123',
          'first_name': 'Student',
          'custom_fields': {'677': false},
        });
      },
    );

    test('verifies a signup code without an auth header', () async {
      await service.verifyRegistration(username: 'student', code: '0123456');
      expect(request.path, '/api/v2.3/verify/');
      expect(request.headers['Authorization'], isNull);
      expect(requestPayload, {'username': 'student', 'code': '0123456'});
    });

    test('sends uploads alongside JSON-encoded custom answers', () async {
      await service.register(
        username: 'student',
        email: 'student@example.test',
        password: 'password123',
        customFields: {
          '677': true,
          '41': ['A', 'B'],
        },
        uploads: {
          '51': (name: 'photo.png', bytes: Uint8List.fromList([1, 2, 3])),
        },
      );
      final payload = requestPayload as FormData;
      expect(jsonDecode(Map.fromEntries(payload.fields)['custom_fields']!), {
        '677': true,
        '41': ['A', 'B'],
      });
      expect(payload.files.single.key, 'custom_field_files[51]');
      expect(payload.files.single.value.filename, 'photo.png');
    });

    test(
      'fetchRegistrationForm throws AuthException on malformed body',
      () async {
        responsePayload = {'fields': 'not-a-list'};

        await expectLater(
          () => service.fetchRegistrationForm(),
          throwsA(
            isA<AuthException>().having(
              (e) => e.type,
              'type',
              ApiErrorType.malformedResponse,
            ),
          ),
        );
      },
    );

    test('register preserves 400 field error data on ApiException', () async {
      statusCode = 400;
      responsePayload = {
        'username': ['Already taken'],
      };

      await expectLater(
        () => service.register(
          username: 'taken',
          email: 'a@example.com',
          password: 'pass',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.type, 'type', ApiErrorType.badRequest)
              .having((e) => e.data, 'data', {
                'username': ['Already taken'],
              }),
        ),
      );
    });
  });

  group('OTP generation delivery channel', () {
    test('initial OTP generation omits channel', () async {
      await service.generateOtp(
        phoneNumber: '(555) 123-4567',
        countryCode: '+1',
      );

      expect(requestPayload, {
        'phone_number': '5551234567',
        'country_code': '+1',
      });
    });

    test('OTP resends include the selected channel', () async {
      for (final channel in OtpDeliveryChannel.values) {
        await service.generateOtp(
          phoneNumber: '(555) 123-4567',
          countryCode: '+1',
          channel: channel,
        );

        expect(requestPayload, {
          'phone_number': '5551234567',
          'country_code': '+1',
          'channel': channel.name,
        });
      }
    });
  });

  group('verifyPassword', () {
    test('sends JWT header and returns server window duration', () async {
      responsePayload = {'status': 'ok', 'window_seconds': 120};

      final window = await service.verifyPassword('secret');

      expect(request.method, 'POST');
      expect(request.path, '/api/v3/auth/verify-password/');
      expect(request.headers['Authorization'], 'JWT stored-token');
      expect(requestPayload, {'password': 'secret'});
      expect(window, const Duration(seconds: 120));
    });

    test('maps 403 invalid_password to forbidden AuthException', () async {
      statusCode = 403;
      responsePayload = {'error': 'invalid_password'};

      await expectLater(
        service.verifyPassword('wrong'),
        throwsA(
          isA<AuthException>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having((e) => e.type, 'type', ApiErrorType.forbidden),
        ),
      );
    });

    test('maps 429 retry_after_seconds to rate limit exception', () async {
      statusCode = 429;
      responsePayload = {'error': 'rate_limited', 'retry_after_seconds': 45};

      await expectLater(
        service.verifyPassword('wrong'),
        throwsA(
          isA<VerifyPasswordRateLimitedException>().having(
            (e) => e.retryAfterSeconds,
            'retryAfterSeconds',
            45,
          ),
        ),
      );
    });
  });

  group('deleteAccount', () {
    test('sends DELETE with JWT header and empty body', () async {
      statusCode = 204;

      await service.deleteAccount();

      expect(request.method, 'DELETE');
      expect(request.path, '/api/v2.5/me/account/');
      expect(request.headers['Authorization'], 'JWT stored-token');
      expect(requestPayload, isNull);
    });

    test('maps 403 detail to ApiException', () async {
      statusCode = 403;
      responsePayload = {
        'detail': 'Self-service deletion is blocked for institute owners.',
      };

      await expectLater(
        service.deleteAccount(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having(
                (e) => e.message,
                'message',
                'Self-service deletion is blocked for institute owners.',
              ),
        ),
      );
    });
  });
}
