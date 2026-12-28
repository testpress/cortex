import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testpress/navigation/routes/exams_routes.dart';
import 'package:testpress/navigation/routes/global_routes.dart';

void main() {
  tearDown(() {
    AppConfig.enableLiveClassesOverride = null;
    AppConfig.enableOfflineExamsOverride = null;
  });

  Widget buildRouterApp({required GoRouter router}) {
    return ProviderScope(
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              final locale = LocalizationProvider.of(context).locale;
              return WidgetsApp.router(
                color: const Color(0xFF000000),
                routerConfig: router,
                locale: locale,
                localizationsDelegates: LocalizationProvider.delegates,
              );
            },
          ),
        ),
      ),
    );
  }

  group('Feature flag route redirects', () {
    testWidgets('/live-classes redirects to /home when disabled', (
      tester,
    ) async {
      AppConfig.enableLiveClassesOverride = false;
      final rootNavigatorKey = GlobalKey<NavigatorState>();
      final router = GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: '/live-classes',
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const Text('HOME_SCREEN'),
          ),
          ...GlobalRoutes.immersiveRoutes(rootNavigatorKey),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(buildRouterApp(router: router));
      await tester.pumpAndSettle();

      expect(find.text('HOME_SCREEN'), findsOneWidget);
    });

    testWidgets('/live-classes/:id redirects to /home when disabled', (
      tester,
    ) async {
      AppConfig.enableLiveClassesOverride = false;
      final rootNavigatorKey = GlobalKey<NavigatorState>();
      final router = GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: '/live-classes/123',
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const Text('HOME_SCREEN'),
          ),
          ...GlobalRoutes.immersiveRoutes(rootNavigatorKey),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(buildRouterApp(router: router));
      await tester.pumpAndSettle();

      expect(find.text('HOME_SCREEN'), findsOneWidget);
    });

    testWidgets('/exams/offline redirects to /exams when disabled', (
      tester,
    ) async {
      AppConfig.enableOfflineExamsOverride = false;
      final rootNavigatorKey = GlobalKey<NavigatorState>();
      final router = GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: '/exams/offline',
        routes: [...ExamsRoutes.routes(rootNavigatorKey)],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(buildRouterApp(router: router));
      await tester.pump();
      await tester.pump();

      expect(router.routeInformationProvider.value.uri.path, '/exams');
    });
  });
}
