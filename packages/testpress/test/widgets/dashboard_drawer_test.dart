// ignore_for_file: depend_on_referenced_packages

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import 'package:testpress/widgets/dashboard_drawer.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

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

  group('DashboardDrawer Privacy Policy Action', () {
    testWidgets(
      'tapping Privacy Policy closes drawer and navigates to PrivacyPolicyScreen',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            isHomeDrawerOpenProvider.overrideWith((ref) => true),
            instituteSettingsProvider.overrideWith(
              (ref) => const InstituteSettings(
                domainUrl: 'https://academy.testpress.in',
                timezone: 'UTC',
                dashboardEnabled: true,
                leaderboardEnabled: false,
                leaderboardLabel: null,
                disableStudentAnalytics: false,
                allowedLoginMethods: [LoginMethod.formLogin],
                allowSignup: false,
                enableUserPhoto: false,
                allowProfileEdit: false,
                loginIdLabel: 'Username',
                loginPasswordLabel: 'Password',
                disableForgotPassword: true,
                enableParallelLoginRestriction: false,
                maxParallelLogins: 0,
                googleLoginEnabled: false,
                coursesEnabled: true,
                coursesLabel: 'Courses',
                contentsLabel: 'Contents',
                isVideoDownloadEnabled: false,
                activityFeedEnabled: false,
                enableCustomTest: false,
                postsEnabled: false,
                postsLabel: null,
                bookmarksEnabled: false,
                bookmarksLabel: null,
                forumEnabled: false,
                forumLabel: null,
                helpdeskEnabled: false,
                allowScreenshotInApp: false,
                storeEnabled: false,
                storeLabel: 'Store',
                currentPaymentApp: '',
                learnlensEnabled: false,
                disableStudentReport: false,
                qotdEnabled: false,
              ),
            ),
          ],
        );

        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: DesignProvider(
              config: DesignConfig.defaults(),
              child: LocalizationProvider(
                child: Builder(
                  builder: (context) {
                    final locale = LocalizationProvider.of(context).locale;
                    return WidgetsApp(
                      color: const Color(0xFF000000),
                      locale: locale,
                      localizationsDelegates: LocalizationProvider.delegates,
                      pageRouteBuilder:
                          <T>(RouteSettings settings, WidgetBuilder builder) =>
                              PageRouteBuilder<T>(
                                settings: settings,
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        builder(context),
                              ),
                      home: DashboardDrawer(key: UniqueKey()),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Find the Privacy Policy item
        final privacyFinder = find.text('Privacy Policy');
        expect(privacyFinder, findsOneWidget);

        await tester.tap(privacyFinder);
        await tester.pumpAndSettle();

        // Verify drawer is closed
        expect(container.read(isHomeDrawerOpenProvider), isFalse);

        // Verify PrivacyPolicyScreen was pushed
        expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
      },
    );

    testWidgets(
      'displays Messages item when messagesEnabled is true and hides when false',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            isHomeDrawerOpenProvider.overrideWith((ref) => true),
            instituteSettingsProvider.overrideWith(
              (ref) =>
                  InstituteSettings.fromJson(const {'messages_enabled': true}),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: DesignProvider(
              config: DesignConfig.defaults(),
              child: LocalizationProvider(
                child: Builder(
                  builder: (context) {
                    final locale = LocalizationProvider.of(context).locale;
                    return WidgetsApp(
                      color: const Color(0xFF000000),
                      locale: locale,
                      localizationsDelegates: LocalizationProvider.delegates,
                      pageRouteBuilder:
                          <T>(RouteSettings settings, WidgetBuilder builder) =>
                              PageRouteBuilder<T>(
                                settings: settings,
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        builder(context),
                              ),
                      home: DashboardDrawer(key: UniqueKey()),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Chat with Us'), findsOneWidget);

        // Update settings to disabled
        container.read(instituteSettingsProvider.notifier).state =
            InstituteSettings.fromJson(const {'messages_enabled': false});
        await tester.pumpAndSettle();

        expect(find.text('Chat with Us'), findsNothing);
      },
    );

    testWidgets('displays custom messagesLabel in drawer when provided', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          isHomeDrawerOpenProvider.overrideWith((ref) => true),
          instituteSettingsProvider.overrideWith(
            (ref) => InstituteSettings.fromJson(const {
              'messages_enabled': true,
              'messages_label': 'Support Center',
            }),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: DesignProvider(
            config: DesignConfig.defaults(),
            child: LocalizationProvider(
              child: Builder(
                builder: (context) {
                  final locale = LocalizationProvider.of(context).locale;
                  return WidgetsApp(
                    color: const Color(0xFF000000),
                    locale: locale,
                    localizationsDelegates: LocalizationProvider.delegates,
                    pageRouteBuilder:
                        <T>(RouteSettings settings, WidgetBuilder builder) =>
                            PageRouteBuilder<T>(
                              settings: settings,
                              pageBuilder:
                                  (context, animation, secondaryAnimation) =>
                                      builder(context),
                            ),
                    home: const DashboardDrawer(),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Support Center'), findsOneWidget);
    });

    testWidgets(
      'displays Notes item when studentNotesEnabled is true and hides when false',
      (tester) async {
        final container = ProviderContainer(
          overrides: [
            isHomeDrawerOpenProvider.overrideWith((ref) => true),
            instituteSettingsProvider.overrideWith(
              (ref) => InstituteSettings.fromJson(const {
                'student_notes_enabled': true,
              }),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: DesignProvider(
              config: DesignConfig.defaults(),
              child: LocalizationProvider(
                child: Builder(
                  builder: (context) {
                    final locale = LocalizationProvider.of(context).locale;
                    return WidgetsApp(
                      color: const Color(0xFF000000),
                      locale: locale,
                      localizationsDelegates: LocalizationProvider.delegates,
                      pageRouteBuilder:
                          <T>(RouteSettings settings, WidgetBuilder builder) =>
                              PageRouteBuilder<T>(
                                settings: settings,
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        builder(context),
                              ),
                      home: DashboardDrawer(key: UniqueKey()),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Notes'), findsOneWidget);

        // Update settings to disabled
        container.read(instituteSettingsProvider.notifier).state =
            InstituteSettings.fromJson(const {'student_notes_enabled': false});
        await tester.pumpAndSettle();

        expect(find.text('Notes'), findsNothing);
      },
    );

    testWidgets('displays custom studentNotesLabel in drawer when provided', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          isHomeDrawerOpenProvider.overrideWith((ref) => true),
          instituteSettingsProvider.overrideWith(
            (ref) => InstituteSettings.fromJson(const {
              'student_notes_enabled': true,
              'student_notes_label': 'My Notes',
            }),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: DesignProvider(
            config: DesignConfig.defaults(),
            child: LocalizationProvider(
              child: Builder(
                builder: (context) {
                  final locale = LocalizationProvider.of(context).locale;
                  return WidgetsApp(
                    color: const Color(0xFF000000),
                    locale: locale,
                    localizationsDelegates: LocalizationProvider.delegates,
                    pageRouteBuilder:
                        <T>(RouteSettings settings, WidgetBuilder builder) =>
                            PageRouteBuilder<T>(
                              settings: settings,
                              pageBuilder:
                                  (context, animation, secondaryAnimation) =>
                                      builder(context),
                            ),
                    home: const DashboardDrawer(),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Notes'), findsOneWidget);
    });

    testWidgets('shows Login and hides Logout when unauthenticated (guest)', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          isHomeDrawerOpenProvider.overrideWith((ref) => true),
          isAuthenticatedProvider.overrideWithValue(false),
        ],
      );
      addTearDown(container.dispose);

      late AppLocalizations l10n;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: DesignProvider(
            config: DesignConfig.defaults(),
            child: LocalizationProvider(
              child: Builder(
                builder: (context) {
                  final locale = LocalizationProvider.of(context).locale;
                  return WidgetsApp(
                    color: const Color(0xFF000000),
                    locale: locale,
                    localizationsDelegates: LocalizationProvider.delegates,
                    pageRouteBuilder:
                        <T>(RouteSettings settings, WidgetBuilder builder) =>
                            PageRouteBuilder<T>(
                              settings: settings,
                              pageBuilder:
                                  (context, animation, secondaryAnimation) =>
                                      builder(context),
                            ),
                    home: Builder(
                      builder: (innerContext) {
                        l10n = L10n.of(innerContext);
                        return const DashboardDrawer();
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.loginButton), findsOneWidget);
      expect(find.text(l10n.drawerLogout), findsNothing);
    });

    testWidgets('shows Logout and hides Login when authenticated', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          isHomeDrawerOpenProvider.overrideWith((ref) => true),
          isAuthenticatedProvider.overrideWithValue(true),
        ],
      );
      addTearDown(container.dispose);

      late AppLocalizations l10n;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: DesignProvider(
            config: DesignConfig.defaults(),
            child: LocalizationProvider(
              child: Builder(
                builder: (context) {
                  final locale = LocalizationProvider.of(context).locale;
                  return WidgetsApp(
                    color: const Color(0xFF000000),
                    locale: locale,
                    localizationsDelegates: LocalizationProvider.delegates,
                    pageRouteBuilder:
                        <T>(RouteSettings settings, WidgetBuilder builder) =>
                            PageRouteBuilder<T>(
                              settings: settings,
                              pageBuilder:
                                  (context, animation, secondaryAnimation) =>
                                      builder(context),
                            ),
                    home: Builder(
                      builder: (innerContext) {
                        l10n = L10n.of(innerContext);
                        return const DashboardDrawer();
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.drawerLogout), findsOneWidget);
      expect(find.text(l10n.loginButton), findsNothing);
    });
  });

  group('DashboardDrawer Partial-Width Layout', () {
    Widget buildTestApp({
      required ProviderContainer container,
      required DesignConfig designConfig,
      Widget? underlying,
    }) {
      return UncontrolledProviderScope(
        container: container,
        child: DesignProvider(
          config: designConfig,
          child: LocalizationProvider(
            child: Builder(
              builder: (context) {
                final locale = LocalizationProvider.of(context).locale;
                return WidgetsApp(
                  color: const Color(0xFF000000),
                  locale: locale,
                  localizationsDelegates: LocalizationProvider.delegates,
                  pageRouteBuilder:
                      <T>(RouteSettings settings, WidgetBuilder builder) =>
                          PageRouteBuilder<T>(
                            settings: settings,
                            pageBuilder:
                                (context, animation, secondaryAnimation) =>
                                    builder(context),
                          ),
                  home: underlying == null
                      ? const DashboardDrawer()
                      : Stack(children: [underlying, const DashboardDrawer()]),
                );
              },
            ),
          ),
        ),
      );
    }

    testWidgets('renders partial-width drawer instead of full screen', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [isHomeDrawerOpenProvider.overrideWith((ref) => true)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        buildTestApp(
          container: container,
          designConfig: DesignConfig.defaults(),
          underlying: const SizedBox.expand(child: Text('Underlying Content')),
        ),
      );
      await tester.pumpAndSettle();

      final appDrawer = tester.widget<AppDrawer>(find.byType(AppDrawer));
      expect(appDrawer.fullPage, isFalse);

      final viewportSize = tester.getSize(find.byType(AppDrawer));
      final maxDrawerWidth = viewportSize.width * 0.85;
      final expectedWidth = DesignLayout.defaults().drawerWidth > maxDrawerWidth
          ? maxDrawerWidth
          : DesignLayout.defaults().drawerWidth;

      final drawerSize = tester.getSize(
        find.descendant(
          of: find.byType(AppDrawer),
          matching: find.byType(SlideTransition),
        ),
      );
      expect(drawerSize.width, expectedWidth);
      expect(drawerSize.width, lessThan(viewportSize.width));
      expect(find.text('Underlying Content'), findsOneWidget);
    });

    testWidgets(
      'clamps drawer width on narrow viewports so underlying screen remains visible',
      (tester) async {
        final container = ProviderContainer(
          overrides: [isHomeDrawerOpenProvider.overrideWith((ref) => true)],
        );
        addTearDown(container.dispose);

        const narrowWidth = 280.0;
        await tester.pumpWidget(
          Center(
            child: SizedBox(
              width: narrowWidth,
              height: 600,
              child: buildTestApp(
                container: container,
                designConfig: DesignConfig.defaults(),
                underlying: const SizedBox.expand(
                  child: Text('Underlying Content'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final drawerSize = tester.getSize(
          find.descendant(
            of: find.byType(AppDrawer),
            matching: find.byType(SlideTransition),
          ),
        );
        expect(drawerSize.width, narrowWidth * 0.85);
        expect(drawerSize.width, lessThan(narrowWidth));
      },
    );

    testWidgets('tapping dimmed backdrop outside drawer closes drawer', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [isHomeDrawerOpenProvider.overrideWith((ref) => true)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        buildTestApp(
          container: container,
          designConfig: DesignConfig.defaults(),
        ),
      );
      await tester.pumpAndSettle();

      final drawerRect = tester.getRect(
        find.descendant(
          of: find.byType(AppDrawer),
          matching: find.byType(SlideTransition),
        ),
      );
      await tester.tapAt(Offset(drawerRect.right + 50, drawerRect.center.dy));
      await tester.pumpAndSettle();

      expect(container.read(isHomeDrawerOpenProvider), isFalse);
    });

    testWidgets('tapping close button closes drawer and supports dark theme', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [isHomeDrawerOpenProvider.overrideWith((ref) => true)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        buildTestApp(container: container, designConfig: DesignConfig.dark()),
      );
      await tester.pumpAndSettle();

      final closeIcon = find.byIcon(LucideIcons.x);
      expect(closeIcon, findsOneWidget);

      await tester.tap(closeIcon);
      await tester.pumpAndSettle();

      expect(container.read(isHomeDrawerOpenProvider), isFalse);
    });
  });

  group('DashboardDrawer Brilliant Pala Announcement item', () {
    tearDown(() {
      AppConfig.isBrilliantPalaOverride = null;
      AppConfig.brilliantPalaApiKeyOverride = null;
    });

    testWidgets('shows item when enabled and hides when disabled', (
      tester,
    ) async {
      AppConfig.isBrilliantPalaOverride = false;
      AppConfig.brilliantPalaApiKeyOverride = 'test-key';
      final container = ProviderContainer(
        overrides: [isHomeDrawerOpenProvider.overrideWith((ref) => true)],
      );
      addTearDown(container.dispose);

      Widget buildApp() {
        return UncontrolledProviderScope(
          container: container,
          child: DesignProvider(
            config: DesignConfig.defaults(),
            child: LocalizationProvider(
              child: Builder(
                builder: (context) {
                  final locale = LocalizationProvider.of(context).locale;
                  return WidgetsApp(
                    color: const Color(0xFF000000),
                    locale: locale,
                    localizationsDelegates: LocalizationProvider.delegates,
                    pageRouteBuilder:
                        <T>(RouteSettings settings, WidgetBuilder builder) =>
                            PageRouteBuilder<T>(
                              settings: settings,
                              pageBuilder: (_, _, _) => builder(context),
                            ),
                    home: DashboardDrawer(key: UniqueKey()),
                  );
                },
              ),
            ),
          ),
        );
      }

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      expect(find.text('Brilliant Pala Announcements'), findsNothing);
      expect(find.byIcon(LucideIcons.bell), findsNothing);

      AppConfig.isBrilliantPalaOverride = true;
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      expect(find.text('Brilliant Pala Announcements'), findsOneWidget);
      expect(find.byIcon(LucideIcons.bell), findsOneWidget);
    });

    testWidgets('hides item when Brilliant Pala API key is missing', (
      tester,
    ) async {
      AppConfig.isBrilliantPalaOverride = true;
      AppConfig.brilliantPalaApiKeyOverride = '';
      final container = ProviderContainer(
        overrides: [isHomeDrawerOpenProvider.overrideWith((ref) => true)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: DesignProvider(
            config: DesignConfig.defaults(),
            child: LocalizationProvider(
              child: Builder(
                builder: (context) {
                  final locale = LocalizationProvider.of(context).locale;
                  return WidgetsApp(
                    color: const Color(0xFF000000),
                    locale: locale,
                    localizationsDelegates: LocalizationProvider.delegates,
                    pageRouteBuilder:
                        <T>(RouteSettings settings, WidgetBuilder builder) =>
                            PageRouteBuilder<T>(
                              settings: settings,
                              pageBuilder: (_, _, _) => builder(context),
                            ),
                    home: const DashboardDrawer(),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Brilliant Pala Announcements'), findsNothing);
      expect(find.byIcon(LucideIcons.bell), findsNothing);
    });

    testWidgets(
      'keeps Brilliant Pala Announcements label when posts are disabled',
      (tester) async {
        AppConfig.isBrilliantPalaOverride = true;
        AppConfig.brilliantPalaApiKeyOverride = 'test-key';
        final container = ProviderContainer(
          overrides: [
            isHomeDrawerOpenProvider.overrideWith((ref) => true),
            instituteSettingsProvider.overrideWith(
              (ref) => InstituteSettings.fromJson({
                'domain_url': 'https://academy.testpress.in',
                'posts_enabled': false,
              }),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: DesignProvider(
              config: DesignConfig.defaults(),
              child: LocalizationProvider(
                child: Builder(
                  builder: (context) {
                    final locale = LocalizationProvider.of(context).locale;
                    return WidgetsApp(
                      color: const Color(0xFF000000),
                      locale: locale,
                      localizationsDelegates: LocalizationProvider.delegates,
                      pageRouteBuilder:
                          <T>(RouteSettings settings, WidgetBuilder builder) =>
                              PageRouteBuilder<T>(
                                settings: settings,
                                pageBuilder: (_, _, _) => builder(context),
                              ),
                      home: const DashboardDrawer(),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Announcements'), findsNothing);
        expect(find.text('Brilliant Pala Announcements'), findsOneWidget);
        expect(find.byIcon(LucideIcons.bell), findsOneWidget);
      },
    );

    testWidgets(
      'uses Brilliant Pala Announcements label when LMS posts are also enabled',
      (tester) async {
        AppConfig.isBrilliantPalaOverride = true;
        AppConfig.brilliantPalaApiKeyOverride = 'test-key';
        final container = ProviderContainer(
          overrides: [
            isHomeDrawerOpenProvider.overrideWith((ref) => true),
            instituteSettingsProvider.overrideWith(
              (ref) => InstituteSettings.fromJson({
                'domain_url': 'https://academy.testpress.in',
                'posts_enabled': true,
              }),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: DesignProvider(
              config: DesignConfig.defaults(),
              child: LocalizationProvider(
                child: Builder(
                  builder: (context) {
                    final locale = LocalizationProvider.of(context).locale;
                    return WidgetsApp(
                      color: const Color(0xFF000000),
                      locale: locale,
                      localizationsDelegates: LocalizationProvider.delegates,
                      pageRouteBuilder:
                          <T>(RouteSettings settings, WidgetBuilder builder) =>
                              PageRouteBuilder<T>(
                                settings: settings,
                                pageBuilder: (_, _, _) => builder(context),
                              ),
                      home: const DashboardDrawer(),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Announcements'), findsOneWidget);
        expect(find.text('Brilliant Pala Announcements'), findsOneWidget);
      },
    );

    testWidgets(
      'keeps Brilliant Pala Announcements label when LMS posts uses a custom label like News',
      (tester) async {
        AppConfig.isBrilliantPalaOverride = true;
        AppConfig.brilliantPalaApiKeyOverride = 'test-key';
        final renamedPostsContainer = ProviderContainer(
          overrides: [
            isHomeDrawerOpenProvider.overrideWith((ref) => true),
            instituteSettingsProvider.overrideWith(
              (ref) => InstituteSettings.fromJson({
                'domain_url': 'https://academy.testpress.in',
                'posts_enabled': true,
                'posts_label': 'News',
              }),
            ),
          ],
        );
        addTearDown(renamedPostsContainer.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: renamedPostsContainer,
            child: DesignProvider(
              config: DesignConfig.defaults(),
              child: LocalizationProvider(
                child: Builder(
                  builder: (context) {
                    final locale = LocalizationProvider.of(context).locale;
                    return WidgetsApp(
                      color: const Color(0xFF000000),
                      locale: locale,
                      localizationsDelegates: LocalizationProvider.delegates,
                      pageRouteBuilder:
                          <T>(RouteSettings settings, WidgetBuilder builder) =>
                              PageRouteBuilder<T>(
                                settings: settings,
                                pageBuilder: (_, _, _) => builder(context),
                              ),
                      home: const DashboardDrawer(),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('News'), findsOneWidget);
        expect(find.text('Brilliant Pala Announcements'), findsOneWidget);
      },
    );

    testWidgets('tapping drawer item closes drawer and navigates to screen', (
      tester,
    ) async {
      AppConfig.isBrilliantPalaOverride = true;
      AppConfig.brilliantPalaApiKeyOverride = 'test-key';
      final container = ProviderContainer(
        overrides: [
          isHomeDrawerOpenProvider.overrideWith((ref) => true),
          bPElearnAnnouncementsProvider(
            page: 1,
            length: 10,
            days: 90,
          ).overrideWith((ref) async => const AnnouncementPage()),
        ],
      );
      addTearDown(container.dispose);

      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(path: '/', builder: (_, _) => const DashboardDrawer()),
          GoRoute(
            path: '/brilliant-pala/announcements',
            builder: (_, _) => const AnnouncementsScreen(),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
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

      await tester.tap(find.text('Brilliant Pala Announcements'));
      await tester.pumpAndSettle();

      expect(container.read(isHomeDrawerOpenProvider), isFalse);
      expect(find.byType(AnnouncementsScreen), findsOneWidget);
      expect(find.text('No Announcement'), findsOneWidget);
    });

    testWidgets(
      '2 theme toggles + 7 taps on version toggles screenshotBlockProvider',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            isHomeDrawerOpenProvider.overrideWith((ref) => true),
            appVersionProvider.overrideWith((ref) async => '1.2.3'),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: DesignProvider(
              config: DesignConfig.defaults(),
              child: LocalizationProvider(
                child: Builder(
                  builder: (context) {
                    final locale = LocalizationProvider.of(context).locale;
                    return WidgetsApp(
                      color: const Color(0xFF000000),
                      locale: locale,
                      localizationsDelegates: LocalizationProvider.delegates,
                      pageRouteBuilder:
                          <T>(RouteSettings settings, WidgetBuilder builder) =>
                              PageRouteBuilder<T>(
                                settings: settings,
                                pageBuilder: (context, _, _) =>
                                    builder(context),
                              ),
                      home: const DashboardDrawer(),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(container.read(screenshotBlockProvider), isTrue);

        final versionFinder = find.textContaining('1.2.3');
        expect(versionFinder, findsOneWidget);
        await tester.ensureVisible(versionFinder);
        await tester.pumpAndSettle();

        // 7 taps without theme toggles should not toggle
        for (var i = 0; i < 7; i++) {
          await tester.tap(versionFinder);
          await tester.pump();
        }
        expect(container.read(screenshotBlockProvider), isTrue);

        // Toggle theme twice
        Future<void> tapTheme() async {
          final moon = find.byIcon(LucideIcons.moon);
          final finder = moon.evaluate().isNotEmpty
              ? moon
              : find.byIcon(LucideIcons.sun);
          await tester.ensureVisible(finder);
          await tester.tap(finder);
          await tester.pump();
        }

        await tapTheme();
        await tapTheme();
        await tester.ensureVisible(versionFinder);
        await tester.pumpAndSettle();

        // 6 taps should not toggle
        for (var i = 0; i < 6; i++) {
          await tester.tap(versionFinder);
          await tester.pump();
        }
        expect(container.read(screenshotBlockProvider), isTrue);

        // 7th tap toggles off
        await tester.tap(versionFinder);
        await tester.pump();
        await tester.pump(const Duration(seconds: 3));
        expect(container.read(screenshotBlockProvider), isFalse);
        expect(container.read(isHomeDrawerOpenProvider), isTrue);

        // Another 2 theme toggles + 7 taps toggles back on
        await tapTheme();
        await tapTheme();
        await tester.ensureVisible(versionFinder);
        await tester.pumpAndSettle();

        for (var i = 0; i < 7; i++) {
          await tester.tap(versionFinder);
          await tester.pump();
        }
        await tester.pump(const Duration(seconds: 3));
        expect(container.read(screenshotBlockProvider), isTrue);
      },
    );

    testWidgets(
      'hides Live Classes and Offline Exams when feature flags are false',
      (tester) async {
        AppConfig.enableLiveClassesOverride = false;
        AppConfig.enableOfflineExamsOverride = false;
        addTearDown(() {
          AppConfig.enableLiveClassesOverride = null;
          AppConfig.enableOfflineExamsOverride = null;
        });

        final container = ProviderContainer(
          overrides: [isHomeDrawerOpenProvider.overrideWith((ref) => true)],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: DesignProvider(
              config: DesignConfig.defaults(),
              child: LocalizationProvider(
                child: Builder(
                  builder: (context) {
                    final locale = LocalizationProvider.of(context).locale;
                    return WidgetsApp(
                      color: const Color(0xFF000000),
                      locale: locale,
                      localizationsDelegates: LocalizationProvider.delegates,
                      pageRouteBuilder:
                          <T>(RouteSettings settings, WidgetBuilder builder) =>
                              PageRouteBuilder<T>(
                                settings: settings,
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        builder(context),
                              ),
                      home: DashboardDrawer(key: UniqueKey()),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Live Classes'), findsNothing);
        expect(find.text('Offline Exams'), findsNothing);
      },
    );
  });
}
