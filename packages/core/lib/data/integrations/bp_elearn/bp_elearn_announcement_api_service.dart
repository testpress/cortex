import 'package:dio/dio.dart';

import '../../config/app_config.dart';
import '../../exceptions/api_exception.dart';
import 'models/bp_elearn_announcement_dto.dart';

const _announcementsEndpoint = '/mobileapi/announcements';
const _announcementDetailEndpoint = '/mobileapi/announcement';
const _announcementReadEndpoint = '/mobileapi/announcementread';

/// Client for Brilliant Pala Mobile API: Announcements.
class BPElearnAnnouncementApiService {
  final Dio _dio;
  final String _baseUrl;
  final String _apiKey;

  BPElearnAnnouncementApiService(this._dio, {String? baseUrl, String? apiKey})
    : _baseUrl = _normalizeBaseUrl(baseUrl ?? AppConfig.bpErpBaseUrl),
      _apiKey = (apiKey ?? AppConfig.bpErpApiKey).trim();

  static String _normalizeBaseUrl(String url) {
    final trimmed = url.trim();
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  Future<BPElearnAnnouncementListResponseDto> fetchAnnouncements({
    required String studentNo,
    int page = 1,
    int length = 10,
    int days = 90,
    int unread = 0,
  }) async {
    final json = await _postJson(_announcementsEndpoint, {
      'studentno': studentNo,
      'page': page,
      'length': length,
      'days': days,
      'unread': unread,
    });
    return BPElearnAnnouncementListResponseDto.fromJson(json);
  }

  Future<BPElearnAnnouncementDetailDto> fetchAnnouncementDetail({
    required String studentNo,
    required String id,
  }) async {
    final json = await _postJson(_announcementDetailEndpoint, {
      'studentno': studentNo,
      'id': id,
    });
    return BPElearnAnnouncementDetailDto.fromJson(json);
  }

  Future<bool> markAnnouncementRead({
    required String studentNo,
    required String id,
  }) async {
    final json = await _postJson(_announcementReadEndpoint, {
      'studentno': studentNo,
      'id': id,
    });
    final payload = json['data'];
    if (payload is Map) {
      return payload['read'] == true;
    }
    return true;
  }

  Future<Map<String, dynamic>> _postJson(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    if (_apiKey.isEmpty) {
      throw const ApiException(
        'missing_api_key',
        type: ApiErrorType.unknown,
        data: {'code': 'missing_api_key'},
      );
    }
    if (_baseUrl.isEmpty) {
      throw const ApiException(
        'missing_base_url',
        type: ApiErrorType.unknown,
        data: {'code': 'missing_base_url'},
      );
    }

    try {
      final response = await _dio.post<dynamic>(
        '$_baseUrl$endpoint',
        data: body,
        options: Options(
          headers: {
            'X-Api-Key': _apiKey,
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
          data: const {'code': 'malformed_response'},
        );
      }

      final json = Map<String, dynamic>.from(data);
      if (json['status'] == 'error') {
        throw _mapErrorPayload(json, statusCode: response.statusCode);
      }
      return json;
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['status'] == 'error') {
        throw _mapErrorPayload(
          Map<String, dynamic>.from(data),
          statusCode: e.response?.statusCode,
        );
      }
      throw ApiException.fromDioException(e);
    }
  }

  ApiException _mapErrorPayload(Map<String, dynamic> json, {int? statusCode}) {
    final code = json['code']?.toString() ?? '';
    final message = json['message']?.toString().trim();
    return ApiException(
      (message != null && message.isNotEmpty) ? message : 'unknown_error',
      type: _mapErrorType(code, statusCode),
      statusCode: statusCode,
      data: json,
    );
  }

  ApiErrorType _mapErrorType(String code, int? statusCode) {
    switch (code) {
      case 'unauthorized':
        return ApiErrorType.unauthorized;
      case 'forbidden':
        return ApiErrorType.forbidden;
      case 'not_found':
      case 'student_not_found':
      case 'announcement_not_found':
        return ApiErrorType.notFound;
      case 'rate_limited':
        return ApiErrorType.rateLimited;
      case 'invalid_request':
      case 'invalid_json':
      case 'payload_too_large':
        return ApiErrorType.badRequest;
      case 'server_error':
      case 'not_configured':
        return ApiErrorType.serverError;
      default:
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
}
