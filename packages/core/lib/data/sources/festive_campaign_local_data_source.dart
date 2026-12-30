import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/festive_campaign_dto.dart';

/// Persists the last fetched [FestiveCampaignDto] for instant & offline startup.
class FestiveCampaignLocalDataSource {
  FestiveCampaignLocalDataSource({SharedPreferences? sharedPreferences})
    : _sharedPreferences = sharedPreferences;

  static const String cacheKey = 'festive_campaign_cache';

  final SharedPreferences? _sharedPreferences;

  Future<void> saveCampaign(FestiveCampaignDto campaign) async {
    final prefs = _sharedPreferences;
    if (prefs == null) return;
    if (!campaign.isActive) {
      await prefs.remove(cacheKey);
      return;
    }
    await prefs.setString(cacheKey, jsonEncode(campaign.toJson()));
  }

  FestiveCampaignDto? loadCampaign() {
    final prefs = _sharedPreferences;
    if (prefs == null) return null;
    try {
      final raw = prefs.getString(cacheKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final campaign = FestiveCampaignDto.fromJson(decoded);
      return campaign.isActive ? campaign : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    final prefs = _sharedPreferences;
    if (prefs == null) return;
    await prefs.remove(cacheKey);
  }
}
