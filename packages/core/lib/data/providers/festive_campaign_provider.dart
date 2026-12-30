import 'dart:developer' as dev;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/festive_campaign_dto.dart';
import '../repositories/festive_campaign_repository.dart';
import '../sources/data_source_provider.dart';
import '../sources/festive_campaign_local_data_source.dart';
import 'shared_preferences_provider.dart';

part 'festive_campaign_provider.g.dart';

final festiveCampaignLocalDataSourceProvider =
    Provider<FestiveCampaignLocalDataSource>((ref) {
      return FestiveCampaignLocalDataSource(
        sharedPreferences: ref.watch(sharedPreferencesProvider),
      );
    });

final festiveCampaignRepositoryProvider = Provider<FestiveCampaignRepository>((
  ref,
) {
  return FestiveCampaignRepository(
    remoteDataSource: ref.watch(dataSourceProvider),
    localDataSource: ref.watch(festiveCampaignLocalDataSourceProvider),
  );
});

/// Manages the active festive campaign fetched from `/api/v3/festives/app/`
/// with offline cache hydration, throttled resume refreshes, and logout cleanup.
@Riverpod(keepAlive: true)
class FestiveCampaign extends _$FestiveCampaign {
  static const Duration _resumeRefreshCooldown = Duration(seconds: 30);

  Future<void>? _inFlight;
  DateTime? _lastSyncedAt;

  @override
  FestiveCampaignDto? build() => null;

  void loadCached() {
    final cached = ref
        .read(festiveCampaignRepositoryProvider)
        .loadCachedCampaign();
    if (cached != null && state == null) {
      state = cached;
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
        final campaign = await ref
            .read(festiveCampaignRepositoryProvider)
            .refreshCampaign();
        _lastSyncedAt = DateTime.now();
        state = campaign.isActive ? campaign : null;
      } catch (error, stackTrace) {
        // Retain cached campaign when offline or backend is unreachable.
        dev.log(
          'Failed to refresh festive campaign',
          error: error,
          stackTrace: stackTrace,
        );
      } finally {
        _inFlight = null;
      }
    }();
    _inFlight = task;
    return task;
  }

  Future<void> clear() async {
    _lastSyncedAt = null;
    state = null;
    await ref.read(festiveCampaignRepositoryProvider).clearCache();
  }
}
