import 'package:dio/dio.dart';

import '../../network/api_endpoints.dart';
import '../../network/network_utils.dart';
import '../models/festive_campaign_dto.dart';

/// Fetches the active mobile festive campaign from the Testpress backend.
class FestiveCampaignRemoteDataSource {
  FestiveCampaignRemoteDataSource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<FestiveCampaignDto> fetchCampaign() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.festivesApp,
      );
      if (response.data == null) {
        return const FestiveCampaignDto();
      }
      return FestiveCampaignDto.fromJson(response.data!);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
