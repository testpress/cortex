import 'package:core/data/data.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
  TestWidgetsFlutterBinding.ensureInitialized();

  const connectivityChannel = MethodChannel(
    'dev.fluttercommunity.plus/connectivity',
  );
  late bool isOnline;

  setUp(() {
    isOnline = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          connectivityChannel,
          (call) async => isOnline ? ['wifi'] : ['none'],
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(connectivityChannel, null);
  });

  group('FestiveCampaignDto', () {
    test('parses payload and accepts valid HTTPS CDN or CNAME URLs', () {
      final dto = FestiveCampaignDto.fromJson({
        'occasion': ' New_Year ',
        'video_player_overlay_url':
            'https://cdn.example.com/festives/app/video-player/?v=1.3',
      });

      expect(dto.occasion, 'new_year');
      expect(dto.isActive, isTrue);
      expect(
        dto.validVideoOverlayUri.toString(),
        'https://cdn.example.com/festives/app/video-player/?v=1.3',
      );
    });

    test(
      'treats null occasion as inactive and rejects non-HTTPS overlay URLs',
      () {
        final inactive = FestiveCampaignDto.fromJson({
          'occasion': null,
          'video_player_overlay_url': '',
        });
        expect(inactive.isActive, isFalse);
        expect(inactive.validVideoOverlayUri, isNull);

        const httpUrl = FestiveCampaignDto(
          occasion: 'new_year',
          videoPlayerOverlayUrl: 'http://rays.testpress.in/overlay',
        );
        expect(httpUrl.validVideoOverlayUri, isNull);

        const badScheme = FestiveCampaignDto(
          occasion: 'new_year',
          videoPlayerOverlayUrl: 'javascript:alert(1)',
        );
        expect(badScheme.validVideoOverlayUri, isNull);
      },
    );
  });

  group('festiveCampaignProvider', () {
    test('fetches active campaign when authenticated and online', () async {
      final fakeSource = _FakeDataSource()
        ..nextCampaign = const FestiveCampaignDto(
          occasion: 'new_year',
          videoPlayerOverlayUrl:
              'https://rays.testpress.in/festives/app/video-player/?v=1.3',
        );

      final container = ProviderContainer(
        overrides: [
          isAuthenticatedProvider.overrideWithValue(true),
          dataSourceProvider.overrideWithValue(fakeSource),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(festiveCampaignProvider.future);
      expect(result?.occasion, 'new_year');
      expect(fakeSource.fetchCount, 1);
    });

    test('skips API request when offline or unauthenticated', () async {
      final fakeSource = _FakeDataSource()
        ..nextCampaign = const FestiveCampaignDto(occasion: 'new_year');

      isOnline = false;
      final offlineContainer = ProviderContainer(
        overrides: [
          isAuthenticatedProvider.overrideWithValue(true),
          dataSourceProvider.overrideWithValue(fakeSource),
        ],
      );
      addTearDown(offlineContainer.dispose);

      expect(
        await offlineContainer.read(festiveCampaignProvider.future),
        isNull,
      );
      expect(fakeSource.fetchCount, 0);

      isOnline = true;
      final loggedOutContainer = ProviderContainer(
        overrides: [
          isAuthenticatedProvider.overrideWithValue(false),
          dataSourceProvider.overrideWithValue(fakeSource),
        ],
      );
      addTearDown(loggedOutContainer.dispose);

      expect(
        await loggedOutContainer.read(festiveCampaignProvider.future),
        isNull,
      );
      expect(fakeSource.fetchCount, 0);
    });

    test('returns null cleanly when remote fetch fails', () async {
      final fakeSource = _FakeDataSource()..error = Exception('server error');
      final container = ProviderContainer(
        overrides: [
          isAuthenticatedProvider.overrideWithValue(true),
          dataSourceProvider.overrideWithValue(fakeSource),
        ],
      );
      addTearDown(container.dispose);

      expect(await container.read(festiveCampaignProvider.future), isNull);
      expect(fakeSource.fetchCount, 1);
    });
  });
}
