import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:no_screenshot/secure_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('screenshotBlockProvider', () {
    test('defaults to true and persists toggle in SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(screenshotBlockProvider), isTrue);

      final next = await container
          .read(screenshotBlockProvider.notifier)
          .toggle();
      expect(next, isFalse);
      expect(container.read(screenshotBlockProvider), isFalse);
      expect(prefs.getBool('screenshot_block_enabled'), isFalse);

      final reContainer = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(reContainer.dispose);
      expect(reContainer.read(screenshotBlockProvider), isFalse);
    });
  });

  group('AppScreenshotGuard', () {
    testWidgets('wraps child in SecureWidget only when enabled', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const AppScreenshotGuard(child: SizedBox(key: Key('content'))),
        ),
      );

      expect(find.byType(SecureWidget), findsOneWidget);
      expect(find.byKey(const Key('content')), findsOneWidget);

      await container.read(screenshotBlockProvider.notifier).toggle();
      await tester.pump();

      expect(find.byType(SecureWidget), findsNothing);
      expect(find.byKey(const Key('content')), findsOneWidget);
    });
  });
}
