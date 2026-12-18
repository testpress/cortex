import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:courses/courses.dart';
import 'package:skeletonizer/skeletonizer.dart';

void main() {
  Widget wrap(Widget child) {
    return DesignProvider(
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
                child: child,
              ),
            );
          },
        ),
      ),
    );
  }

  group('CourseCard Accessibility', () {
    // CourseDto with 65% progress
    final testCourse = CourseDto(
      id: '1',
      title: 'Flutter Basics',
      colorIndex: 0,
      chapterCount: 5,
      totalContents: 50,
      progress: 65,
      completedLessons: 65,
    );

    testWidgets('course title is accessible', (tester) async {
      await tester.pumpWidget(wrap(CourseCard(course: testCourse)));
      await tester.pumpAndSettle();

      // Verify title is rendered
      expect(find.text('Flutter Basics'), findsOneWidget);
    });

    testWidgets('progress indicator exposes value semantics', (tester) async {
      await tester.pumpWidget(wrap(CourseCard(course: testCourse)));
      await tester.pumpAndSettle();

      // Find the Semantics widget with progress value
      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Course progress' &&
            widget.properties.value == '65%',
      );

      expect(semanticsFinder, findsOneWidget);
    });

    testWidgets('navigation icon is accessible', (tester) async {
      await tester.pumpWidget(wrap(CourseCard(course: testCourse)));
      await tester.pumpAndSettle();

      // Find the chevron right icon
      expect(find.byIcon(LucideIcons.chevronRight), findsOneWidget);
    });

    testWidgets('card composes primitives correctly', (tester) async {
      await tester.pumpWidget(wrap(CourseCard(course: testCourse)));
      await tester.pumpAndSettle();

      // Verify composition: AppCard contains AppText
      expect(find.byType(AppCard), findsOneWidget);
      expect(find.byType(AppText), findsWidgets); // Multiple AppText instances
    });

    testWidgets('not started course shows navigation indicator', (
      tester,
    ) async {
      final notStartedCourse = CourseDto(
        id: '2',
        title: 'Advanced Flutter',
        colorIndex: 0,
        chapterCount: 3,
        totalContents: 30,
        progress: 0,
        completedLessons: 0,
      );

      await tester.pumpWidget(wrap(CourseCard(course: notStartedCourse)));
      await tester.pumpAndSettle();

      // Verify title and navigation icon
      expect(find.text('Advanced Flutter'), findsOneWidget);
      expect(find.byIcon(LucideIcons.chevronRight), findsOneWidget);
    });

    testWidgets(
        'course requiring registration renders action button and hides progress bar',
        (
      tester,
    ) async {
      final lockedCourse = CourseDto(
        id: '768',
        title: 'IBPS RRB PO XV PRELIMS',
        colorIndex: 0,
        chapterCount: 1,
        totalContents: 10,
        progress: 0,
        externalContentLink: 'https://example.com/sso/register/768',
        externalLinkLabel: 'REQUEST PACKAGE',
      );

      var tapped = false;
      await tester.pumpWidget(
        wrap(
          CourseCard(
            course: lockedCourse,
            onTap: () => tapped = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify title and action button
      expect(find.text('IBPS RRB PO XV PRELIMS'), findsOneWidget);
      expect(find.text('REQUEST PACKAGE'), findsOneWidget);
      final button = tester.widget<AppButton>(find.byType(AppButton));
      expect(button.variant, AppButtonVariant.secondary);

      // Verify progress semantics are not rendered
      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Course progress',
      );
      expect(semanticsFinder, findsNothing);

      // Verify button semantics include course title
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.button == true &&
              widget.properties.label ==
                  'REQUEST PACKAGE, IBPS RRB PO XV PRELIMS',
        ),
        findsWidgets,
      );

      // Tap button and verify callback
      await tester.tap(find.text('REQUEST PACKAGE'));
      expect(tapped, isTrue);
    });

    testWidgets('pending approval course renders secondary action button', (
      tester,
    ) async {
      final pendingCourse = CourseDto(
        id: '768',
        title: 'IBPS RRB PO XV PRELIMS',
        colorIndex: 0,
        chapterCount: 1,
        totalContents: 10,
        progress: 0,
        externalContentLink: 'https://example.com/sso/register/768',
        externalLinkLabel: 'RESUBMIT',
      );

      await tester.pumpWidget(
        wrap(
          CourseCard(
            course: pendingCourse,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('RESUBMIT'), findsOneWidget);
      final appButton = tester.widget<AppButton>(find.byType(AppButton));
      expect(appButton.variant, AppButtonVariant.secondary);
    });
  });

  group('CourseCard Icon & Skeleton Sizing', () {
    testWidgets('renders 64x64 icon container and 32px fallback icon', (
      tester,
    ) async {
      final defaults = DesignConfig.defaults();
      final course = CourseDto(
        id: '10',
        title: 'Physics Foundation',
        colorIndex: 1,
        chapterCount: 8,
        totalContents: 40,
        progress: 25,
        completedLessons: 10,
      );

      await tester.pumpWidget(wrap(CourseCard(course: course)));
      await tester.pumpAndSettle();

      final iconBox = tester.getSize(find.byType(ClipRRect));
      expect(iconBox.width, defaults.iconSize.container);
      expect(iconBox.height, defaults.iconSize.container);

      final clipRRect = tester.widget<ClipRRect>(find.byType(ClipRRect));
      expect(clipRRect.borderRadius, BorderRadius.circular(defaults.radius.lg));

      final fallbackIcon = tester.widget<Icon>(
        find.byIcon(LucideIcons.bookOpen),
      );
      expect(fallbackIcon.size, defaults.iconSize.xl);
    });

    testWidgets('skeleton placeholder matches 64x64 icon dimensions', (
      tester,
    ) async {
      final defaults = DesignConfig.defaults();
      final skeletonCourse = CourseDto(
        id: 'skeleton-0',
        title: 'Loading course title text',
        colorIndex: 0,
        chapterCount: 12,
        totalContents: 48,
        progress: 0,
        completedLessons: 0,
        image: '',
      );

      await tester.pumpWidget(
        wrap(CourseCard(course: skeletonCourse, isSkeleton: true)),
      );
      await tester.pump();

      final boneSize = tester.getSize(find.bySubtype<Bone>());
      expect(boneSize.width, defaults.iconSize.container);
      expect(boneSize.height, defaults.iconSize.container);
    });

    testWidgets('renders cleanly with long title and keeps stats on one line', (
      tester,
    ) async {
      final longTitleCourse = CourseDto(
        id: '11',
        title:
            'Brilliant Pala Integrated NEET & JEE Advanced Long Term Course 2026',
        colorIndex: 2,
        chapterCount: 24,
        totalContents: 120,
        progress: 50,
        completedLessons: 60,
      );

      await tester.pumpWidget(
        wrap(
          Center(
            child: SizedBox(
              width: 480,
              child: CourseCard(course: longTitleCourse),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byIcon(LucideIcons.bookOpen), findsOneWidget);
      expect(find.text('60/120'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(
        tester.getCenter(find.text('60/120')).dy,
        tester.getCenter(find.text('50%')).dy,
      );
    });

    testWidgets('title retains sufficient width at 320px viewport', (
      tester,
    ) async {
      const longTitle =
          'Brilliant Pala Integrated NEET & JEE Advanced Long Term Course 2026';
      final course = CourseDto(
        id: '12',
        title: longTitle,
        colorIndex: 2,
        chapterCount: 24,
        totalContents: 120,
        progress: 0,
        externalContentLink: 'https://example.com/sso/register/12',
        externalLinkLabel: 'REQUEST',
      );

      await tester.pumpWidget(
        wrap(
          Center(
            child: SizedBox(
              width: 320,
              child: CourseCard(course: course),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final titleSize = tester.getSize(find.text(longTitle));
      expect(titleSize.width, greaterThanOrEqualTo(180));
    });
  });
}
