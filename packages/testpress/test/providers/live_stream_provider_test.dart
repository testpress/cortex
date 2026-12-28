import 'package:core/data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testpress/providers/live_stream_provider.dart';

void main() {
  tearDown(() {
    AppConfig.enableLiveClassesOverride = null;
  });

  group('LiveStreamList when AppConfig.enableLiveClasses is false', () {
    test(
      'build yields empty list and refresh is a no-op without accessing repository',
      () async {
        AppConfig.enableLiveClassesOverride = false;
        var repoAccessed = false;

        final container = ProviderContainer(
          overrides: [
            liveClassesRepositoryProvider.overrideWith((ref) async {
              repoAccessed = true;
              throw StateError('Should not be accessed');
            }),
          ],
        );
        addTearDown(container.dispose);

        final items = await container.read(liveStreamListProvider.future);
        expect(items, isEmpty);

        await container.read(liveStreamListProvider.notifier).refresh();
        expect(repoAccessed, isFalse);
      },
    );
  });
}
