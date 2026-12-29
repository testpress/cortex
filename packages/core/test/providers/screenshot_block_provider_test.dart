import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:no_screenshot/secure_widget.dart';

class _StatefulProbe extends StatefulWidget {
  const _StatefulProbe({required this.onInit, required this.onDispose});

  final VoidCallback onInit;
  final VoidCallback onDispose;

  @override
  State<_StatefulProbe> createState() => _StatefulProbeState();
}

class _StatefulProbeState extends State<_StatefulProbe> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox(key: Key('content'));
}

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
    testWidgets(
      'wraps child in SecureWidget only when enabled without recreating state',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        var initCount = 0;
        var disposeCount = 0;

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: AppScreenshotGuard(
              child: _StatefulProbe(
                onInit: () => initCount++,
                onDispose: () => disposeCount++,
              ),
            ),
          ),
        );

        expect(find.byType(SecureWidget), findsOneWidget);
        expect(find.byKey(const Key('content')), findsOneWidget);
        expect(initCount, 1);
        expect(disposeCount, 0);

        container.read(screenshotBlockProvider.notifier).toggle();
        await tester.pump();

        expect(find.byType(SecureWidget), findsNothing);
        expect(find.byKey(const Key('content')), findsOneWidget);
        expect(initCount, 1);
        expect(disposeCount, 0);

        container.read(screenshotBlockProvider.notifier).toggle();
        await tester.pump();

        expect(find.byType(SecureWidget), findsOneWidget);
        expect(initCount, 1);
        expect(disposeCount, 0);
      },
    );
  });
}
