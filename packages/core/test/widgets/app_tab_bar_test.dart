import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:core/shell/tab_bar_inset.dart';

void main() {
  Widget wrap(Widget child, {bool disableAnimations = false}) {
    return MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Builder(
        builder: (context) {
          return DesignProvider(
            config: DesignConfig.defaults(context: context),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: child,
            ),
          );
        },
      ),
    );
  }

  group('AppTabBar', () {
    final testItems = [
      AppTabItem(id: '1', label: 'Tab 1', icon: const IconData(0)),
      AppTabItem(id: '2', label: 'Tab 2', icon: const IconData(1)),
    ];

    testWidgets('renders correctly', (tester) async {
      await tester.pumpWidget(
        wrap(
          AppTabBar(items: testItems, activeItemId: '1', onTabChange: (_) {}),
        ),
      );

      expect(find.text('Tab 1'), findsOneWidget);
      expect(find.text('Tab 2'), findsOneWidget);
    });

    for (final systemBottom in [0.0, 34.0]) {
      testWidgets('tab bar and sheet align with a ${systemBottom}px inset', (
        tester,
      ) async {
        const screenSize = Size(390, 844);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = screenSize;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);

        const sheetSurface = Key('sheet-surface');
        final systemPadding = EdgeInsets.only(bottom: systemBottom);
        late double scrollPadding;
        late double designGap;
        await tester.pumpWidget(
          wrap(
            MediaQuery(
              data: MediaQueryData(
                size: screenSize,
                padding: systemPadding,
                viewPadding: systemPadding,
              ),
              child: AppShell(
                bottomNavigationBarHandlesSafeArea: true,
                bottomNavigationBar: KeyedSubtree(
                  child: AppTabBar(
                    items: testItems,
                    activeItemId: '1',
                    onTabChange: (_) {},
                  ),
                ),
                child: Builder(
                  builder: (context) {
                    scrollPadding = MediaQuery.paddingOf(context).bottom;
                    designGap = Design.of(context).spacing.md;
                    return AppShell(
                      bottomSheet: AppBottomSheet(
                        isOpen: true,
                        onClose: () {},
                        child: const AppBottomSurface.floating(
                          child: SizedBox(key: sheetSurface, height: 80),
                        ),
                      ),
                      child: const SizedBox.expand(),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final gap = systemBottom > designGap ? systemBottom : designGap;
        expect(scrollPadding, AppTabBar.height + gap);
        expect(
          tester.getBottomLeft(find.byType(ClipRRect)).dy,
          screenSize.height - gap,
        );
        expect(
          tester.getBottomLeft(find.byKey(sheetSurface)).dy,
          screenSize.height - gap,
        );
      });
    }

    testWidgets('restores only the bottom padding injected by AppShell', (
      tester,
    ) async {
      late double restoredBottom;
      late double nestedBottom;
      await tester.pumpWidget(
        wrap(
          TabBarInset(
            systemBottom: 34,
            injectedBottom: 114,
            child: Column(
              children: [
                MediaQuery(
                  data: const MediaQueryData(
                    padding: EdgeInsets.only(bottom: 114),
                  ),
                  child: Builder(
                    builder: (context) {
                      restoredBottom = TabBarInset.systemMediaQuery(
                        context,
                        MediaQuery.of(context),
                      ).padding.bottom;
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                MediaQuery(
                  data: const MediaQueryData(
                    padding: EdgeInsets.only(bottom: 130),
                  ),
                  child: Builder(
                    builder: (context) {
                      nestedBottom = TabBarInset.systemMediaQuery(
                        context,
                        MediaQuery.of(context),
                      ).padding.bottom;
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(restoredBottom, 34);
      expect(nestedBottom, 130);
    });

    testWidgets(
      'animations collapse to Duration.zero when disableAnimations is true',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            AppTabBar(items: testItems, activeItemId: '1', onTabChange: (_) {}),
            disableAnimations: true,
          ),
        );

        // Verify that AnimatedOpacity has duration of Duration.zero
        final opacityFinder = find.byType(AnimatedOpacity);
        expect(opacityFinder, findsWidgets);

        final AnimatedOpacity animatedOpacity = tester.widget(
          opacityFinder.first,
        );
        expect(animatedOpacity.duration, Duration.zero);

        // Verify that AnimatedPositioned has duration of Duration.zero
        final positionedFinder = find.byType(AnimatedPositioned);
        expect(positionedFinder, findsOneWidget);

        final AnimatedPositioned animatedPositioned = tester.widget(
          positionedFinder,
        );
        expect(animatedPositioned.duration, Duration.zero);

        // Verify that AnimatedDefaultTextStyle has duration of Duration.zero
        final textStyleFinder = find.byType(AnimatedDefaultTextStyle);
        expect(textStyleFinder, findsWidgets);

        final AnimatedDefaultTextStyle animatedTextStyle = tester.widget(
          textStyleFinder.first,
        );
        expect(animatedTextStyle.duration, Duration.zero);
      },
    );

    testWidgets(
      'animations use normal duration when disableAnimations is false',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            AppTabBar(items: testItems, activeItemId: '1', onTabChange: (_) {}),
            disableAnimations: false,
          ),
        );

        // Get the normal duration from the design context
        final BuildContext context = tester.element(find.byType(AppTabBar));
        final normalDuration = Design.of(context).motion.normal;

        final opacityFinder = find.byType(AnimatedOpacity);
        final AnimatedOpacity animatedOpacity = tester.widget(
          opacityFinder.first,
        );
        expect(animatedOpacity.duration, normalDuration);
      },
    );

    testWidgets('renders BackdropFilter for glassmorphic blur', (tester) async {
      await tester.pumpWidget(
        wrap(
          AppTabBar(items: testItems, activeItemId: '1', onTabChange: (_) {}),
        ),
      );

      expect(find.byType(BackdropFilter), findsOneWidget);
    });

    testWidgets('renders correctly in dark mode', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(platformBrightness: Brightness.dark),
          child: Builder(
            builder: (context) {
              return DesignProvider(
                config: DesignConfig.dark(context: context),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: AppTabBar(
                    items: testItems,
                    activeItemId: '1',
                    onTabChange: (_) {},
                  ),
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('Tab 1'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
    });
  });

  group('AppBottomSurface', () {
    const content = Key('bottom-content');
    const controls = SizedBox(key: content, width: 120, height: 80);
    const decoration = BoxDecoration(color: Color(0xff222222));

    for (final systemInset in [0.0, 34.0]) {
      testWidgets('shell footer applies a single gap with inset $systemInset', (
        tester,
      ) async {
        const size = Size(390, 844);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final inset = EdgeInsets.only(bottom: systemInset);

        await tester.pumpWidget(
          wrap(
            MediaQuery(
              data: MediaQueryData(
                size: size,
                padding: inset,
                viewPadding: inset,
              ),
              child: const AppShell(
                footer: AppBottomSurface.footer(child: controls),
                child: SizedBox.expand(),
              ),
            ),
          ),
        );

        final minimumGap = DesignConfig.defaults().spacing.md;
        final gap = systemInset > minimumGap ? systemInset : minimumGap;
        expect(tester.getBottomLeft(find.byType(ColoredBox)).dy, size.height);
        expect(tester.getBottomLeft(find.byKey(content)).dy, size.height - gap);
      });
    }

    testWidgets('edge-to-edge decoration extends behind the safe area', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const MediaQuery(
            data: MediaQueryData(
              padding: EdgeInsets.only(bottom: 34),
              viewPadding: EdgeInsets.only(bottom: 34),
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: AppBottomSurface.edgeToEdge(
                decoration: decoration,
                child: controls,
              ),
            ),
          ),
        ),
      );

      final edge = tester.getBottomLeft(find.byType(Align)).dy;
      expect(tester.getBottomLeft(find.byType(DecoratedBox)).dy, edge);
      expect(tester.getBottomLeft(find.byKey(content)).dy, edge - 34);
    });

    for (final avoidKeyboard in [false, true]) {
      testWidgets('floating surface keyboard avoidance set to $avoidKeyboard', (
        tester,
      ) async {
        const keyboardHeight = 280.0;
        final gap = DesignConfig.defaults().spacing.md;
        await tester.pumpWidget(
          wrap(
            MediaQuery(
              data: const MediaQueryData(
                viewInsets: EdgeInsets.only(bottom: keyboardHeight),
                viewPadding: EdgeInsets.only(bottom: 34),
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: AppBottomSurface.floating(
                  avoidKeyboard: avoidKeyboard,
                  child: controls,
                ),
              ),
            ),
          ),
        );

        final edge = tester.getBottomLeft(find.byType(Align)).dy;
        final offset = gap + (avoidKeyboard ? keyboardHeight : 0);
        expect(tester.getBottomLeft(find.byKey(content)).dy, edge - offset);
      });
    }

    testWidgets('keyboard clearance does not retain a stale system inset', (
      tester,
    ) async {
      const keyboardHeight = 280.0;
      const systemInset = 34.0;
      await tester.pumpWidget(
        wrap(
          const MediaQuery(
            data: MediaQueryData(
              padding: EdgeInsets.only(bottom: systemInset),
              viewPadding: EdgeInsets.only(bottom: systemInset),
              viewInsets: EdgeInsets.only(bottom: keyboardHeight),
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: AppBottomSurface.footer(
                avoidKeyboard: true,
                child: controls,
              ),
            ),
          ),
        ),
      );

      final edge = tester.getBottomLeft(find.byType(Align)).dy;
      final gap = DesignConfig.defaults().spacing.md;
      expect(
        tester.getBottomLeft(find.byKey(content)).dy,
        edge - keyboardHeight - gap,
      );
    });
  });
}
