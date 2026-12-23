import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child) {
    return LocalizationProvider(
      child: Builder(
        builder: (context) {
          final locale = LocalizationProvider.of(context).locale;
          return Localizations(
            locale: locale,
            delegates: LocalizationProvider.delegates,
            child: DesignProvider(
              config: DesignConfig.defaults(),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  group('AppDrawer edgeOverlayBuilder', () {
    testWidgets('renders optional non-interactive overlay when open', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          AppDrawer(
            isOpen: true,
            onClose: () {},
            sections: const [],
            edgeOverlayBuilder: (_) =>
                const SizedBox(key: Key('drawer-edge-overlay'), width: 40),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('drawer-edge-overlay')), findsOneWidget);
    });
  });
}
