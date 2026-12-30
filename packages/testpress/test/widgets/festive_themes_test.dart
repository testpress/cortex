import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testpress/widgets/christmas_decorations.dart';
import 'package:testpress/widgets/festive_ambient_overlay.dart';
import 'package:testpress/widgets/festive_occasion_meta.dart';
import 'package:testpress/widgets/festive_sidebar_card.dart';

class _TestFestiveCampaign extends FestiveCampaign {
  @override
  FestiveCampaignDto? build() => null;

  void setCampaign(FestiveCampaignDto? value) {
    state = value;
  }
}

void main() {
  Widget wrap(Widget child, {bool disableAnimations = false}) {
    return MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: LocalizationProvider(
        child: Localizations(
          locale: const Locale('en'),
          delegates: LocalizationProvider.delegates,
          child: Builder(
            builder: (context) => DesignProvider(
              config: DesignConfig.defaults(context: context),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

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

    test('festiveUpcomingYear matches backend upcoming year calculation', () {
      expect(festiveUpcomingYear(DateTime(2026, 12, 31)), 2027);
      expect(festiveUpcomingYear(DateTime(2027, 1, 1)), 2027);
    });
  });

  group('New Year web-matched UI widgets', () {
    testWidgets(
      'FestiveAmbientOverlay paints confetti when motion allowed and hides under reduced motion',
      (tester) async {
        await tester.pumpWidget(
          wrap(const FestiveAmbientOverlay(occasion: 'new_year')),
        );
        expect(find.byType(CustomPaint), findsOneWidget);

        await tester.pumpWidget(
          wrap(
            const FestiveAmbientOverlay(occasion: 'new_year'),
            disableAnimations: true,
          ),
        );
        expect(find.byType(CustomPaint), findsNothing);
      },
    );

    testWidgets(
      'FestiveSidebarCard uses AppText, localized copy, and container semantics',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const FestiveSidebarCard(occasion: 'new_year', isOpen: true),
            disableAnimations: true,
          ),
        );

        expect(find.byType(AppText), findsNWidgets(2));
        expect(find.text('Happy New Year!'), findsOneWidget);
        expect(find.text('New goals. A fresh start.'), findsOneWidget);
        expect(
          find.bySemanticsLabel('Happy New Year! New goals. A fresh start.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('AppDrawer displays optional footer below sections', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          AppDrawer(
            isOpen: true,
            onClose: () {},
            sections: const [AppDrawerSection(items: [])],
            footer: const FestiveSidebarCard(
              occasion: 'new_year',
              isOpen: true,
            ),
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();

      expect(find.text('Happy New Year!'), findsOneWidget);
      expect(find.text('New goals. A fresh start.'), findsOneWidget);
    });
  });
}
