// ignore_for_file: depend_on_referenced_packages

import 'package:core/core.dart';
import 'package:core/data/auth/auth_api_service.dart';
import 'package:core/data/auth/auth_repository.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testpress/widgets/dashboard_drawer.dart';
import 'package:testpress/widgets/forum_password_gate.dart';

class _FakeAuthRepository extends AuthRepository {
  int verifyCalls = 0;

  _FakeAuthRepository()
    : super(
        apiService: AuthApiService(dio: Dio(), sentryService: SentryService()),
        localDataSource: AuthLocalDataSource(),
        dataSource: MockDataSource(),
      );

  @override
  Future<Duration> verifyPassword(String password) async {
    verifyCalls += 1;
    if (password != 'secret') {
      throw AuthException.unauthorized();
    }
    return const Duration(seconds: 120);
  }
}

InstituteSettings _forumSettings({bool isStepUpAuthEnabled = false}) =>
    InstituteSettings.fromJson({
      'domain_url': 'https://example.test',
      'forum_enabled': true,
      'is_step_up_authentication_enabled': isStepUpAuthEnabled,
    });

void main() {
  Widget buildRouterApp(ProviderContainer container, GoRouter router) {
    return UncontrolledProviderScope(
      container: container,
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              return WidgetsApp.router(
                color: const Color(0xFF000000),
                routerConfig: router,
                locale: LocalizationProvider.of(context).locale,
                localizationsDelegates: LocalizationProvider.delegates,
              );
            },
          ),
        ),
      ),
    );
  }

  testWidgets('skips prompt when backend step-up auth setting is false', (
    tester,
  ) async {
    final repo = _FakeAuthRepository();
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        instituteSettingsProvider.overrideWith(
          (ref) => _forumSettings(isStepUpAuthEnabled: false),
        ),
      ],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/home/discussions/forum',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => const AppText.body('Home Screen'),
        ),
        GoRoute(
          path: '/home/discussions/forum',
          builder: (_, _) =>
              const ForumPasswordGate(child: AppText.body('Forum Content')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(buildRouterApp(container, router));
    await tester.pumpAndSettle();

    expect(find.text('Forum Content'), findsOneWidget);
    expect(find.text("Verify it's really you"), findsNothing);
  });

  testWidgets('direct route blocks forum until verified and cancels back', (
    tester,
  ) async {
    final repo = _FakeAuthRepository();
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        instituteSettingsProvider.overrideWith(
          (ref) => _forumSettings(isStepUpAuthEnabled: true),
        ),
      ],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/home/discussions/forum',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => const AppText.body('Home Screen'),
        ),
        GoRoute(
          path: '/home/discussions/forum',
          builder: (_, _) =>
              const ForumPasswordGate(child: AppText.body('Forum Content')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(buildRouterApp(container, router));
    // AppLoadingIndicator animates continuously while gated, so pump fixed frames
    // instead of pumpAndSettle() until Cancel dismisses the gate route.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Forum content is hidden behind a loading indicator while prompt is visible.
    expect(find.text('Forum Content'), findsNothing);
    expect(find.byType(AppLoadingIndicator), findsOneWidget);
    expect(find.text("Verify it's really you"), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Home Screen'), findsOneWidget);
    expect(find.text('Forum Content'), findsNothing);
  });

  testWidgets('drawer forum tap verifies once and remembers 2-minute window', (
    tester,
  ) async {
    final repo = _FakeAuthRepository();
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        isHomeDrawerOpenProvider.overrideWith((ref) => true),
        instituteSettingsProvider.overrideWith(
          (ref) => _forumSettings(isStepUpAuthEnabled: true),
        ),
      ],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(path: '/home', builder: (_, _) => const DashboardDrawer()),
        GoRoute(
          path: '/home/discussions/forum',
          builder: (_, _) =>
              const ForumPasswordGate(child: AppText.body('Forum Content')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(buildRouterApp(container, router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Discussions Forum'));
    await tester.pumpAndSettle();

    expect(find.text("Verify it's really you"), findsOneWidget);
    expect(find.text('Forum Content'), findsNothing);

    await tester.enterText(find.byType(EditableText), 'secret');
    await tester.pump();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(repo.verifyCalls, 1);
    expect(find.text('Forum Content'), findsOneWidget);

    // Navigating back and re-entering within 2 minutes skips prompt.
    router.go('/home');
    await tester.pumpAndSettle();
    router.go('/home/discussions/forum');
    await tester.pumpAndSettle();

    expect(find.text('Forum Content'), findsOneWidget);
    expect(repo.verifyCalls, 1);
  });

  testWidgets('drawer forum tap stays on home when prompt is cancelled', (
    tester,
  ) async {
    final repo = _FakeAuthRepository();
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        isHomeDrawerOpenProvider.overrideWith((ref) => true),
        instituteSettingsProvider.overrideWith(
          (ref) => _forumSettings(isStepUpAuthEnabled: true),
        ),
      ],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(path: '/home', builder: (_, _) => const DashboardDrawer()),
        GoRoute(
          path: '/home/discussions/forum',
          builder: (_, _) =>
              const ForumPasswordGate(child: AppText.body('Forum Content')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(buildRouterApp(container, router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Discussions Forum'));
    await tester.pumpAndSettle();

    expect(find.text("Verify it's really you"), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Forum Content'), findsNothing);
    expect(repo.verifyCalls, 0);
  });

  testWidgets(
    'open screen stays accessible when window expires and widget rebuilds',
    (tester) async {
      DateTime now = DateTime(2026, 1, 1, 10, 0);
      final rebuildTick = ValueNotifier<int>(0);
      addTearDown(rebuildTick.dispose);
      final repo = _FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
          stepUpAuthClockProvider.overrideWithValue(() => now),
          instituteSettingsProvider.overrideWith(
            (ref) => _forumSettings(isStepUpAuthEnabled: true),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = GoRouter(
        initialLocation: '/home/discussions/forum',
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, _) => const AppText.body('Home Screen'),
          ),
          GoRoute(
            path: '/home/discussions/forum',
            builder: (_, _) => ValueListenableBuilder<int>(
              valueListenable: rebuildTick,
              builder: (_, _, _) =>
                  const ForumPasswordGate(child: AppText.body('Forum Content')),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(buildRouterApp(container, router));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(find.byType(EditableText), 'secret');
      await tester.pump();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(find.text('Forum Content'), findsOneWidget);

      // Advance past the 2-minute window and trigger a rebuild of the gate.
      now = now.add(const Duration(minutes: 3));
      rebuildTick.value += 1;
      await tester.pumpAndSettle();

      expect(find.text('Forum Content'), findsOneWidget);
      expect(find.byType(AppLoadingIndicator), findsNothing);
      expect(find.text("Verify it's really you"), findsNothing);
    },
  );

  testWidgets(
    'step-up reset while mounted re-prompts instead of showing stuck spinner',
    (tester) async {
      final repo = _FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
          instituteSettingsProvider.overrideWith(
            (ref) => _forumSettings(isStepUpAuthEnabled: true),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = GoRouter(
        initialLocation: '/home/discussions/forum',
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, _) => const AppText.body('Home Screen'),
          ),
          GoRoute(
            path: '/home/discussions/forum',
            builder: (_, _) =>
                const ForumPasswordGate(child: AppText.body('Forum Content')),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(buildRouterApp(container, router));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(find.byType(EditableText), 'secret');
      await tester.pump();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(find.text('Forum Content'), findsOneWidget);

      // Clearing step-up state while still mounted re-schedules the prompt.
      container.read(stepUpAuthProvider.notifier).reset();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Forum Content'), findsNothing);
      expect(find.text("Verify it's really you"), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Home Screen'), findsOneWidget);
    },
  );

  testWidgets(
    'cancelling prompt does not schedule a duplicate prompt on rebuild',
    (tester) async {
      final rebuildTick = ValueNotifier<int>(0);
      addTearDown(rebuildTick.dispose);
      final repo = _FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
          instituteSettingsProvider.overrideWith(
            (ref) => _forumSettings(isStepUpAuthEnabled: true),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, _) => const AppText.body('Home Screen'),
          ),
          GoRoute(
            path: '/home/discussions/forum',
            builder: (_, _) => ValueListenableBuilder<int>(
              valueListenable: rebuildTick,
              builder: (_, _, _) =>
                  const ForumPasswordGate(child: AppText.body('Forum Content')),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(buildRouterApp(container, router));
      await tester.pumpAndSettle();

      router.push('/home/discussions/forum');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text("Verify it's really you"), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      // Rebuild gate while pop transition is still active.
      rebuildTick.value += 1;
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text("Verify it's really you"), findsNothing);
      expect(find.text('Home Screen'), findsOneWidget);
    },
  );
}
