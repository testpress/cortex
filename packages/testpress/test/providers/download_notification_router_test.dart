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
  final _controller = StreamController<DownloadNotificationTap>.broadcast();
  DownloadNotificationTap? _pending;

  @override
  Stream<DownloadNotificationTap> get notificationTaps => _controller.stream;

  @override
  void bufferNotificationTap(DownloadNotificationTap tap) {
    _pending = tap;
  }

  @override
  DownloadNotificationTap? consumePendingNotificationTap() {
    final p = _pending;
    _pending = null;
    return p;
  }

  @override
  void clearPendingNotificationTap() {
    _pending = null;
  }

  void emitTap(bg.NotificationType type, {String taskId = 'pdf_temp_123'}) =>
      _controller.add(
        DownloadNotificationTap(taskId: taskId, notificationType: type),
      );

  @override
  void dispose() => _controller.close();
}

class _FakeDownloadsRepository extends Fake implements DownloadsRepository {
  _FakeDownloadsRepository(this._itemsByTaskId);

  final Map<String, DownloadItem> _itemsByTaskId;

  @override
  Future<DownloadItem?> getDownloadByTaskId(String taskId) async =>
      _itemsByTaskId[taskId];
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
        downloadsRepositoryProvider.overrideWith(
          (_) async => _FakeDownloadsRepository(const {}),
        ),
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

  testWidgets(
    'buffers tap while bootstrap is not authenticated, then navigates once authenticated',
    (tester) async {
      final fakeService = _FakeDownloadsService();
      addTearDown(fakeService.dispose);

      final testBootstrapProvider = StateProvider<BootstrapState>(
        (_) => BootstrapState.loading,
      );

      final rootKey = GlobalKey<NavigatorState>();
      final router = GoRouter(
        navigatorKey: rootKey,
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, _) => const SizedBox(key: Key('home')),
          ),
          GoRoute(
            path: '/downloads',
            parentNavigatorKey: rootKey,
            builder: (_, state) => Text(
              'Downloads:${state.uri.queryParameters['tab'] ?? 'video'}',
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      final container = ProviderContainer(
        overrides: [
          downloadsServiceProvider.overrideWithValue(fakeService),
          downloadsRepositoryProvider.overrideWith(
            (_) async => _FakeDownloadsRepository(const {}),
          ),
          goRouterProvider.overrideWithValue(router),
          bootstrapProvider.overrideWith(
            (ref) => ref.watch(testBootstrapProvider),
          ),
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

      // Subscribe before bootstrap reaches authenticated
      container.read(downloadNotificationRouterProvider);

      // Tap arrives while still loading -> should be buffered, not navigated yet
      fakeService.emitTap(bg.NotificationType.complete);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home')), findsOneWidget);
      expect(find.text('Downloads:attachments'), findsNothing);

      // Transition to authenticated -> should flush buffered tap and navigate
      container.read(testBootstrapProvider.notifier).state =
          BootstrapState.authenticated;
      await tester.pumpAndSettle();
      expect(find.text('Downloads:attachments'), findsOneWidget);
    },
  );

  testWidgets(
    'discards tap when bootstrap settles to unauthenticated so later login does not navigate',
    (tester) async {
      final fakeService = _FakeDownloadsService();
      addTearDown(fakeService.dispose);

      final testBootstrapProvider = StateProvider<BootstrapState>(
        (_) => BootstrapState.loading,
      );

      final rootKey = GlobalKey<NavigatorState>();
      final router = GoRouter(
        navigatorKey: rootKey,
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, _) => const SizedBox(key: Key('home')),
          ),
          GoRoute(
            path: '/downloads',
            parentNavigatorKey: rootKey,
            builder: (_, state) => Text(
              'Downloads:${state.uri.queryParameters['tab'] ?? 'video'}',
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      final container = ProviderContainer(
        overrides: [
          downloadsServiceProvider.overrideWithValue(fakeService),
          downloadsRepositoryProvider.overrideWith(
            (_) async => _FakeDownloadsRepository(const {}),
          ),
          goRouterProvider.overrideWithValue(router),
          bootstrapProvider.overrideWith(
            (ref) => ref.watch(testBootstrapProvider),
          ),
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

      container.read(downloadNotificationRouterProvider);

      // Tap arrives while loading, then bootstrap settles to unauthenticated.
      fakeService.emitTap(bg.NotificationType.complete);
      await tester.pumpAndSettle();
      container.read(testBootstrapProvider.notifier).state =
          BootstrapState.unauthenticated;
      await tester.pumpAndSettle();

      // Another tap while unauthenticated should also be discarded.
      fakeService.emitTap(bg.NotificationType.complete);
      await tester.pumpAndSettle();

      // User manually logs in later -> must stay on /home, not jump to /downloads.
      container.read(testBootstrapProvider.notifier).state =
          BootstrapState.authenticated;
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home')), findsOneWidget);
      expect(find.text('Downloads:attachments'), findsNothing);
    },
  );

  testWidgets(
    'navigates to /study/lesson/:id when repository resolves taskId and avoids duplicate push',
    (tester) async {
      final fakeService = _FakeDownloadsService();
      addTearDown(fakeService.dispose);

      final fakeRepo = _FakeDownloadsRepository({
        'pdf_42': DownloadItem(
          id: '42',
          title: 'Lesson 42',
          course: 'Course',
          chapter: 'Chapter',
          sizeInBytes: 100,
          downloadedDate: '2026-12-17',
          type: DownloadType.attachment,
          status: DownloadStatus.completed,
          progress: 100,
          taskId: 'pdf_42',
        ),
      });

      final rootKey = GlobalKey<NavigatorState>();
      final router = GoRouter(
        navigatorKey: rootKey,
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, _) => const SizedBox(key: Key('home')),
          ),
          GoRoute(
            path: '/study/lesson/:id',
            parentNavigatorKey: rootKey,
            builder: (_, state) => Text('Lesson:${state.pathParameters['id']}'),
          ),
          GoRoute(
            path: '/downloads',
            parentNavigatorKey: rootKey,
            builder: (_, state) => Text(
              'Downloads:${state.uri.queryParameters['tab'] ?? 'video'}',
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      final container = ProviderContainer(
        overrides: [
          downloadsServiceProvider.overrideWithValue(fakeService),
          downloadsRepositoryProvider.overrideWith((_) async => fakeRepo),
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

      container.read(downloadNotificationRouterProvider);

      fakeService.emitTap(bg.NotificationType.complete, taskId: 'pdf_42');
      await tester.pumpAndSettle();
      expect(find.text('Lesson:42'), findsOneWidget);

      // Duplicate tap on same lesson should not push another route.
      fakeService.emitTap(bg.NotificationType.complete, taskId: 'pdf_42');
      await tester.pumpAndSettle();

      router.pop();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home')), findsOneWidget);
    },
  );

  testWidgets(
    'falls back to taskId prefix when DB record is missing and buffers cold-start lesson tap',
    (tester) async {
      final fakeService = _FakeDownloadsService();
      addTearDown(fakeService.dispose);

      final fakeRepo = _FakeDownloadsRepository(const {});
      final testBootstrapProvider = StateProvider<BootstrapState>(
        (_) => BootstrapState.loading,
      );

      final rootKey = GlobalKey<NavigatorState>();
      final router = GoRouter(
        navigatorKey: rootKey,
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, _) => const SizedBox(key: Key('home')),
          ),
          GoRoute(
            path: '/study/lesson/:id',
            parentNavigatorKey: rootKey,
            builder: (_, state) => Text('Lesson:${state.pathParameters['id']}'),
          ),
          GoRoute(
            path: '/downloads',
            parentNavigatorKey: rootKey,
            builder: (_, state) => Text(
              'Downloads:${state.uri.queryParameters['tab'] ?? 'video'}',
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      final container = ProviderContainer(
        overrides: [
          downloadsServiceProvider.overrideWithValue(fakeService),
          downloadsRepositoryProvider.overrideWith((_) async => fakeRepo),
          goRouterProvider.overrideWithValue(router),
          bootstrapProvider.overrideWith(
            (ref) => ref.watch(testBootstrapProvider),
          ),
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

      container.read(downloadNotificationRouterProvider);

      // Cold-start tap arrives while loading -> buffered.
      fakeService.emitTap(bg.NotificationType.complete, taskId: 'att_77');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home')), findsOneWidget);

      // Authenticated -> flushes and navigates to /study/lesson/77 via att_ fallback.
      container.read(testBootstrapProvider.notifier).state =
          BootstrapState.authenticated;
      await tester.pumpAndSettle();
      expect(find.text('Lesson:77'), findsOneWidget);
    },
  );
}
