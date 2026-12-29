import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:exams/providers/exam_providers.dart';
import 'package:exams/screens/exams_screen.dart';

class _FakeExamList extends ExamList {
  @override
  Stream<List<CourseDto>> build() => Stream.value(const []);

  @override
  Future<void> initialize() async {}

  @override
  Future<void> loadMore() async {}

  @override
  Future<void> refresh() async {}
}

void main() {
  Widget buildScreen({
    required bool enableCustomTest,
    List<String>? pushedRoutes,
  }) {
    final settings = InstituteSettings.fromJson({
      'enable_custom_test': enableCustomTest,
    });
    final router = GoRouter(
      initialLocation: '/exams',
      routes: [
        GoRoute(path: '/exams', builder: (_, _) => const ExamsScreen()),
        GoRoute(
          path: '/exams/create-custom-exam',
          builder: (_, state) {
            pushedRoutes?.add(state.uri.toString());
            return const SizedBox.shrink();
          },
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        examListProvider.overrideWith(_FakeExamList.new),
        isSyncingExamsProvider.overrideWith((ref) => false),
        isSyncingMoreExamsProvider.overrideWith((ref) => false),
        instituteSettingsProvider.overrideWith((ref) => settings),
      ],
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: WidgetsApp.router(
            color: const Color(0xFF000000),
            locale: const Locale('en'),
            localizationsDelegates: LocalizationProvider.delegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    );
  }

  testWidgets(
    'renders icon-only Custom Exam FAB with preserved semantics and navigation when enabled',
    (tester) async {
      final pushedRoutes = <String>[];
      final semanticsHandle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          buildScreen(enableCustomTest: true, pushedRoutes: pushedRoutes),
        );
        await tester.pumpAndSettle();

        final fab = find.ancestor(
          of: find.byIcon(LucideIcons.wandSparkles),
          matching: find.byType(AppFocusable),
        );
        expect(fab, findsOneWidget);
        expect(find.byIcon(LucideIcons.wandSparkles), findsOneWidget);
        expect(
          find.descendant(of: fab, matching: find.text('Custom Exam')),
          findsNothing,
        );
        expect(find.bySemanticsLabel('Custom Exam'), findsOneWidget);
        expect(
          tester.getSize(fab),
          const Size(
            AppIconButton.minTouchTarget,
            AppIconButton.minTouchTarget,
          ),
        );

        await tester.tap(fab);
        await tester.pumpAndSettle();
        expect(pushedRoutes, ['/exams/create-custom-exam']);
      } finally {
        semanticsHandle.dispose();
      }
    },
  );

  testWidgets('hides Custom Exam FAB when enableCustomTest is false', (
    tester,
  ) async {
    await tester.pumpWidget(buildScreen(enableCustomTest: false));
    await tester.pumpAndSettle();

    expect(find.byIcon(LucideIcons.wandSparkles), findsNothing);
    expect(find.text('Custom Exam'), findsNothing);
  });
}
