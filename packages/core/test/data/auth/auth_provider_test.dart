import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:core/data/data.dart';
import 'package:core/data/auth/auth_repository.dart';

import 'package:core/domain/usecases/app_reset_use_case.dart';

import 'package:core/data/repositories/user_repository.dart';
import 'package:core/data/providers/user_provider.dart';

@GenerateNiceMocks([
  MockSpec<AuthRepository>(),
  MockSpec<AppResetUseCase>(),
  MockSpec<UserRepository>(),
])
import 'auth_provider_test.mocks.dart';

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
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late MockAuthRepository mockRepository;
  late MockAppResetUseCase mockResetUseCase;
  late MockUserRepository mockUserRepo;
  late WebViewSessionService webViewSessionService;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    mockRepository = MockAuthRepository();
    mockResetUseCase = MockAppResetUseCase();
    mockUserRepo = MockUserRepository();
    webViewSessionService = WebViewSessionService(
      clearCookies: () async => false,
    );

    when(mockResetUseCase.execute()).thenAnswer((_) async {});
    when(mockUserRepo.clearCurrentUser()).thenAnswer((_) async {});

    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockRepository),
        appResetUseCaseProvider.overrideWith((ref) => mockResetUseCase),
        userRepositoryProvider.overrideWith((ref) async => mockUserRepo),
        webViewSessionServiceProvider.overrideWithValue(webViewSessionService),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
  });

  group('AuthProvider (Async)', () {
    test(
      'initial state should be AsyncData(true) if repo says logged in',
      () async {
        // Arrange
        when(mockRepository.isUserLoggedIn()).thenAnswer((_) async => true);

        // Act
        final state = await container.read(authProvider.future);

        // Assert
        expect(state, isTrue);
        verify(mockRepository.isUserLoggedIn()).called(1);
      },
    );

    test(
      'initial state should be AsyncData(false) if repo says NOT logged in',
      () async {
        // Arrange
        when(mockRepository.isUserLoggedIn()).thenAnswer((_) async => false);

        // Act
        final state = await container.read(authProvider.future);

        // Assert
        expect(state, isFalse);
        verify(mockRepository.isUserLoggedIn()).called(1);
      },
    );

    test('loginWithPassword should update state on success', () async {
      // Arrange
      when(mockRepository.isUserLoggedIn()).thenAnswer((_) async => false);
      when(
        mockRepository.loginWithPassword(username: 'user', password: 'pass'),
      ).thenAnswer((_) async => {});

      // Act
      await container
          .read(authProvider.notifier)
          .loginWithPassword(username: 'user', password: 'pass');

      // Assert
      final state = container.read(authProvider).value;
      expect(state, isTrue);
      verify(
        mockRepository.loginWithPassword(username: 'user', password: 'pass'),
      ).called(1);
    });

    test('logout should clear state to false', () async {
      // Arrange
      when(mockRepository.isUserLoggedIn()).thenAnswer((_) async => true);
      await container.read(authProvider.future);
      expect(container.read(authProvider).value, isTrue);

      // Act
      // logout() fires cleanup in the background — drain the event queue so
      // all async hops in _runCleanup() complete before verifying mock calls.
      await container.read(authProvider.notifier).logout();
      await pumpEventQueue();

      // Assert
      expect(container.read(authProvider).value, isFalse);
      verify(mockResetUseCase.execute()).called(1);
      verify(mockRepository.logout()).called(1);
    });

    test(
      'logout clears the WebView session before becoming unauthenticated',
      () async {
        when(mockRepository.isUserLoggedIn()).thenAnswer((_) async => true);
        await container.read(authProvider.future);

        final cleanupGate = Completer<void>();
        webViewSessionService = WebViewSessionService(
          clearCookies: () async {
            await cleanupGate.future;
            return true;
          },
        );
        final scopedContainer = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(mockRepository),
            appResetUseCaseProvider.overrideWith((ref) => mockResetUseCase),
            userRepositoryProvider.overrideWith((ref) async => mockUserRepo),
            webViewSessionServiceProvider.overrideWithValue(
              webViewSessionService,
            ),
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
        );
        addTearDown(scopedContainer.dispose);
        await scopedContainer.read(authProvider.future);

        final logoutFuture = scopedContainer
            .read(authProvider.notifier)
            .logout();
        await Future<void>.delayed(const Duration(milliseconds: 10));

        expect(scopedContainer.read(authProvider).value, isTrue);

        cleanupGate.complete();
        await logoutFuture;

        expect(scopedContainer.read(authProvider).value, isFalse);
      },
    );

    test('logout continues when WebView session cleanup fails', () async {
      final error = StateError('Could not clear WebView cookies');
      final fakeSentry = _FakeSentryService();
      final failingSessionService = WebViewSessionService(
        clearCookies: () async => throw error,
      );
      final scopedContainer = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepository),
          appResetUseCaseProvider.overrideWith((ref) => mockResetUseCase),
          userRepositoryProvider.overrideWith((ref) async => mockUserRepo),
          webViewSessionServiceProvider.overrideWithValue(
            failingSessionService,
          ),
          sentryServiceProvider.overrideWithValue(fakeSentry),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(scopedContainer.dispose);
      when(mockRepository.isUserLoggedIn()).thenAnswer((_) async => true);
      await scopedContainer.read(authProvider.future);

      await scopedContainer.read(authProvider.notifier).logout();

      expect(scopedContainer.read(authProvider).value, isFalse);
      expect(fakeSentry.capturedExceptions, [error]);
      verify(mockResetUseCase.execute()).called(1);
      verify(mockRepository.logout()).called(1);
    });

    // Regression: auth state must NOT flip until cleanup has fully completed,
    // so the loading button on the sheet/dialog stays visible for the full
    // purge duration — the router only redirects once everything is wiped.
    test(
      'logout keeps state true during cleanup and flips false only after it completes',
      () async {
        // Arrange
        when(mockRepository.isUserLoggedIn()).thenAnswer((_) async => true);
        await container.read(authProvider.future);

        final cleanupGate = Completer<void>();

        when(mockUserRepo.clearCurrentUser()).thenAnswer((_) async {
          await cleanupGate.future; // block cleanup mid-flight
        });

        // Act — fire logout but don't await; cleanup is blocked above so
        // state should still be true at this point.
        final logoutFuture = container.read(authProvider.notifier).logout();

        // Give the event loop a turn so logout() can start _runCleanup()
        await Future<void>.delayed(const Duration(milliseconds: 10));

        // Assert — state is still true while cleanup is in-flight
        expect(
          container.read(authProvider).value,
          isTrue,
          reason:
              'auth state must stay true while cleanup is running so the '
              'loading button remains visible throughout the purge',
        );

        // Unblock cleanup and let logout complete
        cleanupGate.complete();
        await logoutFuture;

        // Now state must be false — router redirects after cleanup finishes
        expect(
          container.read(authProvider).value,
          isFalse,
          reason: 'auth state must flip to false once cleanup is complete',
        );
      },
    );

    // Regression: a login attempted while logout cleanup is still running
    // must not proceed until cleanup finishes — prevents stale cleanup from
    // wiping the new session's freshly-written user row or cached data.
    test(
      'loginWithPassword waits for in-flight logout cleanup before writing',
      () async {
        // Arrange
        when(mockRepository.isUserLoggedIn()).thenAnswer((_) async => true);
        await container.read(authProvider.future);

        final cleanupGate = Completer<void>();
        final loginCalled = Completer<void>();

        // Block cleanup mid-flight
        when(mockUserRepo.clearCurrentUser()).thenAnswer((_) async {
          await cleanupGate.future;
        });

        // loginWithPassword should not be called until cleanup gate opens
        when(
          mockRepository.loginWithPassword(username: 'user', password: 'pass'),
        ).thenAnswer((_) async {
          loginCalled.complete();
        });

        // Act — logout (cleanup blocked), then immediately attempt login
        final logoutFuture = container.read(authProvider.notifier).logout();
        final loginFuture = container
            .read(authProvider.notifier)
            .loginWithPassword(username: 'user', password: 'pass');

        // Give a short window — login must NOT have proceeded yet
        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(
          loginCalled.isCompleted,
          isFalse,
          reason:
              'loginWithPassword must not write data while cleanup is still '
              'in-flight',
        );

        // Unblock cleanup
        cleanupGate.complete();
        await logoutFuture;

        // Now login should complete
        await loginFuture;
        expect(loginCalled.isCompleted, isTrue);
        expect(container.read(authProvider).value, isTrue);
      },
    );

    test(
      'logoutOtherDevices refreshes user profile after verifyLogin succeeds',
      () async {
        // Arrange
        final fakeSentry = _FakeSentryService();
        final scopedContainer = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(mockRepository),
            appResetUseCaseProvider.overrideWith((ref) => mockResetUseCase),
            userRepositoryProvider.overrideWith((ref) async => mockUserRepo),
            sentryServiceProvider.overrideWithValue(fakeSentry),
          ],
        );
        addTearDown(scopedContainer.dispose);

        when(mockRepository.isUserLoggedIn()).thenAnswer((_) async => true);
        when(mockRepository.verifyLogin()).thenAnswer((_) async {});
        when(mockRepository.logoutOtherDevices()).thenAnswer((_) async {});
        when(
          mockUserRepo.refreshProfile(),
        ).thenAnswer((_) async => const UserDto(id: '1', name: 'Updated Name'));

        await scopedContainer.read(authProvider.future);
        scopedContainer.read(parallelLoginRequiredProvider.notifier).state =
            'Parallel login limit reached';

        // Act
        await scopedContainer.read(authProvider.notifier).logoutOtherDevices();

        // Assert
        verifyInOrder([
          mockRepository.logoutOtherDevices(),
          mockRepository.verifyLogin(),
          mockUserRepo.refreshProfile(),
        ]);
        expect(fakeSentry.capturedExceptions, isEmpty);
        expect(scopedContainer.read(parallelLoginRequiredProvider), isNull);
        expect(scopedContainer.read(authProvider).value, isTrue);
      },
    );

    test(
      'logoutOtherDevices reports to Sentry and completes when refreshProfile throws',
      () async {
        // Arrange
        final fakeSentry = _FakeSentryService();
        final scopedContainer = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(mockRepository),
            appResetUseCaseProvider.overrideWith((ref) => mockResetUseCase),
            userRepositoryProvider.overrideWith((ref) async => mockUserRepo),
            sentryServiceProvider.overrideWithValue(fakeSentry),
          ],
        );
        addTearDown(scopedContainer.dispose);

        final error = Exception('Network error');
        when(mockRepository.isUserLoggedIn()).thenAnswer((_) async => true);
        when(mockRepository.verifyLogin()).thenAnswer((_) async {});
        when(mockRepository.logoutOtherDevices()).thenAnswer((_) async {});
        when(mockUserRepo.refreshProfile()).thenThrow(error);

        await scopedContainer.read(authProvider.future);
        scopedContainer.read(parallelLoginRequiredProvider.notifier).state =
            'Parallel login limit reached';

        // Act
        await scopedContainer.read(authProvider.notifier).logoutOtherDevices();

        // Assert
        verify(mockUserRepo.refreshProfile()).called(1);
        expect(fakeSentry.capturedExceptions, [error]);
        expect(fakeSentry.capturedStackTraces.single, isNotNull);
        expect(fakeSentry.capturedTags.single, {'feature': 'profile_refresh'});
        expect(scopedContainer.read(parallelLoginRequiredProvider), isNull);
        expect(scopedContainer.read(authProvider).value, isTrue);
      },
    );
  });
}
