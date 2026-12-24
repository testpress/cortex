// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/profile.dart';
import 'package:testpress/navigation/app_router.dart';
import 'package:testpress/navigation/routes/auth_routes.dart';
import 'package:testpress/navigation/bootstrap_provider.dart';
import 'package:testpress/providers/initialization_provider.dart';
import 'package:testpress/screens/connection_error_screen.dart';

import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

// ---------------------------------------------------------------------------
// Minimal Auth mocks (same pattern as bootstrap_provider_test.dart)
// ---------------------------------------------------------------------------
class _AuthLoading extends Auth {
  @override
  FutureOr<bool> build() => Completer<bool>().future; // never resolves
}

class _AuthLoadingWithLogout extends Auth {
  _AuthLoadingWithLogout(this._onLogout);

  final Future<void> Function() _onLogout;

  @override
  FutureOr<bool> build() => Completer<bool>().future;

  @override
  Future<void> logout() => _onLogout();
}

class _FakePlatformWebViewController extends PlatformWebViewController {
  _FakePlatformWebViewController(super.params) : super.implementation();

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {}

  @override
  Future<void> setUserAgent(String? userAgent) async {}

  @override
  Future<String?> getUserAgent() async => 'MockUserAgent';

  @override
  Future<void> setOnConsoleMessage(
    void Function(JavaScriptConsoleMessage consoleMessage) onConsoleMessage,
  ) async {}

  @override
  Future<void> loadRequest(LoadRequestParams params) async {}
}

class _FakePlatformWebViewWidget extends PlatformWebViewWidget {
  _FakePlatformWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _FakePlatformNavigationDelegate extends PlatformNavigationDelegate {
  _FakePlatformNavigationDelegate(super.params) : super.implementation();

  @override
  Future<void> setOnProgress(void Function(int progress) onProgress) async {}

  @override
  Future<void> setOnPageStarted(
    void Function(String url) onPageStarted,
  ) async {}

  @override
  Future<void> setOnPageFinished(
    void Function(String url) onPageFinished,
  ) async {}

  @override
  Future<void> setOnWebResourceError(
    void Function(WebResourceError error) onWebResourceError,
  ) async {}

  @override
  Future<void> setOnNavigationRequest(
    FutureOr<NavigationDecision> Function(NavigationRequest request)
    onNavigationRequest,
  ) async {}

  @override
  Future<void> setOnUrlChange(
    void Function(UrlChange change) onUrlChange,
  ) async {}

  @override
  Future<void> setOnHttpAuthRequest(
    void Function(HttpAuthRequest request) onHttpAuthRequest,
  ) async {}

  @override
  Future<void> setOnHttpError(
    void Function(HttpResponseError error) onHttpError,
  ) async {}
}

class _FakeWebViewPlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return _FakePlatformWebViewController(params);
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) {
    return _FakePlatformNavigationDelegate(params);
  }

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    return _FakePlatformWebViewWidget(params);
  }
}

void main() {
  setUpAll(() {
    WebViewPlatform.instance = _FakeWebViewPlatform();
  });
  // -------------------------------------------------------------------------
  // buildPrimaryNavigationItems
  // -------------------------------------------------------------------------
  group('buildPrimaryNavigationItems', () {
    test('keeps Profile as the last destination', () {
      final defaultSettings = InstituteSettings.fromJson({
        'store_enabled': true,
      });
      final items = buildPrimaryNavigationItems(defaultSettings);

      expect(items.length, 4);
      expect(items.last.id, '/profile');
      expect(items.last.label, 'Profile');
      expect(items.last.icon, LucideIcons.user);
    });

    test(
      'adds Info as the fourth destination when enabled',
      () {
        final defaultSettings = InstituteSettings.fromJson({
          'store_enabled': true,
        });
        final items = buildPrimaryNavigationItems(defaultSettings);

        expect(items.length, 5);
        expect(items[3].id, '/info');
        expect(items[3].label, 'Info');
        expect(items[3].icon, LucideIcons.squarePlay);

        expect(items[4].id, '/profile');
        expect(items[4].label, 'Profile');
      },
      skip: !AppConfig.showInfoTab,
    );
  });

  // -------------------------------------------------------------------------
  // goRouterProvider — initialLocation driven by cachedAuthFlagProvider
  // -------------------------------------------------------------------------
  group('goRouterProvider initialLocation', () {
    test('is /home when cachedAuthFlagProvider is true', () {
      final container = ProviderContainer(
        overrides: [
          cachedAuthFlagProvider.overrideWithValue(true),
          authProvider.overrideWith(_AuthLoading.new),
          instituteSettingsProvider.overrideWith((ref) => null),
          settingsInitializationProvider.overrideWith(
            (ref) => Completer<void>().future,
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(goRouterProvider);
      expect(router.routeInformationProvider.value.uri.path, '/home');
    });

    test('is /home when cachedAuthFlagProvider is false (guest mode)', () {
      final container = ProviderContainer(
        overrides: [
          cachedAuthFlagProvider.overrideWithValue(false),
          authProvider.overrideWith(_AuthLoading.new),
          instituteSettingsProvider.overrideWith((ref) => null),
          settingsInitializationProvider.overrideWith(
            (ref) => Completer<void>().future,
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(goRouterProvider);
      expect(router.routeInformationProvider.value.uri.path, '/home');
    });

    test(
      'is /login when cachedAuthFlagProvider is false and allowGuestBrowsing is false',
      () {
        AppConfig.allowGuestBrowsingOverride = false;
        addTearDown(() => AppConfig.allowGuestBrowsingOverride = null);

        final container = ProviderContainer(
          overrides: [
            cachedAuthFlagProvider.overrideWithValue(false),
            authProvider.overrideWith(_AuthLoading.new),
            instituteSettingsProvider.overrideWith((ref) => null),
            settingsInitializationProvider.overrideWith(
              (ref) => Completer<void>().future,
            ),
          ],
        );
        addTearDown(container.dispose);

        final router = container.read(goRouterProvider);
        expect(router.routeInformationProvider.value.uri.path, '/login');
      },
    );

    test(
      'is /home when cachedAuthFlagProvider is true and allowGuestBrowsing is false',
      () {
        AppConfig.allowGuestBrowsingOverride = false;
        addTearDown(() => AppConfig.allowGuestBrowsingOverride = null);

        final container = ProviderContainer(
          overrides: [
            cachedAuthFlagProvider.overrideWithValue(true),
            authProvider.overrideWith(_AuthLoading.new),
            instituteSettingsProvider.overrideWith((ref) => null),
            settingsInitializationProvider.overrideWith(
              (ref) => Completer<void>().future,
            ),
          ],
        );
        addTearDown(container.dispose);

        final router = container.read(goRouterProvider);
        expect(router.routeInformationProvider.value.uri.path, '/home');
      },
    );
  });

  // -------------------------------------------------------------------------
  // AuthRoutes.redirect — loading gate respects cachedAuthFlagProvider
  // -------------------------------------------------------------------------
  group('AuthRoutes.redirect loading gate', () {
    test('does NOT redirect /home → /onboarding when bootstrapState=loading '
        'and cachedAuthFlagProvider=true', () async {
      final container = ProviderContainer(
        overrides: [
          cachedAuthFlagProvider.overrideWithValue(true),
          authProvider.overrideWith(_AuthLoading.new),
          instituteSettingsProvider.overrideWith((ref) => null),
          settingsInitializationProvider.overrideWith(
            (ref) => Completer<void>().future,
          ),
        ],
      );
      addTearDown(container.dispose);

      // bootstrapState must be loading (auth never resolves in this test)
      final bootstrap = container.read(bootstrapProvider);
      expect(bootstrap, BootstrapState.loading);

      // With cachedAuthFlagProvider=true the router starts at /home.
      // Verify the router is indeed at /home rather than having been
      // bounced back to /onboarding by the loading gate.
      final router = container.read(goRouterProvider);
      expect(router.routeInformationProvider.value.uri.path, '/home');
    });

    test('keeps guest users on /home when bootstrapState=loading '
        'and cachedAuthFlagProvider=false', () {
      final container = ProviderContainer(
        overrides: [
          cachedAuthFlagProvider.overrideWithValue(false),
          authProvider.overrideWith(_AuthLoading.new),
          instituteSettingsProvider.overrideWith((ref) => null),
          settingsInitializationProvider.overrideWith(
            (ref) => Completer<void>().future,
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(goRouterProvider);
      expect(router.routeInformationProvider.value.uri.path, '/home');
    });

    testWidgets(
      'redirects to /connection-error and displays ConnectionErrorScreen when bootstrapState=error',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            cachedAuthFlagProvider.overrideWithValue(false),
            settingsInitializationProvider.overrideWith(
              (ref) => Future.error(Exception('Connection error')),
            ),
            instituteSettingsProvider.overrideWith((ref) => null),
            authProvider.overrideWith(_AuthLoading.new),
          ],
        );
        addTearDown(container.dispose);

        try {
          await container.read(settingsInitializationProvider.future);
        } catch (_) {}

        final bootstrap = container.read(bootstrapProvider);
        expect(bootstrap, BootstrapState.error);

        final router = container.read(goRouterProvider);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: DesignProvider(
              config: DesignConfig.light(),
              child: MaterialApp.router(
                routerConfig: router,
                localizationsDelegates: LocalizationProvider.delegates,
                supportedLocales: LocalizationProvider.supportedLocales,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ConnectionErrorScreen), findsOneWidget);
      },
    );

    testWidgets(
      'remains on /connection-error during retry while bootstrapState is loading',
      (tester) async {
        var completer = Completer<void>();
        final container = ProviderContainer(
          overrides: [
            cachedAuthFlagProvider.overrideWithValue(false),
            settingsInitializationProvider.overrideWith(
              (ref) => completer.future,
            ),
            instituteSettingsProvider.overrideWith((ref) => null),
            authProvider.overrideWith(_AuthLoading.new),
          ],
        );
        addTearDown(container.dispose);

        // 1. Trigger initial error
        completer.completeError(Exception('Initial failure'));
        try {
          await container.read(settingsInitializationProvider.future);
        } catch (_) {}

        expect(container.read(bootstrapProvider), BootstrapState.error);

        final router = container.read(goRouterProvider);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: DesignProvider(
              config: DesignConfig.light(),
              child: MaterialApp.router(
                routerConfig: router,
                localizationsDelegates: LocalizationProvider.delegates,
                supportedLocales: LocalizationProvider.supportedLocales,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ConnectionErrorScreen), findsOneWidget);
        expect(
          router.routeInformationProvider.value.uri.path,
          '/connection-error',
        );

        // 2. Simulate user tapping retry (invalidating provider -> switches to loading)
        completer = Completer<void>();
        container.invalidate(settingsInitializationProvider);

        expect(container.read(bootstrapProvider), BootstrapState.loading);
        router.refresh();
        await tester.pump();

        // 3. Must still be on /connection-error and NOT bounced to /onboarding
        expect(
          router.routeInformationProvider.value.uri.path,
          '/connection-error',
        );
        expect(find.byType(ConnectionErrorScreen), findsOneWidget);
      },
    );

    testWidgets(
      'navigates to /enforce-student-data when bootstrapState is enforceStudentData',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            cachedAuthFlagProvider.overrideWithValue(true),
            bootstrapProvider.overrideWithValue(
              BootstrapState.enforceStudentData,
            ),
          ],
        );
        addTearDown(container.dispose);

        final router = container.read(goRouterProvider);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: DesignProvider(
              config: DesignConfig.light(),
              child: MaterialApp.router(
                routerConfig: router,
                localizationsDelegates: LocalizationProvider.delegates,
                supportedLocales: LocalizationProvider.supportedLocales,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(
          router.routeInformationProvider.value.uri.path,
          '/enforce-student-data',
        );
      },
    );
  });

  // -------------------------------------------------------------------------
  // Named Route resolution
  // -------------------------------------------------------------------------
  group('Study named routes', () {
    test('resolves assessment-detail route correctly', () {
      final container = ProviderContainer(
        overrides: [
          cachedAuthFlagProvider.overrideWithValue(true),
          authProvider.overrideWith(_AuthLoading.new),
          dataSourceProvider.overrideWithValue(MockDataSource()),
          settingsInitializationProvider.overrideWith(
            (ref) => Completer<void>().future,
          ),
          instituteSettingsProvider.overrideWith((ref) => null),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(goRouterProvider);
      final location = router.namedLocation(
        AppRouteNames.assessmentDetail,
        pathParameters: {'id': '123'},
      );
      expect(location, '/study/assessment/123');
    });
  });

  group('NavTab.active AI tab visibility', () {
    test(
      'includes NavTab.ai when enableAiChatbot is true in InstituteSettings',
      () {
        final settings = InstituteSettings.fromJson({
          'domain_url': 'https://test.com',
          'enable_ai_chatbot': true,
        });
        final active = NavTab.active(settings);
        expect(active.contains(NavTab.ai), isTrue);
      },
    );

    test(
      'excludes NavTab.ai when enableAiChatbot is false or settings is null',
      () {
        expect(NavTab.active(null).contains(NavTab.ai), isFalse);

        final settings = InstituteSettings.fromJson({
          'domain_url': 'https://test.com',
          'enable_ai_chatbot': false,
        });
        expect(NavTab.active(settings).contains(NavTab.ai), isFalse);
      },
    );
  });

  group('Shell back navigation', () {
    Future<({ProviderContainer container, GoRouter router})> pumpShellApp(
      WidgetTester tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          cachedAuthFlagProvider.overrideWithValue(true),
          authProvider.overrideWith(_AuthLoading.new),
          dataSourceProvider.overrideWithValue(MockDataSource()),
          settingsInitializationProvider.overrideWith(
            (ref) => Completer<void>().future,
          ),
          instituteSettingsProvider.overrideWith(
            (ref) => InstituteSettings.fromJson({
              'domain_url': 'https://test.com',
              'store_enabled': true,
            }),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(goRouterProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: DesignProvider(
            config: DesignConfig.defaults(),
            child: LocalizationProvider(
              child: Builder(
                builder: (context) => MaterialApp.router(
                  locale: LocalizationProvider.of(context).locale,
                  localizationsDelegates: LocalizationProvider.delegates,
                  supportedLocales: LocalizationProvider.supportedLocales,
                  routerConfig: router,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return (container: container, router: router);
    }

    testWidgets('back on a non-home tab switches to Home', (tester) async {
      final app = await pumpShellApp(tester);
      app.router.go('/store');
      await tester.pump();

      expect(app.router.routeInformationProvider.value.uri.path, '/store');
      final popScope = tester.widget<PopScope>(
        find
            .ancestor(
              of: find.byType(AppShell),
              matching: find.byWidgetPredicate((w) => w is PopScope),
            )
            .first,
      );
      expect(popScope.canPop, isFalse);

      await tester.binding.handlePopRoute();
      await tester.pump();

      expect(app.router.routeInformationProvider.value.uri.path, '/home');
    });

    testWidgets('back on Home allows system exit when logout sheet is closed', (
      tester,
    ) async {
      final app = await pumpShellApp(tester);
      expect(app.router.routeInformationProvider.value.uri.path, '/home');

      final popScope = tester.widget<PopScope>(
        find
            .ancestor(
              of: find.byType(AppShell),
              matching: find.byWidgetPredicate((w) => w is PopScope),
            )
            .first,
      );
      expect(popScope.canPop, isTrue);
    });

    testWidgets('back with the logout sheet open closes the sheet', (
      tester,
    ) async {
      final app = await pumpShellApp(tester);
      app.container.read(isLogoutSheetOpenProvider.notifier).state = true;
      await tester.pump();

      final popScope = tester.widget<PopScope>(
        find
            .ancestor(
              of: find.byType(AppShell),
              matching: find.byWidgetPredicate((w) => w is PopScope),
            )
            .first,
      );
      expect(popScope.canPop, isFalse);

      await tester.binding.handlePopRoute();
      await tester.pump();

      expect(app.container.read(isLogoutSheetOpenProvider), isFalse);
      expect(app.router.routeInformationProvider.value.uri.path, '/home');
    });
  });

  group('Guest browsing routes', () {
    test('allows guest-browsable paths and restricts protected paths', () {
      expect(AuthRoutes.isGuestBrowsablePath('/home'), isTrue);
      expect(AuthRoutes.isGuestBrowsablePath('/home/posts'), isTrue);
      expect(
        AuthRoutes.isGuestBrowsablePath('/home/posts/sample-announcement'),
        isTrue,
      );
      expect(
        AuthRoutes.isGuestBrowsablePath(
          '/home/posts/sample-announcement/extra',
        ),
        isFalse,
      );
      expect(AuthRoutes.isGuestBrowsablePath('/store'), isTrue);
      expect(
        AuthRoutes.isGuestBrowsablePath('/store/product/sample-bundle'),
        isTrue,
      );
      expect(AuthRoutes.isGuestBrowsablePath('/store/product/'), isFalse);
      expect(
        AuthRoutes.isGuestBrowsablePath('/store/product/x/child'),
        isFalse,
      );
      expect(AuthRoutes.isGuestBrowsablePath('/info'), isTrue);
      expect(AuthRoutes.isGuestBrowsablePath('/study'), isFalse);
      expect(AuthRoutes.isGuestBrowsablePath('/exams'), isFalse);
      expect(AuthRoutes.isGuestBrowsablePath('/profile'), isFalse);
      expect(AuthRoutes.isGuestBrowsablePath('/bookmarks'), isFalse);
    });

    test('returns false for all paths when allowGuestBrowsing is false', () {
      AppConfig.allowGuestBrowsingOverride = false;
      addTearDown(() => AppConfig.allowGuestBrowsingOverride = null);

      expect(AuthRoutes.isGuestBrowsablePath('/home'), isFalse);
      expect(AuthRoutes.isGuestBrowsablePath('/home/posts'), isFalse);
      expect(
        AuthRoutes.isGuestBrowsablePath('/home/posts/sample-announcement'),
        isFalse,
      );
      expect(AuthRoutes.isGuestBrowsablePath('/store'), isFalse);
      expect(
        AuthRoutes.isGuestBrowsablePath('/store/product/sample-bundle'),
        isFalse,
      );
      expect(AuthRoutes.isGuestBrowsablePath('/info'), isFalse);
    });
  });

  group('Post-logout navigation', () {
    Future<void> pumpRouteTransition(WidgetTester tester) async {
      // Allow GoRouter's async route parsing/rebuild and the 250ms slide transition
      // to complete without pumpAndSettle hanging on Skeletonizer shimmer on /home.
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<
      ({
        ProviderContainer container,
        GoRouter router,
        StateProvider<BootstrapState> bootstrapStateProvider,
      })
    >
    pumpAuthNavigationRouter(
      WidgetTester tester, {
      required BootstrapState initialBootstrapState,
      required bool cachedAuthFlag,
      Future<void> Function(
        ProviderContainer container,
        StateProvider<BootstrapState> bootstrapStateProvider,
      )?
      onLogout,
    }) async {
      final bootstrapStateProvider = StateProvider<BootstrapState>(
        (ref) => initialBootstrapState,
      );
      late final ProviderContainer container;
      container = ProviderContainer(
        overrides: [
          cachedAuthFlagProvider.overrideWithValue(cachedAuthFlag),
          authProvider.overrideWith(
            onLogout == null
                ? _AuthLoading.new
                : () => _AuthLoadingWithLogout(
                    () => onLogout(container, bootstrapStateProvider),
                  ),
          ),
          dataSourceProvider.overrideWithValue(MockDataSource()),
          settingsInitializationProvider.overrideWith(
            (ref) => Completer<void>().future,
          ),
          instituteSettingsProvider.overrideWith(
            (ref) => InstituteSettings.fromJson({
              'domain_url': 'https://test.com',
              'store_enabled': true,
            }),
          ),
          bootstrapProvider.overrideWith(
            (ref) => ref.watch(bootstrapStateProvider),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(goRouterProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: DesignProvider(
            config: DesignConfig.defaults(),
            child: LocalizationProvider(
              child: Builder(
                builder: (context) => MaterialApp.router(
                  locale: LocalizationProvider.of(context).locale,
                  localizationsDelegates: LocalizationProvider.delegates,
                  supportedLocales: LocalizationProvider.supportedLocales,
                  routerConfig: router,
                ),
              ),
            ),
          ),
        ),
      );
      await pumpRouteTransition(tester);

      return (
        container: container,
        router: router,
        bootstrapStateProvider: bootstrapStateProvider,
      );
    }

    testWidgets(
      'redirects authenticated user on /home to /login when logged out',
      (tester) async {
        final app = await pumpAuthNavigationRouter(
          tester,
          initialBootstrapState: BootstrapState.authenticated,
          cachedAuthFlag: true,
        );

        expect(app.router.routeInformationProvider.value.uri.path, '/home');

        app.container.read(app.bootstrapStateProvider.notifier).state =
            BootstrapState.unauthenticated;
        await pumpRouteTransition(tester);

        expect(app.router.routeInformationProvider.value.uri.path, '/login');
        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );

    testWidgets(
      'redirects authenticated user on /profile to /login without redirect query param when logged out',
      (tester) async {
        final app = await pumpAuthNavigationRouter(
          tester,
          initialBootstrapState: BootstrapState.authenticated,
          cachedAuthFlag: true,
        );

        app.router.go('/profile');
        await pumpRouteTransition(tester);
        expect(app.router.routeInformationProvider.value.uri.path, '/profile');

        app.container.read(app.bootstrapStateProvider.notifier).state =
            BootstrapState.unauthenticated;
        await pumpRouteTransition(tester);

        expect(
          app.router.routeInformationProvider.value.uri.toString(),
          '/login',
        );
        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );

    testWidgets(
      'redirects to /login when leaving enforceStudentData for unauthenticated without isLoggingOutProvider',
      (tester) async {
        final app = await pumpAuthNavigationRouter(
          tester,
          initialBootstrapState: BootstrapState.enforceStudentData,
          cachedAuthFlag: true,
        );

        expect(
          app.router.routeInformationProvider.value.uri.path,
          '/enforce-student-data',
        );
        expect(app.container.read(isLoggingOutProvider), isFalse);

        app.container.read(app.bootstrapStateProvider.notifier).state =
            BootstrapState.unauthenticated;
        await pumpRouteTransition(tester);

        expect(app.router.routeInformationProvider.value.uri.path, '/login');
        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );

    testWidgets(
      'redirects to /login when leaving parallelLoginRequired for unauthenticated without isLoggingOutProvider',
      (tester) async {
        final app = await pumpAuthNavigationRouter(
          tester,
          initialBootstrapState: BootstrapState.parallelLoginRequired,
          cachedAuthFlag: true,
        );

        expect(
          app.router.routeInformationProvider.value.uri.path,
          '/login-activity',
        );
        expect(app.container.read(isLoggingOutProvider), isFalse);

        app.container.read(app.bootstrapStateProvider.notifier).state =
            BootstrapState.unauthenticated;
        await pumpRouteTransition(tester);

        expect(app.router.routeInformationProvider.value.uri.path, '/login');
        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );

    testWidgets(
      'redirects to /login when confirming LogoutConfirmationSheet while bootstrapState is loading',
      (tester) async {
        final app = await pumpAuthNavigationRouter(
          tester,
          initialBootstrapState: BootstrapState.loading,
          cachedAuthFlag: true,
          onLogout: (container, bootstrapStateProvider) async {
            container.read(bootstrapStateProvider.notifier).state =
                BootstrapState.unauthenticated;
          },
        );

        expect(app.router.routeInformationProvider.value.uri.path, '/home');

        app.container.read(isLogoutSheetOpenProvider.notifier).state = true;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        await tester.tap(
          find
              .descendant(
                of: find.byType(LogoutConfirmationSheet),
                matching: find.byType(AppButton),
              )
              .first,
        );
        await pumpRouteTransition(tester);

        expect(app.router.routeInformationProvider.value.uri.path, '/login');
        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );

    testWidgets(
      'redirects cleanly to /login even if shell tears down while LogoutConfirmationSheet awaits logout',
      (tester) async {
        final logoutCompleter = Completer<void>();
        final app = await pumpAuthNavigationRouter(
          tester,
          initialBootstrapState: BootstrapState.loading,
          cachedAuthFlag: true,
          onLogout: (container, bootstrapStateProvider) async {
            // Flip bootstrap before logout finishes: on /profile, router.refresh()
            // redirects to /login?redirect=%2Fprofile and unmounts _AppShellBuilder.
            container.read(bootstrapStateProvider.notifier).state =
                BootstrapState.unauthenticated;
            await logoutCompleter.future;
          },
        );

        app.router.go('/profile');
        await pumpRouteTransition(tester);
        expect(app.router.routeInformationProvider.value.uri.path, '/profile');

        app.container.read(isLogoutSheetOpenProvider.notifier).state = true;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        await tester.tap(
          find
              .descendant(
                of: find.byType(LogoutConfirmationSheet),
                matching: find.byType(AppButton),
              )
              .first,
        );
        await pumpRouteTransition(tester);

        expect(
          app.router.routeInformationProvider.value.uri.toString(),
          '/login?redirect=%2Fprofile',
        );
        expect(find.byType(LogoutConfirmationSheet), findsNothing);

        logoutCompleter.complete();
        await pumpRouteTransition(tester);

        expect(
          app.router.routeInformationProvider.value.uri.toString(),
          '/login',
        );
        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );

    testWidgets(
      'keeps guest user on /home on cold launch (loading -> unauthenticated without logout)',
      (tester) async {
        final app = await pumpAuthNavigationRouter(
          tester,
          initialBootstrapState: BootstrapState.loading,
          cachedAuthFlag: false,
        );

        expect(app.router.routeInformationProvider.value.uri.path, '/home');

        app.container.read(app.bootstrapStateProvider.notifier).state =
            BootstrapState.unauthenticated;
        await pumpRouteTransition(tester);

        expect(app.router.routeInformationProvider.value.uri.path, '/home');
      },
    );

    testWidgets(
      'launches and stays on /login when unauthenticated and allowGuestBrowsing is false',
      (tester) async {
        AppConfig.allowGuestBrowsingOverride = false;
        addTearDown(() => AppConfig.allowGuestBrowsingOverride = null);

        final app = await pumpAuthNavigationRouter(
          tester,
          initialBootstrapState: BootstrapState.loading,
          cachedAuthFlag: false,
        );

        expect(app.router.routeInformationProvider.value.uri.path, '/login');
        expect(find.byType(LoginScreen), findsOneWidget);

        app.container.read(app.bootstrapStateProvider.notifier).state =
            BootstrapState.unauthenticated;
        await pumpRouteTransition(tester);

        expect(app.router.routeInformationProvider.value.uri.path, '/login');
        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );
  });
}
