import 'dart:convert';
import 'dart:developer' as dev;

import 'package:shared_preferences/shared_preferences.dart';

import '../models/festive_campaign_dto.dart';

/// Persists the last fetched [FestiveCampaignDto] for instant & offline startup.
class FestiveCampaignLocalDataSource {
  FestiveCampaignLocalDataSource({required SharedPreferences sharedPreferences})
    : _sharedPreferences = sharedPreferences;

  static const String cacheKey = 'festive_campaign_cache';

  final SharedPreferences _sharedPreferences;

  Future<void> saveCampaign(FestiveCampaignDto campaign) async {
    if (!campaign.isActive) {
      await _sharedPreferences.remove(cacheKey);
      return;
    }
    await _sharedPreferences.setString(cacheKey, jsonEncode(campaign.toJson()));
  }

  FestiveCampaignDto? loadCampaign() {
    try {
      final raw = _sharedPreferences.getString(cacheKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final campaign = FestiveCampaignDto.fromJson(decoded);
      return campaign.isActive ? campaign : null;
    } catch (error, stackTrace) {
      dev.log(
        'Failed to parse cached festive campaign',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> clear() async {
    await _sharedPreferences.remove(cacheKey);
  }
}
