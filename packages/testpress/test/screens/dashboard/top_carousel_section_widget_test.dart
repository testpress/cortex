import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import 'package:courses/repositories/store_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:testpress/navigation/app_router.dart';
import 'package:testpress/screens/dashboard/widgets/dashboard_card_snow.dart';
import 'package:testpress/screens/dashboard/widgets/top_carousel_section_widget.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _MockUrlLauncherPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform {
  bool launchUrlResult = true;
  String? launchedUrl;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launchedUrl = url;
    return launchUrlResult;
  }
}

class _FakeStoreRepository extends Fake implements StoreRepository {
  _FakeStoreRepository(this.product);

  final ProductDto product;
  int fetchCount = 0;

  @override
  Future<ProductDto> fetchProductDetail(
    String slug, {
    bool forceRefresh = false,
  }) async {
    fetchCount++;
    return product;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GoRouter fakeRouter;
  late _MockUrlLauncherPlatform mockUrlLauncher;

  setUp(() {
    mockUrlLauncher = _MockUrlLauncherPlatform();
    UrlLauncherPlatform.instance = mockUrlLauncher;
    fakeRouter = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
        GoRoute(
          path: '/study',
          builder: (_, _) => const SizedBox(),
          routes: [
            GoRoute(
              path: 'course/:id/chapters',
              builder: (_, state) =>
                  Text('Course ${state.pathParameters['id']}'),
            ),
          ],
        ),
        GoRoute(path: '/store', builder: (_, _) => const SizedBox()),
      ],
    );
  });

  Widget buildSubject(
    List<DashboardBannerDto> banners, {
    bool isIos = false,
    bool appleIapEnabled = false,
    bool showChristmasSnow = false,
    StoreRepository? storeRepository,
  }) {
    fakeRouter = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => Scaffold(
            body: TopCarouselSectionWidget(
              showChristmasSnow: showChristmasSnow,
            ),
          ),
        ),
        GoRoute(
          path: '/study',
          builder: (_, _) => const SizedBox(),
          routes: [
            GoRoute(
              path: 'course/:id/chapters',
              builder: (_, state) =>
                  Text('Course ${state.pathParameters['id']}'),
            ),
          ],
        ),
        GoRoute(path: '/store', builder: (_, _) => const SizedBox()),
        GoRoute(
          path: '/store/product/:slug',
          builder: (_, state) =>
              Text('Product ${state.pathParameters['slug']}'),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        goRouterProvider.overrideWithValue(fakeRouter),
        isAppleIapPlatformProvider.overrideWithValue(isIos),
        if (storeRepository != null)
          storeRepositoryProvider.overrideWithValue(storeRepository),
        instituteSettingsProvider.overrideWith(
          (ref) => InstituteSettings.fromJson({
            'domain_url': 'https://staging.testpress.in',
            'store_enabled': true,
            'apple_iap_enabled': appleIapEnabled,
          }),
        ),
        heroBannersProvider.overrideWith((ref) => Stream.value(banners)),
        isDashboardInitialLoadingProvider.overrideWith((ref) => false),
      ],
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              final locale = LocalizationProvider.of(context).locale;
              return MaterialApp.router(
                locale: locale,
                localizationsDelegates: LocalizationProvider.delegates,
                routerConfig: fakeRouter,
              );
            },
          ),
        ),
      ),
    );
  }

  testWidgets(
    'navigates internally when tapping a banner with an internal route',
    (tester) async {
      await tester.pumpWidget(
        buildSubject(const [
          DashboardBannerDto(
            id: '1',
            imageUrl: '',
            title: 'Course Banner',
            link: 'https://staging.testpress.in/courses/15',
          ),
        ], showChristmasSnow: true),
      );
      await tester.pumpAndSettle();

      final cap = find.descendant(
        of: find.byType(ChristmasCardSnow),
        matching: find.byType(CustomPaint),
      );
      final snowBounds = tester.getRect(cap);
      final bannerBounds = tester.getRect(find.byType(PageView));
      expect(snowBounds.left, bannerBounds.left);
      expect(snowBounds.top + ChristmasCardSnow.topOverhang, bannerBounds.top);
      expect(snowBounds.width, bannerBounds.width);
      await tester.tapAt(snowBounds.center);
      await tester.pumpAndSettle();

      expect(find.text('Course 15'), findsOneWidget);
      expect(mockUrlLauncher.launchedUrl, isNull);
    },
  );

  testWidgets('switches tab when tapping a banner targeting a NavTab route', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(const [
        DashboardBannerDto(
          id: '2',
          imageUrl: '',
          title: 'Store Banner',
          link: '/products',
        ),
      ]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Store Banner'));
    await tester.pumpAndSettle();

    expect(fakeRouter.routerDelegate.currentConfiguration.uri.path, '/store');
    expect(mockUrlLauncher.launchedUrl, isNull);
  });

  testWidgets(
    'launches external browser when tapping a banner with external URL',
    (tester) async {
      await tester.pumpWidget(
        buildSubject(const [
          DashboardBannerDto(
            id: '3',
            imageUrl: '',
            title: 'External Banner',
            link: 'https://example.com/promo',
          ),
        ]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('External Banner'));
      await tester.pumpAndSettle();

      expect(mockUrlLauncher.launchedUrl, 'https://example.com/promo');
      expect(fakeRouter.routerDelegate.currentConfiguration.uri.path, '/home');
    },
  );

  testWidgets('does nothing when tapping a banner with null or # link', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(const [
        DashboardBannerDto(
          id: '4',
          imageUrl: '',
          title: 'Static Banner',
          link: null,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Static Banner'));
    await tester.pumpAndSettle();

    expect(mockUrlLauncher.launchedUrl, isNull);
    expect(fakeRouter.routerDelegate.currentConfiguration.uri.path, '/home');
  });

  testWidgets(
    'does not redirect when tapping a non-IAP product banner on iOS with Apple IAP enabled',
    (tester) async {
      final fakeRepo = _FakeStoreRepository(
        const ProductDto(
          id: 1,
          title: 'Web Only Product',
          slug: 'upsc-2026',
          price: '999.00',
          courses: [],
          appleIapEnabled: false,
        ),
      );
      await tester.pumpWidget(
        buildSubject(
          const [
            DashboardBannerDto(
              id: '5',
              imageUrl: '',
              title: 'Web Product Banner',
              link: 'https://staging.testpress.in/products/upsc-2026',
            ),
          ],
          isIos: true,
          appleIapEnabled: true,
          storeRepository: fakeRepo,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Web Product Banner'));
      await tester.pumpAndSettle();

      expect(fakeRepo.fetchCount, 1);
      expect(fakeRouter.routerDelegate.currentConfiguration.uri.path, '/home');
    },
  );

  testWidgets(
    'navigates to product detail when tapping an IAP-enabled product banner on iOS',
    (tester) async {
      final fakeRepo = _FakeStoreRepository(
        const ProductDto(
          id: 2,
          title: 'IAP Product',
          slug: 'upsc-2026',
          price: '999.00',
          courses: [],
          appleIapEnabled: true,
        ),
      );
      await tester.pumpWidget(
        buildSubject(
          const [
            DashboardBannerDto(
              id: '6',
              imageUrl: '',
              title: 'IAP Product Banner',
              link: 'https://staging.testpress.in/products/upsc-2026',
            ),
          ],
          isIos: true,
          appleIapEnabled: true,
          storeRepository: fakeRepo,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('IAP Product Banner'));
      await tester.pumpAndSettle();

      expect(fakeRepo.fetchCount, 1);
      expect(find.text('Product upsc-2026'), findsOneWidget);
    },
  );

  testWidgets(
    'navigates to product detail on non-iOS without pre-fetching product detail',
    (tester) async {
      final fakeRepo = _FakeStoreRepository(
        const ProductDto(
          id: 3,
          title: 'Product',
          slug: 'upsc-2026',
          price: '999.00',
          courses: [],
          appleIapEnabled: false,
        ),
      );
      await tester.pumpWidget(
        buildSubject(
          const [
            DashboardBannerDto(
              id: '7',
              imageUrl: '',
              title: 'Product Banner',
              link: 'https://staging.testpress.in/products/upsc-2026',
            ),
          ],
          isIos: false,
          appleIapEnabled: true,
          storeRepository: fakeRepo,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Product Banner'));
      await tester.pumpAndSettle();

      expect(fakeRepo.fetchCount, 0);
      expect(find.text('Product upsc-2026'), findsOneWidget);
    },
  );
}
