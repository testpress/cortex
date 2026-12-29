import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core/core.dart';
import 'package:courses/widgets/lesson_detail/ask_doubt_fab.dart';

void main() {
  Widget buildSubject({required VoidCallback onTap}) {
    return DesignProvider(
      config: DesignConfig.defaults(),
      child: LocalizationProvider(
        child: WidgetsApp(
          color: const Color(0xFF000000),
          locale: const Locale('en'),
          localizationsDelegates: LocalizationProvider.delegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, _) => Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: AskDoubtFab(onTap: onTap),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'renders icon-only 48x48 button with preserved semantics and tap handler',
    (tester) async {
      var tapped = false;
      final semanticsHandle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(buildSubject(onTap: () => tapped = true));
        await tester.pumpAndSettle();

        expect(find.text('Ask Doubt'), findsNothing);
        expect(
            find.byIcon(LucideIcons.messageCircleQuestionMark), findsOneWidget);
        expect(
          tester.getSize(find.byType(AskDoubtFab)),
          const Size(
              AppIconButton.minTouchTarget, AppIconButton.minTouchTarget),
        );

        final semanticsFinder = find.bySemanticsLabel('Ask Doubt');
        expect(semanticsFinder, findsOneWidget);
        final semanticsNode = tester.getSemantics(semanticsFinder);
        expect(semanticsNode.label, 'Ask Doubt');
        expect(
          find.ancestor(
            of: find.byType(AppFocusable),
            matching: find.byType(ExcludeSemantics),
          ),
          findsOneWidget,
        );

        await tester.tap(find.byType(AskDoubtFab));
        expect(tapped, isTrue);
      } finally {
        semanticsHandle.dispose();
      }
    },
  );
}
