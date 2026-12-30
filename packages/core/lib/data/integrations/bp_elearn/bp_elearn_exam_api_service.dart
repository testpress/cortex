import 'dart:async';

import 'package:dio/dio.dart';

import '../../config/app_config.dart';
import '../../exceptions/api_exception.dart';
import 'models/bp_elearn_announcement_dto.dart';
import 'models/bp_elearn_paginated_response_dto.dart';
import 'models/bp_elearn_performance_dto.dart';

/// Client for Brilliant Pala exam results, performance analysis, and mobile
/// announcements APIs.
class BPElearnExamApiService {
  static const _examBaseUrl = 'https://65.108.62.51';
  static const _examEndpoint = '/studentexamapi';
  static const _examApiToken = '8ee49eb9f9e3477aa36d209657024cab';

  static const _erpBaseUrl = 'https://admissions.brilliantpala.org';
  static const _announcementsEndpoint = '/mobileapi/announcements';
  static const _announcementDetailEndpoint = '/mobileapi/announcement';
  static const _announcementReadEndpoint = '/mobileapi/announcementread';

  static const _performancePrefix = '/performanceapi';
  static const _perfFiltersEndpoint = '$_performancePrefix/filters';
  static const _perfOverviewEndpoint = '$_performancePrefix/overview';
  static const _perfDashboardEndpoint = '$_performancePrefix/dashboard';
  static const _perfLeaderboardEndpoint = '$_performancePrefix/leaderboard';
  static const _perfSubjectBoardEndpoint = '$_performancePrefix/subjectboard';
  static const _perfHistoryEndpoint = '$_performancePrefix/history';

  static const Map<String, ApiErrorType> _errorCodeMap = {
    'unauthorized': ApiErrorType.unauthorized,
    'forbidden': ApiErrorType.forbidden,
    'not_found': ApiErrorType.notFound,
    'student_not_found': ApiErrorType.notFound,
    'announcement_not_found': ApiErrorType.notFound,
    'rate_limited': ApiErrorType.rateLimited,
    'invalid_request': ApiErrorType.badRequest,
    'invalid_json': ApiErrorType.badRequest,
    'payload_too_large': ApiErrorType.badRequest,
    'server_error': ApiErrorType.serverError,
    'not_configured': ApiErrorType.serverError,
  };

  final Dio _dio;
  final Dio _erpDio;
  final String _erpApiKey;
  final String _erpBaseUrlOverride;
  final Duration _initialRetryDelay;

  BPElearnExamApiService(
    this._dio, {
    Dio? announcementsDio,
    String? apiKey,
    String? erpBaseUrl,
    Duration initialRetryDelay = const Duration(seconds: 2),
  }) : _erpDio = announcementsDio ?? _dio,
       _erpApiKey = (apiKey ?? AppConfig.brilliantPalaApiKey).trim(),
       _erpBaseUrlOverride = (erpBaseUrl ?? _erpBaseUrl).trim(),
       _initialRetryDelay = initialRetryDelay;

  Future<BPElearnPaginatedResponseDto> fetchExamResults({
    required String studentNo,
    required int pageNo,
    required int limit,
    required String examType,
  }) async {
    final response = await _dio.post(
      '$_examBaseUrl$_examEndpoint',
      data: {
        'token': _examApiToken,
        'studentno': studentNo,
        'pageno': pageNo,
        'limit': limit,
        'examtype': examType,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    return BPElearnPaginatedResponseDto.fromJson(response.data);
  }

  Future<PerformanceFiltersData> fetchPerformanceFilters({
    required String studentNo,
    String? type,
    dynamic year,
  }) async {
    final json = await _postErpJson(_perfFiltersEndpoint, {
      'studentno': studentNo,
      if (type != null && type.isNotEmpty) 'type': type,
      'year': ?year,
    });
    return PerformanceFiltersData.fromJson(_extractDataMap(json));
  }

  Future<PerformanceOverviewData> fetchPerformanceOverview({
    required String studentNo,
    String? type,
    int? year,
    int? month,
    String? subject,
  }) async {
    final json = await _postErpJson(_perfOverviewEndpoint, {
      'studentno': studentNo,
      if (type != null && type.isNotEmpty) 'type': type,
      'year': ?year,
      'month': ?month,
      if (subject != null && subject.isNotEmpty) 'subject': subject,
    });
    return PerformanceOverviewData.fromJson(_extractDataMap(json));
  }

  Future<PerformanceDashboardData> fetchPerformanceDashboard({
    required String studentNo,
    String? type,
    int? year,
    int? month,
    String? subject,
  }) async {
    final json = await _postErpJson(_perfDashboardEndpoint, {
      'studentno': studentNo,
      if (type != null && type.isNotEmpty) 'type': type,
      'year': ?year,
      'month': ?month,
      if (subject != null && subject.isNotEmpty) 'subject': subject,
    });
    return PerformanceDashboardData.fromJson(_extractDataMap(json));
  }

  Future<PerformanceLeaderboardData> fetchPerformanceLeaderboard({
    required String studentNo,
    String? type,
    int? year,
    int? month,
    String? subject,
    int? limit,
  }) async {
    final json = await _postErpJson(_perfLeaderboardEndpoint, {
      'studentno': studentNo,
      if (type != null && type.isNotEmpty) 'type': type,
      'year': ?year,
      'month': ?month,
      if (subject != null && subject.isNotEmpty) 'subject': subject,
      'limit': ?limit,
    });
    return PerformanceLeaderboardData.fromJson(_extractDataMap(json));
  }

  Future<PerformanceSubjectBoardData> fetchPerformanceSubjectBoard({
    required String studentNo,
    String? type,
    int? year,
    int? month,
    String? subject,
    int? limit,
  }) async {
    final json = await _postErpJson(_perfSubjectBoardEndpoint, {
      'studentno': studentNo,
      if (type != null && type.isNotEmpty) 'type': type,
      'year': ?year,
      'month': ?month,
      if (subject != null && subject.isNotEmpty) 'subject': subject,
      'limit': ?limit,
    });
    return PerformanceSubjectBoardData.fromJson(_extractDataMap(json));
  }

  Future<PerformanceHistoryData> fetchPerformanceHistory({
    required String studentNo,
    String? type,
    int? year,
    int? month,
    String? subject,
    int page = 1,
    int length = 5,
  }) async {
    final json = await _postErpJson(_perfHistoryEndpoint, {
      'studentno': studentNo,
      if (type != null && type.isNotEmpty) 'type': type,
      'year': ?year,
      'month': ?month,
      if (subject != null && subject.isNotEmpty) 'subject': subject,
      'page': page,
      'length': length,
    });
    return PerformanceHistoryData.fromJson(_extractDataMap(json));
  }

  Map<String, dynamic> _extractDataMap(Map<String, dynamic> json) {
    final raw = json['data'];
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    throw const ApiException(
      'empty_data',
      type: ApiErrorType.malformedResponse,
    );
  }

  Future<AnnouncementPage> fetchAnnouncements({
    required String studentNo,
    int page = 1,
    int length = 10,
    int days = 90,
    int unread = 0,
  }) async {
    final json = await _postErpJson(_announcementsEndpoint, {
      'studentno': studentNo,
      'page': page,
      'length': length,
      'days': days,
      'unread': unread,
    });
    return AnnouncementPage.fromJson(json);
  }

  Future<AnnouncementDetail> fetchAnnouncementDetail({
    required String studentNo,
    required String id,
  }) async {
    final json = await _postErpJson(_announcementDetailEndpoint, {
      'studentno': studentNo,
      'id': id,
    });
    return AnnouncementDetail.fromJson(json);
  }

  Future<void> markAnnouncementRead({
    required String studentNo,
    required String id,
  }) async {
    await _postErpJson(_announcementReadEndpoint, {
      'studentno': studentNo,
      'id': id,
    });
  }

  Future<Map<String, dynamic>> _postErpJson(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    if (_erpApiKey.isEmpty) {
      throw const ApiException(
        'missing_api_key',
        type: ApiErrorType.unauthorized,
      );
    }

    const maxAttempts = 3;
    var delay = _initialRetryDelay;

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final response = await _erpDio.post<dynamic>(
          '$_erpBaseUrlOverride$endpoint',
          data: body,
          options: Options(
            headers: {
              'X-Api-Key': _erpApiKey,
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Cache-Control': 'no-store',
            },
          ),
        );
        final data = response.data;
        if (data is! Map) {
          throw ApiException(
            'malformed_response',
            type: ApiErrorType.malformedResponse,
            statusCode: response.statusCode,
          );
        }
        final json = Map<String, dynamic>.from(data);
        if (json['status'] == 'error') {
          throw _mapErrorPayload(json, statusCode: response.statusCode);
        }
        return json;
      } on DioException catch (e) {
        final statusCode = e.response?.statusCode;
        final shouldRetry =
            attempt < maxAttempts && (statusCode == 500 || statusCode == 503);
        if (shouldRetry) {
          if (delay > Duration.zero) {
            await Future<void>.delayed(delay);
            delay *= 2;
          }
          continue;
        }

        final data = e.response?.data;
        final retryAfter = int.tryParse(
          e.response?.headers.value('retry-after') ?? '',
        );
        if (data is Map && data['status'] == 'error') {
          throw _mapErrorPayload(
            Map<String, dynamic>.from(data),
            statusCode: statusCode,
            retryAfterSeconds: retryAfter,
          );
        }
        if (retryAfter != null) {
          throw ApiException(
            e.message ?? 'rate_limited',
            type: _mapErrorType('', statusCode),
            statusCode: statusCode,
            data: {'retry_after': retryAfter},
          );
        }
        throw ApiException.fromDioException(e);
      }
    }

    throw const ApiException('server_error', type: ApiErrorType.serverError);
  }

  ApiException _mapErrorPayload(
    Map<String, dynamic> json, {
    int? statusCode,
    int? retryAfterSeconds,
  }) {
    final code = json['code']?.toString() ?? '';
    final message = json['message']?.toString().trim();
    final payload = Map<String, dynamic>.from(json);
    if (retryAfterSeconds != null) {
      payload['retry_after'] = retryAfterSeconds;
    }
    return ApiException(
      (message != null && message.isNotEmpty) ? message : 'unknown_error',
      type: _mapErrorType(code, statusCode),
      statusCode: statusCode,
      data: payload,
    );
  }

  ApiErrorType _mapErrorType(String code, int? statusCode) {
    final mapped = _errorCodeMap[code];
    if (mapped != null) return mapped;
    if (statusCode == 401) return ApiErrorType.unauthorized;
    if (statusCode == 403) return ApiErrorType.forbidden;
    if (statusCode == 404) return ApiErrorType.notFound;
    if (statusCode == 429) return ApiErrorType.rateLimited;
    if (statusCode != null && statusCode >= 500) {
      return ApiErrorType.serverError;
    }
    return ApiErrorType.unknown;
  }
}
