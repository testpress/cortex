import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpLesson(
    WidgetTester tester,
    LessonDetailShell shell, {
    double textScale = 1,
    TextDirection direction = TextDirection.ltr,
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
          child: Directionality(
            textDirection: direction,
            child: DesignProvider(
              config: DesignConfig.defaults(),
              child: child!,
            ),
          ),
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

  final menuName = find.byWidgetPredicate(
    (widget) =>
        widget is Semantics &&
        widget.properties.namesRoute == true &&
        widget.properties.label == 'More actions',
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
    expect(action('Add bookmark'), findsNothing);
    expect(action('Download'), findsNothing);

    for (final label in ['Mark as completed', 'Add bookmark', 'Download']) {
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
    expect(action('Remove bookmark'), findsOneWidget);
    final status = action('Downloading');
    expect(tester.widget<Semantics>(status).properties.enabled, isFalse);
    await tester.tap(status, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(status, findsOneWidget);
  });

  testWidgets('host actions remain in the header alongside More', (
    tester,
  ) async {
    var didTap = false;
    const extraKey = ValueKey('host action');
    await pumpLesson(
      tester,
      LessonDetailShell(
        title: 'Lesson',
        onBack: () {},
        onBookmarkToggle: () {},
        onDownload: () {},
        headerActions: [
          GestureDetector(
            key: extraKey,
            onTap: () => didTap = true,
            child: const Text('Custom action'),
          ),
        ],
        child: const SizedBox(),
      ),
    );

    final extra = find.byKey(extraKey);
    final more = action('More actions');
    expect(tester.getRect(extra).overlaps(tester.getRect(more)), isFalse);
    await tester.tap(extra);
    expect(didTap, isTrue);
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(CompositedTransformFollower),
        matching: extra,
      ),
      findsNothing,
    );
  });

  testWidgets('a downloaded lesson shows its status directly', (tester) async {
    await pumpLesson(
      tester,
      const LessonDetailShell(
        title: 'Lesson',
        isDownloaded: true,
        child: SizedBox(),
      ),
    );

    final downloaded = action('Downloaded');
    expect(action('More actions'), findsNothing);
    expect(tester.widget<Semantics>(downloaded).properties.enabled, isFalse);
  });

  testWidgets('RTL menu follows More when the viewport changes', (
    tester,
  ) async {
    await pumpLesson(
      tester,
      LessonDetailShell(
        title: 'Lesson',
        onBack: () {},
        onBookmarkToggle: () {},
        onDownload: () {},
        child: const SizedBox(),
      ),
      direction: TextDirection.rtl,
    );

    final more = action('More actions');
    await tester.tap(more);
    await tester.pumpAndSettle();

    expect(tester.getRect(more).left, DesignSpacing.defaults().sm);
    expect(tester.getRect(menuName).left, tester.getRect(more).left);
    expect(
      tester.getRect(menuName).top,
      tester.getRect(more).bottom + DesignSpacing.defaults().xs,
    );

    tester.view.physicalSize = const Size(640, 320);
    tester.view.padding = const FakeViewPadding(top: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 24);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    await tester.pumpAndSettle();

    expect(tester.getRect(menuName).left, tester.getRect(more).left);
    expect(
      tester.getRect(menuName).top,
      tester.getRect(more).bottom + DesignSpacing.defaults().xs,
    );
    expect(tester.getRect(menuName).bottom, lessThan(320));
  });

  testWidgets('menu names its route, traps Tab, and dismisses with Escape', (
    tester,
  ) async {
    var bookmarkTaps = 0;
    await pumpLesson(
      tester,
      LessonDetailShell(
        title: 'Lesson',
        onBack: () {},
        onBookmarkToggle: () => bookmarkTaps++,
        onDownload: () {},
        child: const SizedBox(),
      ),
    );
    bool isFocused(String label) =>
        Focus.of(tester.element(find.text(label))).hasPrimaryFocus;

    final more = action('More actions');
    final moreFocus = find.descendant(of: more, matching: find.byType(Focus));
    tester.widget<Focus>(moreFocus).focusNode!.requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(menuName, findsOneWidget);
    expect(isFocused('Add bookmark'), isFalse);
    expect(bookmarkTaps, 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(isFocused('Add bookmark'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(isFocused('Download'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(isFocused('Add bookmark'), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(menuName, findsNothing);
    expect(tester.widget<Focus>(moreFocus).focusNode!.hasPrimaryFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(menuName, findsNothing);
    expect(bookmarkTaps, 1);
  });

  testWidgets(
    'touch open hides focus ring on first menu item, keyboard shows it',
    (tester) async {
      await pumpLesson(
        tester,
        LessonDetailShell(
          title: 'Lesson',
          onBack: () {},
          onBookmarkToggle: () {},
          onDownload: () {},
          child: const SizedBox(),
        ),
      );

      final focusColor = DesignConfig.defaults().colors.focus;
      Finder focusRingFor(String label) {
        final item = find.ancestor(
          of: find.text(label),
          matching: find.byType(AppFocusable),
        );
        return find.descendant(
          of: item,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).border?.top.color ==
                    focusColor,
          ),
        );
      }

      await tester.tap(action('More actions'));
      await tester.pumpAndSettle();

      expect(menuName, findsOneWidget);
      expect(focusRingFor('Add bookmark'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focusRingFor('Add bookmark'), findsOneWidget);
    },
  );

  testWidgets(
    'pinDownloadAction keeps download button inline in header alongside More',
    (tester) async {
      var downloads = 0;
      await pumpLesson(
        tester,
        LessonDetailShell(
          title: 'Video Lesson',
          onBack: () {},
          onBookmarkToggle: () {},
          onMarkAsCompleted: () {},
          onDownload: () => downloads++,
          pinDownloadAction: true,
          child: const SizedBox(),
        ),
      );

      final downloadBtn = action('Download');
      expect(downloadBtn, findsOneWidget);
      expect(action('More actions'), findsOneWidget);
      await tester.tap(downloadBtn);
      expect(downloads, 1);

      await tester.tap(action('More actions'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(CompositedTransformFollower),
          matching: find.text('Download'),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'pinDownloadAction shows progress percentage and downloaded check inline',
    (tester) async {
      await pumpLesson(
        tester,
        LessonDetailShell(
          title: 'Video Lesson',
          onBack: () {},
          onBookmarkToggle: () {},
          isDownloading: true,
          downloadProgress: 45,
          pinDownloadAction: true,
          child: const SizedBox(),
        ),
      );

      final downloading = action('Downloading 45%');
      expect(downloading, findsOneWidget);
      expect(find.text('45%'), findsOneWidget);
      expect(tester.widget<Semantics>(downloading).properties.enabled, isFalse);

      await pumpLesson(
        tester,
        LessonDetailShell(
          title: 'Video Lesson',
          onBack: () {},
          onBookmarkToggle: () {},
          isDownloaded: true,
          pinDownloadAction: true,
          child: const SizedBox(),
        ),
      );

      final downloaded = action('Downloaded');
      expect(downloaded, findsOneWidget);
      expect(find.byIcon(LucideIcons.circleCheck), findsOneWidget);
      expect(tester.widget<Semantics>(downloaded).properties.enabled, isFalse);
    },
  );
}
