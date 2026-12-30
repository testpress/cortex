import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../network/dio_provider.dart';
import '../models/festive_campaign_dto.dart';
import '../repositories/festive_campaign_repository.dart';
import '../sources/festive_campaign_local_data_source.dart';
import '../sources/festive_campaign_remote_data_source.dart';
import 'shared_preferences_provider.dart';

final festiveCampaignRemoteDataSourceProvider =
    Provider<FestiveCampaignRemoteDataSource>((ref) {
      return FestiveCampaignRemoteDataSource(dio: ref.watch(dioProvider));
    });

final festiveCampaignLocalDataSourceProvider =
    Provider<FestiveCampaignLocalDataSource>((ref) {
      SharedPreferences? prefs;
      try {
        prefs = ref.watch(sharedPreferencesProvider);
      } catch (_) {
        // Tests that do not override sharedPreferencesProvider safely degrade to uncached mode.
        prefs = null;
      }
      return FestiveCampaignLocalDataSource(sharedPreferences: prefs);
    });

final festiveCampaignRepositoryProvider = Provider<FestiveCampaignRepository>((
  ref,
) {
  return FestiveCampaignRepository(
    remoteDataSource: ref.watch(festiveCampaignRemoteDataSourceProvider),
    localDataSource: ref.watch(festiveCampaignLocalDataSourceProvider),
  );
});

/// Currently active festive campaign from `/api/v3/festives/app/` (or cache).
final festiveCampaignProvider = StateProvider<FestiveCampaignDto?>(
  (ref) => null,
);

/// Coordinates cached startup reads, throttled foreground refreshes, and logout cleanup.
class FestiveCampaignSync {
  FestiveCampaignSync(this._ref);

  static const Duration _resumeRefreshCooldown = Duration(seconds: 30);

  final Ref _ref;
  Future<void>? _inFlight;
  DateTime? _lastSyncedAt;

  void loadCached() {
    final cached = _ref
        .read(festiveCampaignRepositoryProvider)
        .loadCachedCampaign();
    if (cached != null && _ref.read(festiveCampaignProvider) == null) {
      _ref.read(festiveCampaignProvider.notifier).state = cached;
    }
  }

  Future<void> refresh({bool force = false}) {
    if (_inFlight != null) return _inFlight!;

    final now = DateTime.now();
    if (!force &&
        _lastSyncedAt != null &&
        now.difference(_lastSyncedAt!) < _resumeRefreshCooldown) {
      return Future.value();
    }

    final task = () async {
      try {
        final campaign = await _ref
            .read(festiveCampaignRepositoryProvider)
            .refreshCampaign();
        _lastSyncedAt = DateTime.now();
        _ref.read(festiveCampaignProvider.notifier).state = campaign.isActive
            ? campaign
            : null;
      } catch (_) {
        // Retain cached campaign when offline or backend is temporarily unreachable.
      } finally {
        _inFlight = null;
      }
    }();
    _inFlight = task;
    return task;
  }

  Future<void> clear() async {
    _lastSyncedAt = null;
    _ref.read(festiveCampaignProvider.notifier).state = null;
    await _ref.read(festiveCampaignRepositoryProvider).clearCache();
  }
}

final festiveCampaignSyncProvider = Provider<FestiveCampaignSync>(
  FestiveCampaignSync.new,
);
