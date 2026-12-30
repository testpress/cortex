import 'package:core/data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRemoteDataSource implements FestiveCampaignRemoteDataSource {
  FestiveCampaignDto? nextResult;
  Object? error;
  int fetchCount = 0;

  @override
  Future<FestiveCampaignDto> fetchCampaign() async {
    fetchCount++;
    if (error != null) throw error!;
    return nextResult ?? const FestiveCampaignDto();
  }
}

void main() {
  group('FestiveCampaignDto', () {
    test('parses active payload and validates http/https overlay URI', () {
      final dto = FestiveCampaignDto.fromJson({
        'occasion': ' New_Year ',
        'video_player_overlay_url':
            'https://rays.testpress.in/festives/app/video-player/?v=1.3',
      });

      expect(dto.occasion, 'new_year');
      expect(dto.isActive, isTrue);
      expect(
        dto.validVideoOverlayUri.toString(),
        'https://rays.testpress.in/festives/app/video-player/?v=1.3',
      );
    });

    test('treats empty/null fields as inactive and rejects unsafe URIs', () {
      final inactive = FestiveCampaignDto.fromJson({
        'occasion': null,
        'video_player_overlay_url': null,
      });
      expect(inactive.isActive, isFalse);
      expect(inactive.validVideoOverlayUri, isNull);

      const unsafe = FestiveCampaignDto(
        occasion: 'new_year',
        videoPlayerOverlayUrl: 'javascript:alert(1)',
      );
      expect(unsafe.validVideoOverlayUri, isNull);
    });
  });

  group('FestiveCampaignSync', () {
    test(
      'caches fetched campaign, serves offline cache, and clears on disable/logout',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final remote = _FakeRemoteDataSource()
          ..nextResult = const FestiveCampaignDto(
            occasion: 'new_year',
            videoPlayerOverlayUrl:
                'https://rays.testpress.in/festives/app/video-player/?v=1.3',
          );

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            festiveCampaignRemoteDataSourceProvider.overrideWithValue(remote),
          ],
        );
        addTearDown(container.dispose);

        // Refresh saves to memory and SharedPreferences.
        await container.read(festiveCampaignSyncProvider).refresh(force: true);
        expect(container.read(festiveCampaignProvider)?.occasion, 'new_year');
        expect(
          prefs.getString(FestiveCampaignLocalDataSource.cacheKey),
          contains('new_year'),
        );

        // Offline startup retains cached campaign even when refresh fails.
        final offlineRemote = _FakeRemoteDataSource()
          ..error = Exception('offline');
        final offlineContainer = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            festiveCampaignRemoteDataSourceProvider.overrideWithValue(
              offlineRemote,
            ),
          ],
        );
        addTearDown(offlineContainer.dispose);

        offlineContainer.read(festiveCampaignSyncProvider).loadCached();
        expect(
          offlineContainer.read(festiveCampaignProvider)?.occasion,
          'new_year',
        );
        await offlineContainer
            .read(festiveCampaignSyncProvider)
            .refresh(force: true);
        expect(
          offlineContainer.read(festiveCampaignProvider)?.occasion,
          'new_year',
        );

        // Disabling on backend immediately clears state and cache.
        remote
          ..error = null
          ..nextResult = const FestiveCampaignDto();
        await container.read(festiveCampaignSyncProvider).refresh(force: true);
        expect(container.read(festiveCampaignProvider), isNull);
        expect(
          prefs.getString(FestiveCampaignLocalDataSource.cacheKey),
          isNull,
        );

        // Re-enable then verify logout clear().
        remote.nextResult = const FestiveCampaignDto(occasion: 'christmas');
        await container.read(festiveCampaignSyncProvider).refresh(force: true);
        expect(container.read(festiveCampaignProvider)?.occasion, 'christmas');

        await container.read(festiveCampaignSyncProvider).clear();
        expect(container.read(festiveCampaignProvider), isNull);
        expect(
          prefs.getString(FestiveCampaignLocalDataSource.cacheKey),
          isNull,
        );
      },
    );
  });
}
