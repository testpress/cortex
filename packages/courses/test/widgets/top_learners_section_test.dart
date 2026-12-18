import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';

void main() {
  List<LearnerDto> buildLearners(int count, {String namePrefix = 'Learner'}) {
    return List.generate(
      count,
      (index) => LearnerDto(
        id: 'learner_$index',
        rank: index + 1,
        name: '$namePrefix ${index + 1}',
        avatar: '',
        points: 1500.0 - (index * 100),
      ),
    );
  }

  Widget wrapWidget(
    Widget child, {
    double width = 390,
    double height = 844,
    TextScaler textScaler = TextScaler.noScaling,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    final design = DesignConfig.defaults();
    return MediaQuery(
      data: MediaQueryData(
        size: Size(width, height),
        textScaler: textScaler,
      ),
      child: DesignProvider(
        config: design,
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              final locale = LocalizationProvider.of(context).locale;
              return Localizations(
                locale: locale,
                delegates: LocalizationProvider.delegates,
                child: Directionality(
                  textDirection: textDirection,
                  child: SkeletonizerConfig(
                    data: SkeletonizerConfigData(
                      effect: ShimmerEffect(
                        baseColor: design.colors.skeleton,
                        highlightColor: design.colors.onSkeleton,
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: width,
                        child: SingleChildScrollView(child: child),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  group('TopLearnersSection 3-tiles-per-row layout', () {
    testWidgets(
      'displays 3 top learner tiles per row with symmetric insets and uniform height',
      (tester) async {
        const viewportWidth = 390.0;
        final design = DesignConfig.defaults();
        final expectedTileWidth = ThreeTileRowMetrics.tileWidth(
          maxWidth: viewportWidth,
          horizontalPadding: design.spacing.lg,
          tileSpacing: design.spacing.sm,
        );

        await tester.pumpWidget(
          wrapWidget(
            TopLearnersSection(
              topLearners: buildLearners(3),
              otherLearners: const [],
            ),
            width: viewportWidth,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);

        final card0 = tester.getRect(
          find
              .ancestor(
                of: find.text('Learner 1'),
                matching: find.byType(AppSemantics),
              )
              .first,
        );
        final card1 = tester.getRect(
          find
              .ancestor(
                of: find.text('Learner 2'),
                matching: find.byType(AppSemantics),
              )
              .first,
        );
        final card2 = tester.getRect(
          find
              .ancestor(
                of: find.text('Learner 3'),
                matching: find.byType(AppSemantics),
              )
              .first,
        );

        expect(card0.left, closeTo(design.spacing.lg, 0.01));
        expect(card0.width, closeTo(expectedTileWidth, 0.01));
        expect(card1.width, closeTo(expectedTileWidth, 0.01));
        expect(card2.width, closeTo(expectedTileWidth, 0.01));
        expect(card1.left - card0.right, closeTo(design.spacing.sm, 0.01));
        expect(viewportWidth - card2.right, closeTo(design.spacing.lg, 0.01));
        expect(card0.height, closeTo(card1.height, 0.01));
        expect(card1.height, closeTo(card2.height, 0.01));
      },
    );

    testWidgets(
        'renders without overflow on compact, split-screen, and tablet widths',
        (
      tester,
    ) async {
      for (final width in [260.0, 320.0, 768.0, 1024.0]) {
        await tester.pumpWidget(
          wrapWidget(
            TopLearnersSection(
              topLearners: buildLearners(3),
              otherLearners: const [],
            ),
            width: width,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull,
            reason: 'Failed at width $width');
      }
    });

    testWidgets(
        'adapts card height under elevated text scaling without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(
          TopLearnersSection(
            topLearners: buildLearners(3, namePrefix: 'Very Long Student Name'),
            otherLearners: const [],
          ),
          width: 320,
          textScaler: const TextScaler.linear(2.0),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('handles empty, partial rows (1-2), and RTL cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(
          const TopLearnersSection(
            topLearners: [],
            otherLearners: [],
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(HorizontalThreeTileRow), findsNothing);

      await tester.pumpWidget(
        wrapWidget(
          TopLearnersSection(
            topLearners: buildLearners(2),
            otherLearners: const [],
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(HorizontalThreeTileRow), findsOneWidget);
    });

    testWidgets('renders 3 skeleton tiles matching loaded dimensions', (
      tester,
    ) async {
      const viewportWidth = 390.0;
      await tester.pumpWidget(
        wrapWidget(
          const TopLearnersSection(
            topLearners: [],
            otherLearners: [],
            isLoading: true,
          ),
          width: viewportWidth,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Student Name'), findsNWidgets(3));

      final skeletonRect = tester.getRect(
        find
            .ancestor(
              of: find.text('Student Name').first,
              matching: find.byType(Container),
            )
            .first,
      );

      await tester.pumpWidget(
        wrapWidget(
          TopLearnersSection(
            topLearners: buildLearners(3),
            otherLearners: const [],
            isLoading: false,
          ),
          width: viewportWidth,
        ),
      );
      await tester.pump();

      final loadedRect = tester.getRect(
        find
            .ancestor(
              of: find.text('Learner 1'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(skeletonRect.width, closeTo(loadedRect.width, 0.01));
    });
  });
}
