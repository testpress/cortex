import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return DesignProvider(
    config: DesignConfig.defaults(),
    child: WidgetsApp(
      color: const Color(0xFFFFFFFF),
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      onGenerateRoute: (_) => AppRoute(
        page: Directionality(textDirection: TextDirection.ltr, child: child),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'CustomFormSelectField clear (x) button meets 48dp target and semantics',
    (tester) async {
      final handle = tester.ensureSemantics();
      String? currentValue = 'Option A';

      await tester.pumpWidget(
        _wrap(
          CustomFormSelectField(
            fieldKey: 'batch',
            label: 'Batch',
            options: const [
              (value: 'Option A', label: 'Option A'),
              (value: 'Option B', label: 'Option B'),
            ],
            requiredField: false,
            value: currentValue,
            onChanged: (value) => currentValue = value,
          ),
        ),
      );

      final removeFinder = find.bySemanticsLabel('Remove');
      expect(removeFinder, findsOneWidget);
      final removeSize = tester.getSize(removeFinder);
      expect(removeSize.width, greaterThanOrEqualTo(48));
      expect(removeSize.height, greaterThanOrEqualTo(48));

      final triggerSize = tester.getSize(
        find.byKey(const ValueKey('custom-form-options-batch')),
      );
      expect(triggerSize.height, greaterThanOrEqualTo(48));

      await tester.tap(removeFinder);
      await tester.pump();
      expect(currentValue, isNull);
      handle.dispose();
    },
  );
}
