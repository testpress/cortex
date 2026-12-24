import 'package:core/data/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:testpress/navigation/bootstrap_provider.dart';
import 'package:testpress/navigation/routes/auth_routes.dart';
import 'package:testpress/navigation/routes/deep_link_routes.dart';

const _tenantHost = 'portal.alpha.example';
const _secondTenantHost = 'learn.beta.example';
const _tenantBaseUrl = 'https://$_tenantHost';
const _secondTenantBaseUrl = 'https://$_secondTenantHost';

InstituteSettings _settingsFor(String baseUrl) =>
    InstituteSettings.fromJson({'domain_url': baseUrl});

List<RouteBase> _destinationRoutes() => [
  GoRoute(path: '/home', builder: (_, _) => const Text('HomeScreen')),
  GoRoute(path: '/login', builder: (_, _) => const Text('LoginScreen')),
  GoRoute(path: '/study', builder: (_, _) => const Text('StudyScreen')),
  GoRoute(path: '/exams', builder: (_, _) => const Text('ExamsScreen')),
  GoRoute(
    path: '/forgot-password',
    builder: (_, _) => const Text('ForgotPasswordScreen'),
  ),
  GoRoute(
    path: '/home/posts/:slug',
    builder: (_, state) => Text('PostScreen:${state.pathParameters['slug']}'),
  ),
  GoRoute(
    path: '/study/lesson/:id',
    builder: (_, state) => Text('LessonScreen:${state.pathParameters['id']}'),
  ),
  GoRoute(
    path: '/store/product/:slug',
    builder: (_, state) =>
        Text('ProductScreen:${state.pathParameters['slug']}'),
  ),
  GoRoute(path: '/profile', builder: (_, _) => const Text('ProfileScreen')),
  GoRoute(
    path: '/profile/settings',
    builder: (_, _) => const Text('SettingsScreen'),
  ),
];

GoRouter _buildDeepLinkRouter({
  required String initialLocation,
  GoRouterRedirect? redirect,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: redirect,
    onException: (context, state, router) => router.go('/home'),
    routes: [...DeepLinkRoutes.routes, ..._destinationRoutes()],
  );
}

ProviderContainer _buildContainer({
  String? instituteBaseUrl,
  StateProvider<BootstrapState>? bootstrapState,
}) {
  return ProviderContainer(
    overrides: [
      instituteSettingsProvider.overrideWith(
        (ref) =>
            instituteBaseUrl == null ? null : _settingsFor(instituteBaseUrl),
      ),
      if (bootstrapState != null)
        bootstrapProvider.overrideWith((ref) => ref.watch(bootstrapState)),
    ],
  );
}

Future<GoRouter> _pumpRouter(
  WidgetTester tester, {
  required GoRouter router,
  ProviderContainer? container,
  String? instituteBaseUrl,
}) async {
  final effectiveContainer =
      container ??
      _buildContainer(instituteBaseUrl: instituteBaseUrl ?? _tenantBaseUrl);
  if (container == null) addTearDown(effectiveContainer.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: effectiveContainer,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  group('DeepLinkRoutes', () {
    testWidgets(
      'maps cold-start tenant URL using configured institute settings',
      (tester) async {
        final router = await _pumpRouter(
          tester,
          router: _buildDeepLinkRouter(
            initialLocation: '$_tenantBaseUrl/courses/8/contents/3899',
          ),
        );

        expect(router.state.uri.path, '/study/lesson/3899');
        expect(find.text('LessonScreen:3899'), findsOneWidget);
      },
    );

    testWidgets('resolves different white-label tenants dynamically', (
      tester,
    ) async {
      final router = await _pumpRouter(
        tester,
        instituteBaseUrl: _secondTenantBaseUrl,
        router: _buildDeepLinkRouter(
          initialLocation: '$_secondTenantBaseUrl/courses/8/contents/3899',
        ),
      );

      expect(router.state.uri.path, '/study/lesson/3899');
      expect(find.text('LessonScreen:3899'), findsOneWidget);
    });

    testWidgets('maps warm-start platform link into post detail route', (
      tester,
    ) async {
      final router = _buildDeepLinkRouter(initialLocation: '/home');
      await _pumpRouter(tester, router: router);

      await router.routeInformationProvider.didPushRouteInformation(
        RouteInformation(uri: Uri.parse('$_tenantBaseUrl/p/welcome-post')),
      );
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/home/posts/welcome-post');
      expect(router.state.uri.queryParameters['is_short_link'], 'true');
      expect(find.text('PostScreen:welcome-post'), findsOneWidget);
    });

    testWidgets('maps supported web aliases without tenant literals', (
      tester,
    ) async {
      final cases = <String, String>{
        '$_tenantBaseUrl/courses/python/chapter-1/2063': '/study/lesson/2063',
        '$_tenantBaseUrl/chapters': '/study',
        '$_tenantBaseUrl/exams/available': '/exams',
        '$_tenantBaseUrl/password/reset/confirm/abc/set-password':
            '/forgot-password',
        '$_tenantBaseUrl/user/settings': '/profile/settings',
      };

      for (final entry in cases.entries) {
        final router = _buildDeepLinkRouter(initialLocation: entry.key);
        await _pumpRouter(tester, router: router);
        expect(
          router.state.uri.path,
          entry.value,
          reason: 'Failed to map ${entry.key}',
        );
        await tester.pumpWidget(const SizedBox.shrink());
        router.dispose();
      }
    });

    testWidgets('falls back to home for unknown tenant web paths', (
      tester,
    ) async {
      final router = await _pumpRouter(
        tester,
        router: _buildDeepLinkRouter(
          initialLocation: '$_tenantBaseUrl/unknown/feature',
        ),
      );

      expect(router.state.uri.path, '/home');
      expect(find.text('HomeScreen'), findsOneWidget);
    });

    testWidgets('rejects spoofed tenant hosts and falls back to home', (
      tester,
    ) async {
      final router = await _pumpRouter(
        tester,
        router: _buildDeepLinkRouter(
          initialLocation:
              'https://$_tenantHost.evil.test/courses/8/contents/3899',
        ),
      );

      expect(router.state.uri.path, '/home');
      expect(find.text('HomeScreen'), findsOneWidget);
    });

    testWidgets(
      'unauthenticated protected link redirects to login and resumes after auth',
      (tester) async {
        final bootstrapState = StateProvider<BootstrapState>(
          (ref) => BootstrapState.unauthenticated,
        );
        final container = _buildContainer(
          instituteBaseUrl: _tenantBaseUrl,
          bootstrapState: bootstrapState,
        );
        addTearDown(container.dispose);

        final router = _buildDeepLinkRouter(
          initialLocation: '$_tenantBaseUrl/courses/8/contents/3899',
          redirect: (context, state) => AuthRoutes.redirect(context, state),
        );
        await _pumpRouter(tester, router: router, container: container);

        expect(router.state.uri.path, '/login');
        expect(find.text('LoginScreen'), findsOneWidget);
        final redirectTarget =
            router.state.uri.queryParameters['redirect'] ?? '';
        expect(redirectTarget, '/courses/8/contents/3899');

        container.read(bootstrapState.notifier).state =
            BootstrapState.authenticated;
        container.invalidate(bootstrapProvider);
        router.go(redirectTarget);
        await tester.pumpAndSettle();

        expect(router.state.uri.path, '/study/lesson/3899');
        expect(find.text('LessonScreen:3899'), findsOneWidget);
      },
    );

    testWidgets(
      'resolves platform link safely when router is outside ProviderScope',
      (tester) async {
        final router = _buildDeepLinkRouter(
          initialLocation: 'https://testpress.in/courses/8/contents/3899',
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();

        expect(router.state.uri.path, '/study/lesson/3899');
        expect(find.text('LessonScreen:3899'), findsOneWidget);
      },
    );
  });
}
