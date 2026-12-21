import 'package:core/accessibility/app_semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppSemantics.container', () {
    testWidgets('sets container with optional label and selected state', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              AppSemantics.container(
                label: 'Question 1',
                child: const Text('First'),
              ),
              AppSemantics.container(
                selected: true,
                child: const Text('Choice A'),
              ),
            ],
          ),
        ),
      );

      final labeled = tester.widget<Semantics>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.container &&
              widget.properties.label == 'Question 1',
        ),
      );
      expect(labeled.properties.selected, isNull);

      final selected = tester.widget<Semantics>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.container &&
              widget.properties.selected == true,
        ),
      );
      expect(selected.properties.label, isNull);
    });
  });
}
