import 'dart:convert';

import 'package:dio/dio.dart';

import '../../network/api_endpoints.dart';
import '../services/sentry_service.dart';
import '../exceptions/api_exception.dart';
import 'types/auth_exception.dart';
import 'types/otp_delivery_channel.dart';
import 'types/registration_field.dart';

class AuthApiResult {
  final String authToken;

  const AuthApiResult({required this.authToken});
}

class AuthApiService {
  static const int _defaultStepUpWindowSeconds = 120;

  final Dio _dio;
  final SentryService _sentryService;

  AuthApiService({required Dio dio, required SentryService sentryService})
    : _dio = dio,
      _sentryService = sentryService;

  Future<AuthApiResult> loginWithPassword({
    required String username,
    required String password,
  }) async {
    final response = await _post(ApiEndpoints.login, {
      'username': username,
      'password': password,
    });

    return _parseSession(response);
  }

  Future<AuthApiResult> loginWithGoogle({
    required String idToken,
    required String userId,
  }) async {
    final response = await _post(ApiEndpoints.socialAuth, {
      'provider': 'GOOGLE',
      'access_token': idToken,
      'user_id': userId,
    });

    return _parseSession(response);
  }

  Future<List<RegistrationField>> fetchRegistrationForm() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.registrationForm,
      );
      final fields = [
        for (final field in response.data!['fields'] as List<dynamic>)
          RegistrationField.fromJson(field as Map<String, dynamic>),
      ]..sort((a, b) => a.order.compareTo(b.order));
      final ids = fields.map((field) => field.id).toSet();
      if (ids.length != fields.length ||
          !ids.containsAll(['username', 'email', 'password'])) {
        throw const FormatException('Incomplete registration form');
      }
      return fields;
    } on DioException catch (error, stackTrace) {
      _captureIfServerOrNetworkError(error, stackTrace);
      throw ApiException.fromDioException(error);
    } on FormatException catch (error, stackTrace) {
      _sentryService.captureException(error, stackTrace: stackTrace);
      throw AuthException.malformedResponse();
    } on TypeError catch (error, stackTrace) {
      _sentryService.captureException(error, stackTrace: stackTrace);
      throw AuthException.malformedResponse();
    }
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
    String? phone,
    String? countryCode,
    String? firstName,
    Map<String, Object> customFields = const {},
    Map<String, RegistrationUpload> uploads = const {},
  }) async {
    final payload = <String, dynamic>{
      'username': username,
      'email': email,
      'password': password,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      if (countryCode != null && countryCode.isNotEmpty)
        'country_code': countryCode,
      if (firstName != null && firstName.isNotEmpty) 'first_name': firstName,
    };
    try {
      await _dio.post<void>(
        ApiEndpoints.register,
        data: uploads.isEmpty
            ? {
                ...payload,
                if (customFields.isNotEmpty) 'custom_fields': customFields,
              }
            : FormData.fromMap({
                ...payload,
                'custom_fields': jsonEncode(customFields),
                for (final entry in uploads.entries)
                  'custom_field_files[${entry.key}]': MultipartFile.fromBytes(
                    entry.value.bytes,
                    filename: entry.value.name,
                  ),
              }),
      );
    } on DioException catch (error, stackTrace) {
      _captureIfServerOrNetworkError(error, stackTrace);
      // Keep ApiException so 400 response data reaches _applyServerErrors.
      throw ApiException.fromDioException(error);
    }
  }

  Future<void> verifyRegistration({
    required String username,
    required String code,
  }) async {
    try {
      await _dio.post<void>(
        ApiEndpoints.verifyRegistration,
        data: {'username': username, 'code': code},
      );
    } on DioException catch (error, stackTrace) {
      _captureIfServerOrNetworkError(error, stackTrace);
      // Keep ApiException so 4xx error details reach the caller.
      throw ApiException.fromDioException(error);
    }
  }

  void _captureIfServerOrNetworkError(
    DioException error,
    StackTrace stackTrace,
  ) {
    final status = error.response?.statusCode;
    if (status == null || status >= 500) {
      _sentryService.captureException(error, stackTrace: stackTrace);
    }
  }

  Future<void> generateOtp({
    required String phoneNumber,
    required String countryCode,
    String? email,
    OtpDeliveryChannel? channel,
  }) {
    final payload = _buildOtpIdentityPayload(
      phoneNumber: phoneNumber,
      countryCode: countryCode,
      email: email,
    );
    if (channel != null) {
      payload['channel'] = channel.name;
    }

    return _post(ApiEndpoints.generateOtp, payload);
  }

  Future<AuthApiResult> verifyOtp({
    required String otp,
    required String phoneNumber,
    String? email,
  }) async {
    final response = await _post(ApiEndpoints.verifyOtp, {
      'otp': _parseOtp(otp),
      ..._buildOtpIdentityPayload(
        phoneNumber: phoneNumber,
        countryCode: null,
        email: email,
      ),
    });

    return _parseSession(response);
  }

  Future<void> logout({String? authToken}) {
    return _post(
      ApiEndpoints.logout,
      const <String, dynamic>{},
      authToken: authToken,
    );
  }

  Future<void> logoutOtherDevices({String? authToken}) {
    return _post(
      ApiEndpoints.logoutDevices,
      const <String, dynamic>{},
      authToken: authToken,
    );
  }

  Future<void> resetPassword({required String email}) {
    return _post(ApiEndpoints.resetPassword, {'email': email});
  }

  /// Verifies the signed-in user's password and returns the valid time window.
  Future<Duration> verifyPassword(String password) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.verifyPassword,
        data: {'password': password},
      );
      final rawSeconds = response.data?['window_seconds'];
      final windowSeconds = rawSeconds is int && rawSeconds > 0
          ? rawSeconds
          : _defaultStepUpWindowSeconds;
      return Duration(seconds: windowSeconds);
    } on DioException catch (error, stackTrace) {
      final status = error.response?.statusCode;
      final data = error.response?.data;
      if (status == 429) {
        final rawRetry =
            (data is Map ? data['retry_after_seconds'] : null) ??
            error.response?.headers.value('Retry-After');
        final retrySeconds = int.tryParse(rawRetry?.toString() ?? '') ?? 60;
        throw VerifyPasswordRateLimitedException(
          retrySeconds > 0 ? retrySeconds : 60,
        );
      }
      if (status == 403 && data is Map && data['error'] == 'invalid_password') {
        throw AuthException.unauthorized();
      }
      _captureIfServerOrNetworkError(error, stackTrace);
      throw AuthException.fromDio(error);
    }
  }

  /// Soft-deletes and deactivates the authenticated user's account.
  Future<void> deleteAccount() async {
    try {
      await _dio.delete<void>(ApiEndpoints.deleteAccount);
    } on DioException catch (error, stackTrace) {
      _captureIfServerOrNetworkError(error, stackTrace);
      throw ApiException.fromDioException(error);
    }
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> payload, {
    String? authToken,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        path,
        data: payload,
        options: Options(
          headers: {
            if (authToken != null && authToken.isNotEmpty)
              'Authorization': 'JWT $authToken',
          },
        ),
      );

      return response.data ?? <String, dynamic>{};
    } on DioException catch (error, stackTrace) {
      _sentryService.captureException(error, stackTrace: stackTrace);
      throw AuthException.fromDio(error);
    }
  }

  /// Checks whether mandatory student profile data has been collected.
  ///
  /// Calls `GET /api/v2.3/me/check_permission/`.
  /// - Returns `false` when `is_data_collected` is false or if the request
  ///   is redirected with HTTP 302 to `/settings/force/mobile/`.
  /// - **Fails open (returns `true`)** on non-302 errors (e.g. network timeout,
  ///   connectivity drop, 5xx): this is intentional to avoid blocking authenticated
  ///   students from accessing the app during transient network or backend glitches.
  ///   If the student's profile is actually incomplete, subsequent API requests
  ///   will still trigger a 302 redirect from the backend, which [AuthInterceptor]
  ///   catches reactively as a secondary line of defense.
  Future<bool> checkStudentDataCollected({
    bool throwOnParallelLogin = false,
  }) async {
    try {
      final response = await _dio.get(ApiEndpoints.checkStudentDataPermission);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return (data['is_data_collected'] as bool?) ?? true;
      }
      return true;
    } on DioException catch (error, stackTrace) {
      if (error.response?.statusCode == 302) {
        final location = error.response?.headers.value('location') ?? '';
        if (location.contains('/settings/force/')) {
          return false;
        }
      }
      if (throwOnParallelLogin &&
          error.response?.statusCode == 403 &&
          _isParallelLoginRestriction(error.response?.data)) {
        throw const ParallelLoginException();
      }
      _sentryService.captureException(
        error,
        stackTrace: stackTrace,
        tags: const {'feature': 'check_student_data_permission'},
      );
      // Intentionally fails open to avoid blocking users during transient network issues.
      // Subsequent API calls are still gated reactively via AuthInterceptor (302 handler).
      return true;
    }
  }

  static bool _isParallelLoginRestriction(dynamic data) {
    if (data is Map) return data['error_code'] == 'parallel_login_restriction';
    if (data is String) return data.contains('parallel_login_restriction');
    return false;
  }

  AuthApiResult _parseSession(Map<String, dynamic> body) {
    final authToken = (body['token'] ?? '').toString();

    if (authToken.isEmpty) {
      throw const AuthException('Auth API response missing access token');
    }

    return AuthApiResult(authToken: authToken);
  }

  Map<String, dynamic> _buildOtpIdentityPayload({
    required String phoneNumber,
    String? countryCode,
    String? email,
  }) {
    final payload = <String, dynamic>{};
    final normalizedPhone = _normalizePhone(phoneNumber);

    if (normalizedPhone != null) {
      payload['phone_number'] = normalizedPhone;
    }

    if (countryCode != null && countryCode.trim().isNotEmpty) {
      payload['country_code'] = countryCode.trim();
    }

    if (email != null && email.trim().isNotEmpty) {
      payload['email'] = email.trim();
    }

    return payload;
  }

  String? _normalizePhone(String rawPhone) {
    final digitsOnly = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.isEmpty) return null;
    return digitsOnly;
  }

  String _parseOtp(String rawOtp) {
    return rawOtp.trim();
  }
}
