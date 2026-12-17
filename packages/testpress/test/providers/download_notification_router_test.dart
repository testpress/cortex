import 'dart:async';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testpress/navigation/app_router.dart';
import 'package:testpress/navigation/bootstrap_provider.dart';
import 'package:testpress/providers/download_notification_router.dart';
import 'package:testpress/providers/push_notification_service.dart';
// ignore: depend_on_referenced_packages
import 'package:background_downloader/background_downloader.dart' as bg;

class _FakeDownloadsService extends Fake implements DownloadsService {
  final _controller = StreamController<DownloadNotificationTap>.broadcast();
  final _videoController = StreamController<List<DownloadItem>>.broadcast();
  DownloadNotificationTap? _pending;

  @override
  Stream<DownloadNotificationTap> get notificationTaps => _controller.stream;

  @override
  Stream<List<DownloadItem>> get downloadsStream => _videoController.stream;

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

  void emitVideoDownloads(List<DownloadItem> items) =>
      _videoController.add(items);

  @override
  void dispose() {
    _controller.close();
    _videoController.close();
  }
}

class _FakePushNotificationService extends Fake
    implements PushNotificationService {
  final List<({String title, String payload, int notificationId})> showCalls =
      [];

  @override
  Future<void> showDownloadCompleteNotification({
    required String title,
    required String payload,
    required int notificationId,
  }) async {
    showCalls.add((
      title: title,
      payload: payload,
      notificationId: notificationId,
    ));
  }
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

  testWidgets(
    'falls back to /downloads?tab=attachments for unmapped video taskId with no DB row',
    (tester) async {
      final fakeService = _FakeDownloadsService();
      addTearDown(fakeService.dispose);

      final fakeRepo = _FakeDownloadsRepository(const {});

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

      fakeService.emitTap(
        bg.NotificationType.complete,
        taskId: 'video-uuid-999',
      );
      await tester.pumpAndSettle();

      expect(find.text('Downloads:attachments'), findsOneWidget);
    },
  );

  testWidgets(
    'defers pending tap navigation until MaterialApp.router mounts Navigator',
    (tester) async {
      final fakeService = _FakeDownloadsService();
      addTearDown(fakeService.dispose);

      final fakeRepo = _FakeDownloadsRepository(const {});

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
        ],
      );
      addTearDown(router.dispose);

      // Buffer a pending tap before MaterialApp.router mounts the Navigator.
      fakeService.bufferNotificationTap(
        const DownloadNotificationTap(
          taskId: 'pdf_88',
          notificationType: bg.NotificationType.complete,
        ),
      );

      final container = ProviderContainer(
        overrides: [
          downloadsServiceProvider.overrideWithValue(fakeService),
          downloadsRepositoryProvider.overrideWith((_) async => fakeRepo),
          goRouterProvider.overrideWithValue(router),
          bootstrapProvider.overrideWithValue(BootstrapState.authenticated),
        ],
      );
      addTearDown(container.dispose);

      // Initialize router before pumping MaterialApp.router (navigatorKey.currentState == null).
      container.read(downloadNotificationRouterProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lesson:88'), findsOneWidget);
    },
  );

  testWidgets(
    'posts tappable completion notification with lesson route when video download finishes',
    (tester) async {
      final fakeService = _FakeDownloadsService();
      addTearDown(fakeService.dispose);
      final fakePush = _FakePushNotificationService();

      final container = ProviderContainer(
        overrides: [
          downloadsServiceProvider.overrideWithValue(fakeService),
          pushNotificationServiceProvider.overrideWithValue(fakePush),
          bootstrapProvider.overrideWithValue(BootstrapState.authenticated),
        ],
      );
      addTearDown(container.dispose);

      container.read(downloadNotificationRouterProvider);

      DownloadItem buildVideo(
        String id,
        DownloadStatus status, {
        String? taskId,
      }) => DownloadItem(
        id: id,
        title: 'Video $id',
        course: 'Course',
        chapter: 'Chapter',
        sizeInBytes: 1000,
        downloadedDate: '2026-12-17',
        type: DownloadType.video,
        status: status,
        progress: status == DownloadStatus.completed ? 100 : 50,
        taskId: taskId,
      );

      // Already-completed download at startup should not trigger a notification.
      fakeService.emitVideoDownloads([
        buildVideo('existing', DownloadStatus.completed, taskId: 'video_10'),
      ]);
      await pumpEventQueue();
      expect(fakePush.showCalls, isEmpty);

      // In-flight download -> completed with lesson_id posts lesson route payload.
      fakeService.emitVideoDownloads([
        buildVideo('asset-55', DownloadStatus.downloading, taskId: 'video_55'),
      ]);
      await pumpEventQueue();
      fakeService.emitVideoDownloads([
        buildVideo('asset-55', DownloadStatus.completed, taskId: 'video_55'),
      ]);
      await pumpEventQueue();

      expect(fakePush.showCalls, [
        (
          title: 'Video asset-55',
          payload: '/study/lesson/55',
          notificationId: javaStringHashCode('asset-55'),
        ),
      ]);
      expect(javaStringHashCode('abc'), 96354);

      // Repeated completed emission for the same video must not post a second notification.
      fakeService.emitVideoDownloads([
        buildVideo('asset-55', DownloadStatus.completed, taskId: 'video_55'),
      ]);
      await pumpEventQueue();
      expect(fakePush.showCalls, hasLength(1));

      // In-flight download without taskId falls back to /downloads?tab=video.
      fakeService.emitVideoDownloads([
        buildVideo('asset-no-id', DownloadStatus.downloading),
      ]);
      await pumpEventQueue();
      fakeService.emitVideoDownloads([
        buildVideo('asset-no-id', DownloadStatus.completed),
      ]);
      await pumpEventQueue();

      expect(fakePush.showCalls.last.payload, '/downloads');
    },
  );

  testWidgets(
    'prefers lessonId from video_ taskId instead of asset UUID in DB row',
    (tester) async {
      final fakeService = _FakeDownloadsService();
      addTearDown(fakeService.dispose);

      final fakeRepo = _FakeDownloadsRepository({
        'video_42': DownloadItem(
          id: 'asset-uuid-42',
          title: 'Video 42',
          course: 'Course',
          chapter: 'Chapter',
          sizeInBytes: 100,
          downloadedDate: '2026-12-17',
          type: DownloadType.video,
          status: DownloadStatus.completed,
          progress: 100,
          taskId: 'video_42',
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

      fakeService.emitTap(bg.NotificationType.complete, taskId: 'video_42');
      await tester.pumpAndSettle();

      expect(find.text('Lesson:42'), findsOneWidget);
    },
  );

  testWidgets(
    'navigates to lesson route for video_<id> tap when no DB row exists',
    (tester) async {
      final fakeService = _FakeDownloadsService();
      addTearDown(fakeService.dispose);

      final fakeRepo = _FakeDownloadsRepository(const {});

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

      fakeService.emitTap(bg.NotificationType.complete, taskId: 'video_91');
      await tester.pumpAndSettle();

      expect(find.text('Lesson:91'), findsOneWidget);
    },
  );
}
