import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:testpress/navigation/app_router.dart';
import 'package:testpress/screens/dashboard/widgets/dashboard_header_widget.dart';
import 'package:testpress/screens/dashboard/widgets/dashboard_santa_greeting.dart';
import 'package:testpress/screens/dashboard/widgets/greeting_section_widget.dart';
import 'package:testpress/widgets/christmas_decorations.dart';

void main() {
  Widget wrap(Widget child, {bool disableAnimations = false}) {
    return MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Builder(
        builder: (context) => DesignProvider(
          config: DesignConfig.defaults(context: context),
          child: Directionality(textDirection: TextDirection.ltr, child: child),
        ),
      ),
    );
  }

  Finder activeHollyFinder() => find.descendant(
    of: find.byType(ChristmasTabIcon),
    matching: find.byType(CustomPaint),
  );

  group('Christmas tab decorations', () {
    tearDown(() {
      christmasDecorationsOverride = null;
    });

    test('NavTab attaches ChristmasTabIcon only when decorations enabled', () {
      christmasDecorationsOverride = false;
      expect(NavTab.home.toTabItem().iconBuilder, isNull);

      christmasDecorationsOverride = true;
      expect(NavTab.home.toTabItem().iconBuilder, isNotNull);
    });

    testWidgets(
      'ChristmasTabIcon paints holly only on active tab and settles',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const Row(
              children: [
                ChristmasTabIcon(
                  icon: LucideIcons.home,
                  isActive: true,
                  color: Color(0xFF000000),
                  size: 20,
                ),
                ChristmasTabIcon(
                  icon: LucideIcons.bookOpen,
                  isActive: false,
                  color: Color(0xFF666666),
                  size: 20,
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(activeHollyFinder(), findsOneWidget);

        await tester.pumpWidget(
          wrap(
            const Row(
              children: [
                ChristmasTabIcon(
                  icon: LucideIcons.home,
                  isActive: false,
                  color: Color(0xFF666666),
                  size: 20,
                ),
                ChristmasTabIcon(
                  icon: LucideIcons.bookOpen,
                  isActive: true,
                  color: Color(0xFF000000),
                  size: 20,
                ),
              ],
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 140));
        expect(activeHollyFinder(), findsOneWidget);
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'AppTabBar with ChristmasTabBarOverlay plays pops and switches tabs',
      (tester) async {
        christmasDecorationsOverride = true;
        String activeId = NavTab.home.id;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              final items = [
                NavTab.home.toTabItem(),
                NavTab.study.toTabItem(),
                NavTab.store.toTabItem(),
                NavTab.profile.toTabItem(),
              ];
              return wrap(
                AppTabBar(
                  items: items,
                  activeItemId: activeId,
                  onTabChange: (id) => setState(() => activeId = id),
                  pillOverlayBuilder: (_, activeIndex, itemCount) =>
                      ChristmasTabBarOverlay(
                        activeIndex: activeIndex,
                        itemCount: itemCount,
                      ),
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ChristmasTabBarOverlay), findsOneWidget);
        expect(activeHollyFinder(), findsOneWidget);

        await tester.tap(find.text('Study'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(activeId, NavTab.study.id);
        await tester.pumpAndSettle();
      },
    );

    testWidgets('respects disableAnimations without running active loops', (
      tester,
    ) async {
      christmasDecorationsOverride = true;
      String activeId = NavTab.home.id;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            final items = [NavTab.home.toTabItem(), NavTab.study.toTabItem()];
            return wrap(
              AppTabBar(
                items: items,
                activeItemId: activeId,
                onTabChange: (id) => setState(() => activeId = id),
                pillOverlayBuilder: (_, activeIndex, itemCount) =>
                    ChristmasTabBarOverlay(
                      activeIndex: activeIndex,
                      itemCount: itemCount,
                    ),
              ),
              disableAnimations: true,
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Study'));
      await tester.pumpAndSettle();
      expect(activeId, NavTab.study.id);
      expect(activeHollyFinder(), findsOneWidget);
    });

    testWidgets(
      'ChristmasRailItemOverlay animates pops on landscape tab tap and respects reduced motion',
      (tester) async {
        christmasDecorationsOverride = true;
        Widget buildRail({required bool disableAnimations}) {
          String activeId = NavTab.home.id;
          return StatefulBuilder(
            builder: (context, setState) {
              final items = [NavTab.home.toTabItem(), NavTab.study.toTabItem()];
              return wrap(
                AppNavigationRail(
                  items: items,
                  activeItemId: activeId,
                  onTabChange: (id) => setState(() => activeId = id),
                  itemOverlayBuilder: (_, index, isActive) =>
                      ChristmasRailItemOverlay(
                        index: index,
                        isActive: isActive,
                      ),
                ),
                disableAnimations: disableAnimations,
              );
            },
          );
        }

        await tester.pumpWidget(buildRail(disableAnimations: false));
        await tester.pumpAndSettle();
        expect(find.byType(ChristmasRailItemOverlay), findsNWidgets(2));

        await tester.tap(find.text('Study'));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.byType(ChristmasRailItemOverlay), findsNWidgets(2));

        // Burst completes cleanly within 550ms without leaving active loops.
        await tester.pumpAndSettle();
        expect(activeHollyFinder(), findsOneWidget);

        await tester.pumpWidget(buildRail(disableAnimations: true));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Study'));
        await tester.pumpAndSettle();
        expect(activeHollyFinder(), findsOneWidget);
      },
    );

    testWidgets(
      'GreetingSectionWidget renders DashboardSnowman only when active',
      (tester) async {
        Widget buildGreeting({
          Object? appearance,
          bool disableAnimations = false,
        }) {
          return ProviderScope(
            overrides: [userProvider.overrideWith((ref) => Stream.value(null))],
            child: MediaQuery(
              data: MediaQueryData(disableAnimations: disableAnimations),
              child: DesignProvider(
                config: DesignConfig.defaults(),
                child: LocalizationProvider(
                  child: Builder(
                    builder: (context) {
                      final locale = LocalizationProvider.of(context).locale;
                      return Localizations(
                        locale: locale,
                        delegates: LocalizationProvider.delegates,
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: GreetingSectionWidget(
                            christmasAppearance: appearance,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        }

        await tester.pumpWidget(buildGreeting());
        await tester.pumpAndSettle();
        expect(find.byType(DashboardSnowman), findsNothing);
        final baselineHeight = tester
            .getSize(find.byType(GreetingSectionWidget))
            .height;

        await tester.pumpWidget(
          buildGreeting(appearance: Object(), disableAnimations: true),
        );
        await tester.pumpAndSettle();
        expect(find.byType(DashboardSnowman), findsOneWidget);
        expect(
          tester.getSize(find.byType(GreetingSectionWidget)).height,
          baselineHeight,
        );

        final lottie = tester.widget<Lottie>(find.byType(Lottie));
        expect(lottie.animate, isFalse);
        expect(lottie.repeat, isFalse);

        await tester.pumpWidget(
          buildGreeting(appearance: Object(), disableAnimations: false),
        );
        await tester.pump();
        final animatedLottie = tester.widget<Lottie>(find.byType(Lottie));
        expect(animatedLottie.animate, isTrue);
        expect(animatedLottie.repeat, isTrue);
      },
    );

    testWidgets(
      'DashboardHeaderWidget does not render DashboardSantaGreeting',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [userProvider.overrideWith((ref) => Stream.value(null))],
            child: LocalizationProvider(
              child: Builder(
                builder: (context) {
                  final locale = LocalizationProvider.of(context).locale;
                  return Localizations(
                    locale: locale,
                    delegates: LocalizationProvider.delegates,
                    child: wrap(
                      const DashboardHeaderWidget(isLandscape: false),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DashboardSantaGreeting), findsNothing);
      },
    );

    testWidgets(
      'DashboardDrawerSanta glides once from top to bottom on open and replays on re-open',
      (tester) async {
        Widget buildDrawer({
          required bool isOpen,
          required bool disableAnimations,
        }) {
          return wrap(
            LocalizationProvider(
              child: Builder(
                builder: (context) => Localizations(
                  locale: LocalizationProvider.of(context).locale,
                  delegates: LocalizationProvider.delegates,
                  child: AppDrawer(
                    isOpen: isOpen,
                    onClose: () {},
                    sections: const [],
                    edgeOverlayBuilder: (_) =>
                        DashboardDrawerSanta(isOpen: isOpen),
                  ),
                ),
              ),
            ),
            disableAnimations: disableAnimations,
          );
        }

        await tester.pumpWidget(
          buildDrawer(isOpen: true, disableAnimations: true),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DashboardDrawerSanta), findsOneWidget);
        final staticLottie = tester.widget<Lottie>(find.byType(Lottie));
        expect(staticLottie.animate, isFalse);
        expect(staticLottie.repeat, isFalse);

        await tester.pumpWidget(
          buildDrawer(isOpen: true, disableAnimations: false),
        );
        await tester.pump();
        final initialTop = tester.getTopLeft(find.byType(Lottie)).dy;
        final animatedLottie = tester.widget<Lottie>(find.byType(Lottie));
        expect(animatedLottie.animate, isTrue);
        expect(animatedLottie.repeat, isFalse);

        // Glides one-way to bottom and rests cleanly until re-open.
        await tester.pumpAndSettle();
        expect(find.byType(Lottie), findsOneWidget);
        expect(
          tester.getTopLeft(find.byType(Lottie)).dy,
          greaterThan(initialTop),
        );

        await tester.pumpWidget(
          buildDrawer(isOpen: false, disableAnimations: false),
        );
        await tester.pump();
        expect(find.byType(Lottie), findsNothing);

        await tester.pumpWidget(
          buildDrawer(isOpen: true, disableAnimations: false),
        );
        await tester.pump();
        expect(find.byType(Lottie), findsOneWidget);
      },
    );

    testWidgets(
      'SearchBarChristmasOverlay paints festive decorations on AppSearchBar and respects reduced motion',
      (tester) async {
        final controller = TextEditingController();
        await tester.pumpWidget(
          wrap(
            AppSearchBarDecoration(
              overlayBuilder: (_, hasText) =>
                  SearchBarChristmasOverlay(hasText: hasText),
              child: LocalizationProvider(
                child: Builder(
                  builder: (context) => Localizations(
                    locale: LocalizationProvider.of(context).locale,
                    delegates: LocalizationProvider.delegates,
                    child: Center(
                      child: AppSearchBar(
                        hintText: 'Search',
                        controller: controller,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            disableAnimations: true,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SearchBarChristmasOverlay), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(SearchBarChristmasOverlay),
            matching: find.byType(CustomPaint),
          ),
          findsOneWidget,
        );
        expect(tester.getSize(find.byType(AppSearchBar)).height, 48.0);

        controller.text = 'courses';
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<SearchBarChristmasOverlay>(
                find.byType(SearchBarChristmasOverlay),
              )
              .hasText,
          isTrue,
        );

        await tester.pumpWidget(
          wrap(const SearchBarChristmasOverlay(), disableAnimations: false),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.byType(SearchBarChristmasOverlay), findsOneWidget);
        controller.dispose();
      },
    );
  });
}
