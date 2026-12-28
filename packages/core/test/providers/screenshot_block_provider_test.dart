import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:no_screenshot/secure_widget.dart';

void main() {
  group('screenshotBlockProvider', () {
    test('defaults to true and resets to true in a new container', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(screenshotBlockProvider), isTrue);

      final next = container.read(screenshotBlockProvider.notifier).toggle();
      expect(next, isFalse);
      expect(container.read(screenshotBlockProvider), isFalse);

      final freshContainer = ProviderContainer();
      addTearDown(freshContainer.dispose);
      expect(freshContainer.read(screenshotBlockProvider), isTrue);
    });
  });

  group('AppScreenshotGuard', () {
    testWidgets('wraps child in SecureWidget only when enabled', (
      tester,
    ) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const AppScreenshotGuard(child: SizedBox(key: Key('content'))),
        ),
      );

      expect(find.byType(SecureWidget), findsOneWidget);
      expect(find.byKey(const Key('content')), findsOneWidget);

      container.read(screenshotBlockProvider.notifier).toggle();
      await tester.pump();

      expect(find.byType(SecureWidget), findsNothing);
      expect(find.byKey(const Key('content')), findsOneWidget);
    });
  });
}
