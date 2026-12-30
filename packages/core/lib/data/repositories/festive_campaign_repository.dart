import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/festive_campaign_dto.dart';
import '../sources/data_source.dart';
import '../sources/data_source_provider.dart';

/// Repository for fetching the active festive campaign from the remote API.
class FestiveCampaignRepository {
  const FestiveCampaignRepository({required DataSource dataSource})
    : _dataSource = dataSource;

  final DataSource _dataSource;

  Future<FestiveCampaignDto> getCampaign() {
    return _dataSource.getFestiveCampaign();
  }
}

/// Provides the [FestiveCampaignRepository] instance.
final festiveCampaignRepositoryProvider = Provider<FestiveCampaignRepository>((
  ref,
) {
  return FestiveCampaignRepository(dataSource: ref.watch(dataSourceProvider));
});
