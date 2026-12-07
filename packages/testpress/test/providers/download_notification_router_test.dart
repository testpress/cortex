import 'dart:async';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testpress/navigation/app_router.dart';
import 'package:testpress/navigation/bootstrap_provider.dart';
import 'package:testpress/providers/download_notification_router.dart';
// ignore: depend_on_referenced_packages
import 'package:background_downloader/background_downloader.dart' as bg;

class _FakeDownloadsService extends Fake implements DownloadsService {
  final _controller = StreamController<bg.NotificationType>.broadcast();
  bg.NotificationType? _pending;

  @override
  Stream<bg.NotificationType> get notificationTaps => _controller.stream;

  @override
  bg.NotificationType? consumePendingNotificationTap() {
    final p = _pending;
    _pending = null;
    return p;
  }

  @override
  void clearPendingNotificationTap() {
    _pending = null;
  }

  void emitTap(bg.NotificationType type) => _controller.add(type);

  @override
  void dispose() => _controller.close();
}

void main() {
  testWidgets('does not push duplicate /downloads when already on /downloads', (
    tester,
  ) async {
    final fakeService = _FakeDownloadsService();
    addTearDown(fakeService.dispose);

    final rootKey = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: rootKey,
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => shell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (_, _) => const SizedBox(key: Key('home')),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/downloads',
          parentNavigatorKey: rootKey,
          builder: (_, state) =>
              Text('Downloads:${state.uri.queryParameters['tab'] ?? 'video'}'),
        ),
      ],
    );
    addTearDown(router.dispose);

    final container = ProviderContainer(
      overrides: [
        downloadsServiceProvider.overrideWithValue(fakeService),
        goRouterProvider.overrideWithValue(router),
        bootstrapProvider.overrideWithValue(BootstrapState.authenticated),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    // Initialize router listener
    container.read(downloadNotificationRouterProvider);

    // First tap: should push /downloads?tab=attachments
    fakeService.emitTap(bg.NotificationType.complete);
    await tester.pumpAndSettle();
    expect(find.text('Downloads:attachments'), findsOneWidget);

    // Second tap while already on /downloads?tab=attachments: should NOT push again
    fakeService.emitTap(bg.NotificationType.complete);
    await tester.pumpAndSettle();

    // Single pop should return directly to /home
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home')), findsOneWidget);
  });
}
