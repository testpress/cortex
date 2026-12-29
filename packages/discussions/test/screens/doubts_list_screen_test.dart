import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:discussions/screens/doubts_list_screen.dart';

void main() {
  tearDown(() {
    AppConfig.enableAiDoubtOverride = null;
  });

  Widget buildScreen({
    DoubtQueryType? initialFilter,
    void Function(WidgetRef)? onRef,
    List<DoubtDto> doubts = const [],
  }) {
    return ProviderScope(
      overrides: [
        doubtsListProvider.overrideWith((ref) => Stream.value(doubts)),
        doubtsSyncProvider.overrideWith(() => _FakeDoubtsSync()),
        doubtTopicsSyncProvider.overrideWith((ref) async {}),
      ],
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: LocalizationProvider.delegates,
            home: Column(
              children: [
                Expanded(child: DoubtsListScreen(initialFilter: initialFilter)),
                if (onRef != null)
                  Consumer(
                    builder: (context, ref, _) {
                      onRef(ref);
                      return const SizedBox.shrink();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'places Ask a Doubt above the safe area and clears the last card',
    (tester) async {
      AppConfig.enableAiDoubtOverride = false;
      const size = Size(390, 844);
      const inset = 48.0;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.view.padding = const FakeViewPadding(bottom: inset);
      tester.view.viewPadding = const FakeViewPadding(bottom: inset);
      addTearDown(tester.view.reset);

      final doubts = List.generate(
        12,
        (index) => DoubtDto(
          id: '$index',
          title: 'Doubt $index',
          content: 'Doubt body',
          studentName: 'Student',
          status: DoubtStatus.active,
          createdAt: DateTime(2026),
        ),
      );
      await tester.pumpWidget(buildScreen(doubts: doubts));
      await tester.pumpAndSettle();

      final semanticsHandle = tester.ensureSemantics();
      try {
        final action = find.ancestor(
          of: find.byIcon(LucideIcons.messageCircleQuestionMark),
          matching: find.byType(AppFocusable),
        );
        expect(action, findsOneWidget);
        expect(
          find.descendant(of: action, matching: find.text('Ask a Doubt')),
          findsNothing,
        );
        expect(find.bySemanticsLabel('Ask a Doubt'), findsOneWidget);
        expect(
          tester.getSize(action),
          const Size(
            AppIconButton.minTouchTarget,
            AppIconButton.minTouchTarget,
          ),
        );
        final margin = DesignConfig.defaults().spacing.md;
        final actionBottomRight = tester.getBottomRight(action);
        expect(
          actionBottomRight,
          Offset(size.width - margin, size.height - inset - margin),
        );

        final scrollView = tester.widget<CustomScrollView>(
          find.byType(CustomScrollView),
        );
        final position = scrollView.controller!.position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();

        final lastCard = find.ancestor(
          of: find.text('Doubt 11'),
          matching: find.byType(AppCard),
        );
        expect(
          tester.getBottomRight(lastCard).dy,
          lessThan(tester.getTopRight(action).dy),
        );
      } finally {
        semanticsHandle.dispose();
      }
    },
  );

  group('DoubtsListScreen filter chips bar', () {
    testWidgets('shows filter chips bar when enableAiDoubt is true', (
      tester,
    ) async {
      AppConfig.enableAiDoubtOverride = true;

      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      expect(find.text('All'), findsOneWidget);
      expect(find.text('AI'), findsOneWidget);
      expect(find.text('Mentor'), findsOneWidget);
    });

    testWidgets(
      'completely hides filter chips bar when enableAiDoubt is false',
      (tester) async {
        AppConfig.enableAiDoubtOverride = false;

        await tester.pumpWidget(buildScreen());
        await tester.pumpAndSettle();

        // All filter chips should be omitted
        expect(find.text('All'), findsNothing);
        expect(find.text('AI'), findsNothing);
        expect(find.text('Mentor'), findsNothing);
      },
    );

    testWidgets(
      'resets doubtTypeFilterProvider to null when enableAiDoubt is false even if initialFilter was provided',
      (tester) async {
        AppConfig.enableAiDoubtOverride = false;
        DoubtQueryType? observedFilter = DoubtQueryType.ai;

        await tester.pumpWidget(
          buildScreen(
            initialFilter: DoubtQueryType.ai,
            onRef: (ref) {
              observedFilter = ref.watch(doubtTypeFilterProvider);
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(observedFilter, isNull);
      },
    );

    testWidgets('preserves initialFilter when enableAiDoubt is true', (
      tester,
    ) async {
      AppConfig.enableAiDoubtOverride = true;
      DoubtQueryType? observedFilter;

      await tester.pumpWidget(
        buildScreen(
          initialFilter: DoubtQueryType.ai,
          onRef: (ref) {
            observedFilter = ref.watch(doubtTypeFilterProvider);
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(observedFilter, DoubtQueryType.ai);
    });
  });
}

class _FakeDoubtsSync extends DoubtsSync {
  @override
  Future<({bool hasMore, bool isLoadingMore})> build() async {
    return (hasMore: false, isLoadingMore: false);
  }
}
