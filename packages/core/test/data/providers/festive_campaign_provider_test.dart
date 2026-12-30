import 'package:core/core.dart';
import 'package:core/data/providers/shared_preferences_provider.dart';
import 'package:core/data/sources/data_source.dart';
import 'package:core/data/sources/data_source_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDataSource extends Fake implements DataSource {
  FestiveCampaignDto? nextCampaign;
  Object? error;
  int fetchCount = 0;

  @override
  Future<FestiveCampaignDto> getFestiveCampaign() async {
    fetchCount++;
    if (error != null) throw error!;
    return nextCampaign ?? const FestiveCampaignDto();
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
        dto
            .validVideoOverlayUriFor(apiBaseUrl: 'https://rays.testpress.in')
            .toString(),
        'https://rays.testpress.in/festives/app/video-player/?v=1.3',
      );
    });

    test(
      'treats empty/null fields as inactive and fails closed on empty allowlist or foreign hosts',
      () {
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
        expect(
          unsafe.validVideoOverlayUriFor(
            apiBaseUrl: 'https://rays.testpress.in',
          ),
          isNull,
        );

        // Fails closed when no allowed host is configured.
        const raysOverlay = FestiveCampaignDto(
          occasion: 'new_year',
          videoPlayerOverlayUrl:
              'https://rays.testpress.in/festives/app/video-player/?v=1.3',
        );
        expect(raysOverlay.validVideoOverlayUriFor(), isNull);
        expect(raysOverlay.validVideoOverlayUri, isNull);

        const foreignHost = FestiveCampaignDto(
          occasion: 'new_year',
          videoPlayerOverlayUrl: 'https://evil.example/overlay',
        );
        expect(
          foreignHost.validVideoOverlayUriFor(
            apiBaseUrl: 'https://rays.testpress.in',
          ),
          isNull,
        );
        expect(
          foreignHost.validVideoOverlayUriFor(
            apiBaseUrl: 'https://rays.testpress.in',
            whiteLabeledHost: 'evil.example',
          ),
          isNotNull,
        );
      },
    );
  });

  group('FestiveCampaign provider', () {
    test(
      'caches fetched campaign, serves offline cache, and clears on disable/logout',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final fakeSource = _FakeDataSource()
          ..nextCampaign = const FestiveCampaignDto(
            occasion: 'new_year',
            videoPlayerOverlayUrl:
                'https://rays.testpress.in/festives/app/video-player/?v=1.3',
          );

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            dataSourceProvider.overrideWithValue(fakeSource),
          ],
        );
        addTearDown(container.dispose);

        await container
            .read(festiveCampaignProvider.notifier)
            .refresh(force: true);
        expect(container.read(festiveCampaignProvider)?.occasion, 'new_year');
        expect(
          prefs.getString(FestiveCampaignLocalDataSource.cacheKey),
          contains('new_year'),
        );

        // Offline startup retains cached campaign even when refresh fails.
        final offlineSource = _FakeDataSource()..error = Exception('offline');
        final offlineContainer = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            dataSourceProvider.overrideWithValue(offlineSource),
          ],
        );
        addTearDown(offlineContainer.dispose);

        offlineContainer.read(festiveCampaignProvider.notifier).loadCached();
        expect(
          offlineContainer.read(festiveCampaignProvider)?.occasion,
          'new_year',
        );
        await offlineContainer
            .read(festiveCampaignProvider.notifier)
            .refresh(force: true);
        expect(
          offlineContainer.read(festiveCampaignProvider)?.occasion,
          'new_year',
        );
        expect(offlineSource.fetchCount, 1);

        // Cooldown prevents immediate retry after a failed refresh.
        await offlineContainer.read(festiveCampaignProvider.notifier).refresh();
        expect(offlineSource.fetchCount, 1);

        // Disabling on backend immediately clears state and cache.
        fakeSource
          ..error = null
          ..nextCampaign = const FestiveCampaignDto();
        await container
            .read(festiveCampaignProvider.notifier)
            .refresh(force: true);
        expect(container.read(festiveCampaignProvider), isNull);
        expect(
          prefs.getString(FestiveCampaignLocalDataSource.cacheKey),
          isNull,
        );

        // Re-enable then verify logout clear().
        fakeSource.nextCampaign = const FestiveCampaignDto(
          occasion: 'christmas',
        );
        await container
            .read(festiveCampaignProvider.notifier)
            .refresh(force: true);
        expect(container.read(festiveCampaignProvider)?.occasion, 'christmas');

        await container.read(festiveCampaignProvider.notifier).clear();
        expect(container.read(festiveCampaignProvider), isNull);
        expect(
          prefs.getString(FestiveCampaignLocalDataSource.cacheKey),
          isNull,
        );
      },
    );
  });
}
