import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import 'package:courses/repositories/store_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testpress/navigation/routes/global_routes.dart';

class _FakeSentryService extends SentryService {
  @override
  Future<void> captureException(
    dynamic exception, {
    Map<String, dynamic>? contexts,
    AppErrorLevel? level,
    dynamic stackTrace,
    Map<String, String>? tags,
    bool bypassFilter = false,
  }) async {}
}

class _DelayedMockDataSource extends MockDataSource {
  final Completer<ProductDto> completer = Completer<ProductDto>();
  int getProductCallCount = 0;

  @override
  Future<ProductDto> getProduct(String slug) {
    getProductCallCount++;
    return completer.future;
  }
}

class _SeededThenDelayedDataSource extends MockDataSource {
  final Completer<ProductDto> completer = Completer<ProductDto>();
  int getProductCallCount = 0;

  @override
  Future<ProductDto> getProduct(String slug) {
    getProductCallCount++;
    if (getProductCallCount == 1) {
      return super.getProduct(slug);
    }
    return completer.future;
  }
}

void main() {
  setUpAll(() async {
    await LocalizationProvider.initializeDateFormatting();
  });

  Widget buildTestApp({
    required GoRouter router,
    required StoreRepository repository,
  }) {
    return ProviderScope(
      overrides: [storeRepositoryProvider.overrideWithValue(repository)],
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

  group('GlobalRoutes /store/product/:slug caching', () {
    testWidgets(
      'shows loading indicator when product is not cached and no extra is passed',
      (tester) async {
        final dataSource = _DelayedMockDataSource();
        final repository = StoreRepository(
          source: dataSource,
          sentryService: _FakeSentryService(),
        );
        final rootNavigatorKey = GlobalKey<NavigatorState>();
        final router = GoRouter(
          navigatorKey: rootNavigatorKey,
          initialLocation: '/store/product/course-c',
          routes: GlobalRoutes.storeRoutes(rootNavigatorKey),
        );

        await tester.pumpWidget(
          buildTestApp(router: router, repository: repository),
        );
        await tester.pump();

        expect(find.byType(AppLoadingIndicator), findsOneWidget);
        expect(find.byType(ProductDetailScreen), findsNothing);
      },
    );

    testWidgets(
      'renders ProductDetailScreen immediately when product is cached and triggers background fetch',
      (tester) async {
        final trackingSource = _SeededThenDelayedDataSource();
        final repository = StoreRepository(
          source: trackingSource,
          sentryService: _FakeSentryService(),
        );
        await repository.fetchProductDetail('course-c');
        expect(trackingSource.getProductCallCount, 1);

        final rootNavigatorKey = GlobalKey<NavigatorState>();
        final router = GoRouter(
          navigatorKey: rootNavigatorKey,
          initialLocation: '/store/product/course-c',
          routes: GlobalRoutes.storeRoutes(rootNavigatorKey),
        );

        await tester.pumpWidget(
          buildTestApp(router: router, repository: repository),
        );
        await tester.pump();

        expect(find.byType(ProductDetailScreen), findsOneWidget);
        expect(find.byType(AppLoadingIndicator), findsNothing);
        expect(trackingSource.getProductCallCount, 2);
      },
    );
  });

  group('GlobalRoutes /brilliant-pala/announcements gate', () {
    tearDown(() {
      AppConfig.isBrilliantPalaOverride = null;
      AppConfig.brilliantPalaApiKeyOverride = null;
    });

    testWidgets('redirects to /home when disabled', (tester) async {
      AppConfig.isBrilliantPalaOverride = false;
      AppConfig.brilliantPalaApiKeyOverride = 'test-key';
      final rootNavigatorKey = GlobalKey<NavigatorState>();
      final router = GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: '/brilliant-pala/announcements',
        routes: [
          GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
          ...GlobalRoutes.immersiveRoutes(rootNavigatorKey),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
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
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AnnouncementsScreen), findsNothing);
      expect(router.routeInformationProvider.value.uri.path, '/home');
    });

    testWidgets('redirects to /home when Brilliant Pala API key is missing', (
      tester,
    ) async {
      AppConfig.isBrilliantPalaOverride = true;
      AppConfig.brilliantPalaApiKeyOverride = '';
      final rootNavigatorKey = GlobalKey<NavigatorState>();
      final router = GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: '/brilliant-pala/announcements',
        routes: [
          GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
          ...GlobalRoutes.immersiveRoutes(rootNavigatorKey),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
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
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AnnouncementsScreen), findsNothing);
      expect(router.routeInformationProvider.value.uri.path, '/home');
    });

    testWidgets('renders AnnouncementsScreen when enabled', (tester) async {
      AppConfig.isBrilliantPalaOverride = true;
      AppConfig.brilliantPalaApiKeyOverride = 'test-key';
      final rootNavigatorKey = GlobalKey<NavigatorState>();
      final router = GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: '/brilliant-pala/announcements',
        routes: [
          GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
          ...GlobalRoutes.immersiveRoutes(rootNavigatorKey),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bPElearnAnnouncementsProvider(
              page: 1,
              length: 10,
              days: 90,
            ).overrideWith((ref) async => const AnnouncementPage()),
          ],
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
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AnnouncementsScreen), findsOneWidget);
    });
  });
}
