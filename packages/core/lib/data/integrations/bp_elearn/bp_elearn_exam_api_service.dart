import 'package:dio/dio.dart';

import '../../config/app_config.dart';
import '../../exceptions/api_exception.dart';
import 'models/bp_elearn_announcement_dto.dart';
import 'models/bp_elearn_paginated_response_dto.dart';

/// Client for Brilliant Pala exam results and mobile announcements APIs.
class BPElearnExamApiService {
  static const _examBaseUrl = 'https://65.108.62.51';
  static const _examEndpoint = '/studentexamapi';
  static const _examApiToken = '8ee49eb9f9e3477aa36d209657024cab';

  static const _announcementsBaseUrl = 'https://admissions.brilliantpala.org';
  static const _announcementsEndpoint = '/mobileapi/announcements';
  static const _announcementDetailEndpoint = '/mobileapi/announcement';
  static const _announcementReadEndpoint = '/mobileapi/announcementread';

  final Dio _dio;
  final Dio _announcementsDio;
  final String _announcementsApiKey;

  BPElearnExamApiService(this._dio, {Dio? announcementsDio, String? apiKey})
    : _announcementsDio = announcementsDio ?? _dio,
      _announcementsApiKey = (apiKey ?? AppConfig.brilliantPalaApiKey).trim();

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

  Future<AnnouncementPage> fetchAnnouncements({
    required String studentNo,
    int page = 1,
    int length = 10,
    int days = 90,
    int unread = 0,
  }) async {
    final json = await _postAnnouncement(_announcementsEndpoint, {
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
    final json = await _postAnnouncement(_announcementDetailEndpoint, {
      'studentno': studentNo,
      'id': id,
    });
    return AnnouncementDetail.fromJson(json);
  }

  Future<void> markAnnouncementRead({
    required String studentNo,
    required String id,
  }) async {
    await _postAnnouncement(_announcementReadEndpoint, {
      'studentno': studentNo,
      'id': id,
    });
  }

  Future<Map<String, dynamic>> _postAnnouncement(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    if (_announcementsApiKey.isEmpty) {
      throw const ApiException('Brilliant Pala API key is not configured.');
    }

    try {
      final response = await _announcementsDio.post<dynamic>(
        '$_announcementsBaseUrl$endpoint',
        data: body,
        options: Options(
          headers: {
            'X-Api-Key': _announcementsApiKey,
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Cache-Control': 'no-store',
          },
        ),
      );
      final data = response.data;
      if (data is! Map) {
        throw ApiException(
          'Invalid announcements response.',
          type: ApiErrorType.malformedResponse,
          statusCode: response.statusCode,
        );
      }
      final json = Map<String, dynamic>.from(data);
      if (json['status'] == 'error') {
        throw ApiException(
          json['message']?.toString() ?? 'Unknown error',
          statusCode: response.statusCode,
          data: json,
        );
      }
      return json;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
