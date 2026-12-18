// ignore_for_file: depend_on_referenced_packages

import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/auth/auth_repository.dart';
import 'package:core/data/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/screens/enforce_student_data_screen.dart';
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

class MockAuth extends Auth {
  int logoutCallCount = 0;

  @override
  FutureOr<bool> build() => true;

  @override
  Future<void> logout() async {
    logoutCallCount++;
  }
}

class _FakeUserDto extends Fake implements UserDto {}

class _FakeAuthRepository extends Fake implements AuthRepository {
  _FakeAuthRepository({this.isCollected = true, this.onCheck});

  final bool isCollected;
  final VoidCallback? onCheck;

  @override
  Future<bool> checkStudentDataCollected({
    bool throwOnParallelLogin = false,
  }) async {
    onCheck?.call();
    return isCollected;
  }
}

class _FakeUserRepository extends Fake implements UserRepository {
  _FakeUserRepository({this.errorToThrow, this.onRefresh});

  final Object? errorToThrow;
  final VoidCallback? onRefresh;
  int refreshCallCount = 0;

  @override
  Future<UserDto> refreshProfile() async {
    refreshCallCount++;
    onRefresh?.call();
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return _FakeUserDto();
  }
}

class _FakeSentryService extends Fake implements SentryService {
  final List<Object> capturedExceptions = [];
  final List<dynamic> capturedStackTraces = [];
  final List<Map<String, String>?> capturedTags = [];

  @override
  Future<void> captureException(
    dynamic exception, {
    dynamic stackTrace,
    AppErrorLevel? level,
    Map<String, String>? tags,
    Map<String, dynamic>? contexts,
    bool bypassFilter = false,
  }) async {
    capturedExceptions.add(exception as Object);
    capturedStackTraces.add(stackTrace);
    capturedTags.add(tags);
  }
}

void main() {
  late MockAuth mockAuth;

  setUpAll(() {
    WebViewPlatform.instance = _FakeWebViewPlatform();
  });

  setUp(() {
    mockAuth = MockAuth();
  });

  Widget wrap(
    Widget child, {
    AuthRepository? authRepository,
    UserRepository? userRepository,
    SentryService? sentryService,
  }) {
    return ProviderScope(
      overrides: [
        authProvider.overrideWith(() => mockAuth),
        instituteSettingsProvider.overrideWith((ref) => null),
        if (authRepository != null)
          authRepositoryProvider.overrideWithValue(authRepository),
        if (userRepository != null)
          userRepositoryProvider.overrideWith((ref) async => userRepository),
        if (sentryService != null)
          sentryServiceProvider.overrideWithValue(sentryService),
      ],
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              final locale = LocalizationProvider.of(context).locale;
              return MaterialApp(
                locale: locale,
                localizationsDelegates: LocalizationProvider.delegates,
                supportedLocales: LocalizationProvider.supportedLocales,
                home: child,
              );
            },
          ),
        ),
      ),
    );
  }

  group('EnforceStudentDataScreen', () {
    testWidgets(
      'tapping Logout button invokes authProvider.notifier.logout()',
      (tester) async {
        final semanticsHandle = tester.ensureSemantics();
        try {
          await tester.pumpWidget(wrap(const EnforceStudentDataScreen()));
          await tester.pump();

          final l10n = L10n.of(
            tester.element(find.byType(EnforceStudentDataScreen)),
          );
          final logoutFinder = find.text(l10n.enforceStudentDataLogout);
          expect(logoutFinder, findsOneWidget);
          expect(
            find.bySemanticsLabel(l10n.enforceStudentDataLogout),
            findsAtLeastNWidgets(1),
          );

          final semantics = tester.getSemantics(
            find.bySemanticsLabel(l10n.enforceStudentDataLogout).first,
          );
          expect(semantics.flagsCollection.isButton, isTrue);
          expect(
            semantics.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
          );

          await tester.tap(logoutFinder);
          await tester.pump();

          expect(mockAuth.logoutCallCount, 1);
        } finally {
          semanticsHandle.dispose();
        }
      },
    );

    testWidgets(
      'refreshes user profile after checkStudentDataCollected returns true and before onCompleted',
      (tester) async {
        final events = <String>[];
        final fakeAuthRepo = _FakeAuthRepository(
          isCollected: true,
          onCheck: () => events.add('checkStudentDataCollected'),
        );
        final fakeUserRepo = _FakeUserRepository(
          onRefresh: () => events.add('refreshProfile'),
        );
        final fakeSentry = _FakeSentryService();

        await tester.pumpWidget(
          wrap(
            EnforceStudentDataScreen(
              onCompleted: () => events.add('onCompleted'),
            ),
            authRepository: fakeAuthRepo,
            userRepository: fakeUserRepo,
            sentryService: fakeSentry,
          ),
        );
        await tester.pump();

        final element = tester.element(find.byType(EnforceStudentDataScreen));
        final container = ProviderScope.containerOf(element);
        container.read(enforceStudentDataRequiredProvider.notifier).state =
            true;

        final l10n = L10n.of(element);
        await tester.tap(find.text(l10n.enforceStudentDataContinue));
        await tester.pumpAndSettle();

        expect(events, [
          'checkStudentDataCollected',
          'refreshProfile',
          'onCompleted',
        ]);
        expect(fakeUserRepo.refreshCallCount, 1);
        expect(fakeSentry.capturedExceptions, isEmpty);
        expect(container.read(enforceStudentDataRequiredProvider), isFalse);
      },
    );

    testWidgets(
      'reports to Sentry and still completes when refreshProfile throws',
      (tester) async {
        final error = Exception('Network error');
        var onCompletedCalled = false;
        final fakeAuthRepo = _FakeAuthRepository(isCollected: true);
        final fakeUserRepo = _FakeUserRepository(errorToThrow: error);
        final fakeSentry = _FakeSentryService();

        await tester.pumpWidget(
          wrap(
            EnforceStudentDataScreen(
              onCompleted: () => onCompletedCalled = true,
            ),
            authRepository: fakeAuthRepo,
            userRepository: fakeUserRepo,
            sentryService: fakeSentry,
          ),
        );
        await tester.pump();

        final element = tester.element(find.byType(EnforceStudentDataScreen));
        final container = ProviderScope.containerOf(element);
        container.read(enforceStudentDataRequiredProvider.notifier).state =
            true;

        final l10n = L10n.of(element);
        await tester.tap(find.text(l10n.enforceStudentDataContinue));
        await tester.pumpAndSettle();

        expect(fakeUserRepo.refreshCallCount, 1);
        expect(fakeSentry.capturedExceptions, [error]);
        expect(fakeSentry.capturedStackTraces.single, isNotNull);
        expect(fakeSentry.capturedTags.single, {'feature': 'profile_refresh'});
        expect(onCompletedCalled, isTrue);
        expect(container.read(enforceStudentDataRequiredProvider), isFalse);
      },
    );

    testWidgets(
      'does not refresh user profile when checkStudentDataCollected returns false',
      (tester) async {
        var onCompletedCalled = false;
        final fakeAuthRepo = _FakeAuthRepository(isCollected: false);
        final fakeUserRepo = _FakeUserRepository();
        final fakeSentry = _FakeSentryService();

        await tester.pumpWidget(
          wrap(
            EnforceStudentDataScreen(
              onCompleted: () => onCompletedCalled = true,
            ),
            authRepository: fakeAuthRepo,
            userRepository: fakeUserRepo,
            sentryService: fakeSentry,
          ),
        );
        await tester.pump();

        final l10n = L10n.of(
          tester.element(find.byType(EnforceStudentDataScreen)),
        );
        await tester.tap(find.text(l10n.enforceStudentDataContinue));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 3));

        expect(fakeUserRepo.refreshCallCount, 0);
        expect(onCompletedCalled, isFalse);
      },
    );
  });
}
