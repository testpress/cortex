import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:testpress/screens/dashboard/widgets/lesson_cards_section.dart';

void main() {
  List<DashboardContentDto> buildLessons(
    int count, {
    String prefix = 'Lesson',
    DashboardSectionType? sectionType,
    bool includeChapter = true,
    double? progress,
    String? remainingDuration,
    String? totalDuration,
  }) {
    return List.generate(
      count,
      (index) => DashboardContentDto(
        id: '${prefix.toLowerCase()}_$index',
        title: '$prefix Title $index',
        chapterTitle: includeChapter ? 'Chapter $index' : null,
        contentType: DashboardContentType.video,
        sectionType: sectionType,
        progress: progress,
        remainingDuration: remainingDuration,
        totalDuration: totalDuration,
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

  group('LessonCardsSectionWidget 3-tiles-per-row layout', () {
    testWidgets(
      'displays 3 tiles per row with symmetric insets across all three sections',
      (tester) async {
        const viewportWidth = 390.0;
        final design = DesignConfig.defaults();
        final expectedTileWidth =
            (viewportWidth -
                (design.spacing.lg * 2) -
                (design.spacing.sm * 2)) /
            3;

        await tester.pumpWidget(
          wrapWidget(
            LessonCardsSectionWidget(
              resumeLessons: buildLessons(
                4,
                prefix: 'Resume',
                sectionType: DashboardSectionType.resumeLearning,
                progress: 45,
                remainingDuration: '12m',
              ),
              whatsNewLessons: buildLessons(
                3,
                prefix: 'New',
                sectionType: DashboardSectionType.whatsNew,
                totalDuration: '18m',
              ),
              recentlyCompletedLessons: buildLessons(
                3,
                prefix: 'Completed',
                sectionType: DashboardSectionType.completedLearning,
                totalDuration: '25m',
              ),
            ),
            width: viewportWidth,
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);

        // First 3 Resume tiles fit within viewport with symmetric outer padding
        final resume0Rect = tester.getRect(
          find.ancestor(
            of: find.text('Resume Title 0'),
            matching: find.byType(LessonCardWidget),
          ),
        );
        final resume1Rect = tester.getRect(
          find.ancestor(
            of: find.text('Resume Title 1'),
            matching: find.byType(LessonCardWidget),
          ),
        );
        final resume2Rect = tester.getRect(
          find.ancestor(
            of: find.text('Resume Title 2'),
            matching: find.byType(LessonCardWidget),
          ),
        );

        expect(resume0Rect.left, closeTo(design.spacing.lg, 0.01));
        expect(resume0Rect.width, closeTo(expectedTileWidth, 0.01));
        expect(resume1Rect.width, closeTo(expectedTileWidth, 0.01));
        expect(resume2Rect.width, closeTo(expectedTileWidth, 0.01));
        expect(
          resume1Rect.left - resume0Rect.right,
          closeTo(design.spacing.sm, 0.01),
        );
        expect(
          viewportWidth - resume2Rect.right,
          closeTo(design.spacing.lg, 0.01),
        );

        // All cards in a row share the exact same height
        expect(resume0Rect.height, closeTo(resume1Rect.height, 0.01));
        expect(resume1Rect.height, closeTo(resume2Rect.height, 0.01));

        // What's New and Recently Completed also render 3 tiles of same width
        final new0Rect = tester.getRect(
          find.ancestor(
            of: find.text('New Title 0'),
            matching: find.byType(LessonCardWidget),
          ),
        );
        final completed0Rect = tester.getRect(
          find.ancestor(
            of: find.text('Completed Title 0'),
            matching: find.byType(LessonCardWidget),
          ),
        );
        expect(new0Rect.width, closeTo(expectedTileWidth, 0.01));
        expect(completed0Rect.width, closeTo(expectedTileWidth, 0.01));
        expect(new0Rect.height, closeTo(completed0Rect.height, 0.01));
      },
    );

    testWidgets(
      'renders without overflow on compact, split-screen, and tablet widths',
      (tester) async {
        for (final width in [260.0, 320.0, 768.0, 1024.0]) {
          await tester.pumpWidget(
            wrapWidget(
              LessonCardsSectionWidget(
                resumeLessons: buildLessons(
                  3,
                  prefix: 'Resume',
                  sectionType: DashboardSectionType.resumeLearning,
                  progress: 80,
                  remainingDuration: '5m',
                ),
                whatsNewLessons: buildLessons(
                  3,
                  prefix: 'New',
                  totalDuration: '10m',
                ),
                recentlyCompletedLessons: buildLessons(
                  3,
                  prefix: 'Done',
                  totalDuration: '15m',
                ),
              ),
              width: width,
            ),
          );
          await tester.pump();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Failed at width $width',
          );
        }
      },
    );

    testWidgets(
      'adapts card height under elevated text scaling without overflow',
      (tester) async {
        await tester.pumpWidget(
          wrapWidget(
            LessonCardsSectionWidget(
              resumeLessons: buildLessons(
                3,
                prefix: 'Scaled',
                sectionType: DashboardSectionType.resumeLearning,
                progress: 60,
                remainingDuration: '15m',
              ),
              whatsNewLessons: buildLessons(3, prefix: 'NewScaled'),
              recentlyCompletedLessons: buildLessons(3, prefix: 'DoneScaled'),
            ),
            width: 320,
            textScaler: const TextScaler.linear(2.0),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'maintains height parity for single-line, multi-line, long URL titles, and partial rows',
      (tester) async {
        await tester.pumpWidget(
          wrapWidget(
            LessonCardsSectionWidget(
              resumeLessons: const [
                DashboardContentDto(
                  id: 'r1',
                  title: 'Short',
                  contentType: DashboardContentType.video,
                  sectionType: DashboardSectionType.resumeLearning,
                  progress: 20,
                ),
                DashboardContentDto(
                  id: 'r2',
                  title:
                      'https://example.com/very-long-unbreakable-lesson-title-without-spaces',
                  chapterTitle: 'Very Long Chapter Name That Should Truncate',
                  contentType: DashboardContentType.video,
                  sectionType: DashboardSectionType.resumeLearning,
                  progress: 90,
                  remainingDuration: '45 mins',
                ),
              ],
              whatsNewLessons: const [],
              recentlyCompletedLessons: const [
                DashboardContentDto(
                  id: 'c1',
                  title: 'Single Completed Item',
                  contentType: DashboardContentType.notes,
                ),
              ],
            ),
            width: 375,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);

        // Partial row cards keep identical width & height
        final r1Rect = tester.getRect(
          find.ancestor(
            of: find.text('Short'),
            matching: find.byType(LessonCardWidget),
          ),
        );
        final r2Rect = tester.getRect(
          find.ancestor(
            of: find.text(
              'https://example.com/very-long-unbreakable-lesson-title-without-spaces',
            ),
            matching: find.byType(LessonCardWidget),
          ),
        );
        expect(r1Rect.width, closeTo(r2Rect.width, 0.01));
        expect(r1Rect.height, closeTo(r2Rect.height, 0.01));
      },
    );

    testWidgets('supports RTL directionality cleanly', (tester) async {
      await tester.pumpWidget(
        wrapWidget(
          LessonCardsSectionWidget(
            resumeLessons: buildLessons(
              3,
              prefix: 'RTL',
              sectionType: DashboardSectionType.resumeLearning,
              progress: 50,
            ),
            whatsNewLessons: const [],
            recentlyCompletedLessons: const [],
          ),
          width: 390,
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders 3 skeleton tiles matching loaded tile dimensions', (
      tester,
    ) async {
      const viewportWidth = 390.0;
      await tester.pumpWidget(
        wrapWidget(
          const LessonCardsSectionWidget(
            resumeLessons: [],
            whatsNewLessons: [],
            recentlyCompletedLessons: [],
            isLoading: true,
          ),
          width: viewportWidth,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      // 3 visible sections * 3 skeleton tiles = 9 LessonCardWidget instances
      expect(find.byType(LessonCardWidget), findsNWidgets(9));

      final skeletonRect = tester.getRect(find.byType(LessonCardWidget).first);

      await tester.pumpWidget(
        wrapWidget(
          LessonCardsSectionWidget(
            resumeLessons: buildLessons(
              3,
              prefix: 'Loaded',
              sectionType: DashboardSectionType.resumeLearning,
              progress: 50,
              remainingDuration: '10m',
            ),
            whatsNewLessons: const [],
            recentlyCompletedLessons: const [],
            isLoading: false,
          ),
          width: viewportWidth,
        ),
      );
      await tester.pump();

      final loadedRect = tester.getRect(find.byType(LessonCardWidget).first);
      expect(skeletonRect.width, closeTo(loadedRect.width, 0.01));
      expect(skeletonRect.height, closeTo(loadedRect.height, 0.01));
    });
  });
}
