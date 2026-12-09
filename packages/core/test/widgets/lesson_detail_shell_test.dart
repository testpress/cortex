import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpLesson(
    WidgetTester tester,
    LessonDetailShell shell, {
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: DesignProvider(config: DesignConfig.defaults(), child: child!),
        ),
        home: shell,
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder action(String label) => find.byWidgetPredicate(
    (widget) =>
        widget is Semantics &&
        widget.properties.button == true &&
        widget.properties.label == label,
  );

  testWidgets('shows Back alone when there are no lesson actions', (
    tester,
  ) async {
    var didGoBack = false;
    await pumpLesson(
      tester,
      LessonDetailShell(
        title: 'Lesson',
        onBack: () => didGoBack = true,
        child: const SizedBox(),
      ),
    );

    expect(action('More actions'), findsNothing);
    await tester.tap(action('Back'));
    expect(didGoBack, isTrue);
  });

  testWidgets('a single lesson action is directly tappable', (tester) async {
    var didComplete = false;
    await pumpLesson(
      tester,
      LessonDetailShell(
        title: 'Lesson',
        onBack: () {},
        onMarkAsCompleted: () => didComplete = true,
        child: const SizedBox(),
      ),
      textScale: 2,
    );

    final completion = action('Mark as completed');
    expect(action('More actions'), findsNothing);
    expect(tester.getSize(completion).height, greaterThanOrEqualTo(48));
    expect(
      tester.getRect(action('Back')).overlaps(tester.getRect(completion)),
      isFalse,
    );
    await tester.tap(completion);
    expect(didComplete, isTrue);
  });

  testWidgets('More keeps a narrow header clear and opens each action', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpLesson(
      tester,
      LessonDetailShell(
        title: 'Lesson',
        onBack: () => calls.add('back'),
        onMarkAsCompleted: () => calls.add('complete'),
        onBookmarkToggle: () => calls.add('bookmark'),
        onDownload: () => calls.add('download'),
        child: const SizedBox(),
      ),
      textScale: 2,
    );

    final more = action('More actions');
    expect(
      tester.getRect(action('Back')).overlaps(tester.getRect(more)),
      isFalse,
    );
    expect(tester.getSize(more), const Size(48, 48));
    expect(tester.getRect(more).right, 320 - DesignSpacing.defaults().sm);
    expect(action('Mark as completed'), findsNothing);
    expect(action('Add Bookmark'), findsNothing);
    expect(action('Download'), findsNothing);

    for (final label in ['Mark as completed', 'Add Bookmark', 'Download']) {
      await tester.tap(more);
      await tester.pumpAndSettle();
      final item = action(label);
      expect(item, findsOneWidget);
      expect(tester.getSize(item).height, greaterThanOrEqualTo(48));
      await tester.tap(item);
      await tester.pumpAndSettle();
      expect(item, findsNothing);
    }

    await tester.tap(more);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(24, 550));
    await tester.pumpAndSettle();
    expect(action('Mark as completed'), findsNothing);
    await tester.tap(action('Back'));
    expect(calls, ['complete', 'bookmark', 'download', 'back']);
  });

  testWidgets('the menu shows download status as a disabled item', (
    tester,
  ) async {
    await pumpLesson(
      tester,
      LessonDetailShell(
        title: 'Lesson',
        onBack: () {},
        onBookmarkToggle: () {},
        isBookmarked: true,
        isDownloading: true,
        child: const SizedBox(),
      ),
    );

    await tester.tap(action('More actions'));
    await tester.pumpAndSettle();
    expect(action('Remove Bookmark'), findsOneWidget);
    final status = action('Downloading');
    expect(tester.widget<Semantics>(status).properties.enabled, isFalse);
    await tester.tap(status, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(status, findsOneWidget);
  });
}
