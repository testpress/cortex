import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testpress/widgets/christmas_decorations.dart';

class _TestFestiveCampaign extends FestiveCampaign {
  @override
  FestiveCampaignDto? build() => null;

  void setCampaign(FestiveCampaignDto? value) {
    state = value;
  }
}

void main() {
  tearDown(() {
    christmasDecorationsOverride = null;
  });

  group('Backend-driven festive occasion resolution', () {
    test(
      'tracks backend occasion and gates Christmas decorations strictly on christmas',
      () {
        final notifier = _TestFestiveCampaign();
        final container = ProviderContainer(
          overrides: [festiveCampaignProvider.overrideWith(() => notifier)],
        );
        addTearDown(container.dispose);

        expect(container.read(activeFestiveOccasionProvider), isNull);
        expect(container.read(christmasDecorationsActiveProvider), isFalse);

        notifier.setCampaign(const FestiveCampaignDto(occasion: 'new_year'));
        expect(container.read(activeFestiveOccasionProvider), 'new_year');
        expect(container.read(christmasDecorationsActiveProvider), isFalse);

        notifier.setCampaign(const FestiveCampaignDto(occasion: 'christmas'));
        expect(container.read(activeFestiveOccasionProvider), 'christmas');
        expect(container.read(christmasDecorationsActiveProvider), isTrue);

        notifier.setCampaign(null);
        expect(container.read(activeFestiveOccasionProvider), isNull);
        expect(container.read(christmasDecorationsActiveProvider), isFalse);
      },
    );
  });
}
