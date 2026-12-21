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
      data: MediaQueryData(size: Size(width, height), textScaler: textScaler),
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
                      alignment: Alignment.topLeft,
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

  group('TopLearnersSection phone vs tablet layout', () {
    testWidgets(
      'restores 160dp min-width phone layout on phones and narrow split-screen',
      (tester) async {
        const viewportWidth = 390.0;
        final design = DesignConfig.defaults();

        await tester.pumpWidget(
          wrapWidget(
            TopLearnersSection(
              topLearners: buildLearners(3),
              otherLearners: const [],
            ),
            width: viewportWidth,
            height: 844,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.byType(HorizontalThreeTileRow), findsNothing);

        final card0 = tester.getRect(find.byKey(const ValueKey('learner_0_0')));
        expect(card0.left, closeTo(design.spacing.md, 0.01));
        expect(
          card0.width,
          greaterThanOrEqualTo(ThreeTileRowMetrics.phoneMinLearnerCardWidth),
        );
        expect(card0.height, greaterThanOrEqualTo(200.0));
      },
    );

    testWidgets(
      'displays 3 top learner tiles per row with symmetric insets on tablets',
      (tester) async {
        const viewportWidth = 768.0;
        const viewportHeight = 1024.0;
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
            height: viewportHeight,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.byType(HorizontalThreeTileRow), findsOneWidget);

        final card0 = tester.getRect(find.byKey(const ValueKey('learner_0_0')));
        final card1 = tester.getRect(find.byKey(const ValueKey('learner_1_1')));
        final card2 = tester.getRect(find.byKey(const ValueKey('learner_2_2')));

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
      'renders without overflow across compact phone, foldable, and tablet sizes',
      (tester) async {
        for (final size in const [
          Size(320, 568),
          Size(390, 844),
          Size(673, 841),
          Size(768, 1024),
          Size(1024, 768),
        ]) {
          await tester.pumpWidget(
            wrapWidget(
              TopLearnersSection(
                topLearners: buildLearners(3),
                otherLearners: const [],
              ),
              width: size.width,
              height: size.height,
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull, reason: 'Failed at $size');
        }
      },
    );

    testWidgets(
      'adapts card height under elevated text scaling without overflow',
      (tester) async {
        for (final size in const [Size(320, 568), Size(768, 1024)]) {
          await tester.pumpWidget(
            wrapWidget(
              TopLearnersSection(
                topLearners: buildLearners(
                  3,
                  namePrefix: 'Very Long Student Name',
                ),
                otherLearners: const [],
              ),
              width: size.width,
              height: size.height,
              textScaler: const TextScaler.linear(2.0),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull, reason: 'Failed at $size');
        }
      },
    );

    testWidgets('handles empty, partial rows (1-2), and RTL cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(
          const TopLearnersSection(topLearners: [], otherLearners: []),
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
          width: 768,
          height: 1024,
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(HorizontalThreeTileRow), findsOneWidget);
    });

    testWidgets(
      'renders 3 skeleton tiles matching loaded dimensions on tablet',
      (tester) async {
        const viewportWidth = 768.0;
        const viewportHeight = 1024.0;
        await tester.pumpWidget(
          wrapWidget(
            const TopLearnersSection(
              topLearners: [],
              otherLearners: [],
              isLoading: true,
            ),
            width: viewportWidth,
            height: viewportHeight,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.byKey(const ValueKey('skeleton_0')), findsOneWidget);
        expect(find.byKey(const ValueKey('skeleton_1')), findsOneWidget);
        expect(find.byKey(const ValueKey('skeleton_2')), findsOneWidget);
        expect(find.byKey(const ValueKey('skeleton_3')), findsNothing);

        final skeletonRect = tester.getRect(
          find.byKey(const ValueKey('skeleton_0')),
        );

        await tester.pumpWidget(
          wrapWidget(
            TopLearnersSection(
              topLearners: buildLearners(3),
              otherLearners: const [],
              isLoading: false,
            ),
            width: viewportWidth,
            height: viewportHeight,
          ),
        );
        await tester.pump();

        final loadedRect = tester.getRect(
          find.byKey(const ValueKey('learner_0_0')),
        );
        expect(skeletonRect.width, closeTo(loadedRect.width, 0.01));
        expect(skeletonRect.height, closeTo(loadedRect.height, 0.01));
      },
    );
  });

  group('TopLearnersSection title', () {
    const dummyLearner = LearnerDto(
      id: '1',
      rank: 1,
      name: 'Student Name',
      avatar: '',
      points: 1200,
    );

    testWidgets('renders default Top Learners title when title is not provided',
        (tester) async {
      await tester.pumpWidget(
        wrapWidget(
          const TopLearnersSection(
            topLearners: [dummyLearner],
            otherLearners: [],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Top Learners'), findsOneWidget);
    });

    testWidgets('renders custom title when title is provided', (tester) async {
      await tester.pumpWidget(
        wrapWidget(
          const TopLearnersSection(
            topLearners: [dummyLearner],
            otherLearners: [],
            title: 'Our Achievers',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Our Achievers'), findsOneWidget);
      expect(find.text('Top Learners'), findsNothing);
    });
  });
}
