import '../models/festive_campaign_dto.dart';
import '../sources/festive_campaign_local_data_source.dart';
import '../sources/festive_campaign_remote_data_source.dart';

/// Coordinates backend festive campaign fetches and offline cache storage.
class FestiveCampaignRepository {
  FestiveCampaignRepository({
    required FestiveCampaignRemoteDataSource remoteDataSource,
    required FestiveCampaignLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final FestiveCampaignRemoteDataSource _remoteDataSource;
  final FestiveCampaignLocalDataSource _localDataSource;

  FestiveCampaignDto? loadCachedCampaign() {
    return _localDataSource.loadCampaign();
  }

  Future<FestiveCampaignDto> refreshCampaign() async {
    final campaign = await _remoteDataSource.fetchCampaign();
    await _localDataSource.saveCampaign(campaign);
    return campaign;
  }

  Future<void> clearCache() async {
    await _localDataSource.clear();
  }
}
