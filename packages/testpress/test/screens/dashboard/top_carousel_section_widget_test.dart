import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:testpress/navigation/app_router.dart';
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

  Widget buildSubject(List<DashboardBannerDto> banners) {
    fakeRouter = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: TopCarouselSectionWidget()),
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
      ],
    );

    return ProviderScope(
      overrides: [
        goRouterProvider.overrideWithValue(fakeRouter),
        instituteSettingsProvider.overrideWith(
          (ref) => InstituteSettings.fromJson(const {
            'domain_url': 'https://staging.testpress.in',
            'store_enabled': true,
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
        ]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Course Banner'));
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
}
