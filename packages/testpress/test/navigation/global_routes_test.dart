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

  @override
  Future<ProductDto> getProduct(String slug) => completer.future;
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
      'renders ProductDetailScreen immediately when product is cached even without extra',
      (tester) async {
        final dataSource = _DelayedMockDataSource();

        // Populate cache via an initial successful fetch.
        final seedSource = MockDataSource();
        final seededRepo = StoreRepository(
          source: seedSource,
          sentryService: _FakeSentryService(),
        );
        await seededRepo.fetchProductDetail('course-c');

        // Keep productDetailProvider pending to verify cached data renders immediately.
        final rootNavigatorKey = GlobalKey<NavigatorState>();
        final router = GoRouter(
          navigatorKey: rootNavigatorKey,
          initialLocation: '/store/product/course-c',
          routes: GlobalRoutes.storeRoutes(rootNavigatorKey),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              storeRepositoryProvider.overrideWithValue(seededRepo),
              productDetailProvider(
                'course-c',
              ).overrideWith((ref) => dataSource.completer.future),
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
        await tester.pump();

        expect(find.byType(ProductDetailScreen), findsOneWidget);
        expect(find.byType(AppLoadingIndicator), findsNothing);
      },
    );
  });
}
