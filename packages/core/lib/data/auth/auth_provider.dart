import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config/app_config.dart';

import 'auth_api_service.dart';
import 'auth_local_data_source.dart';
import 'auth_repository.dart';
import 'step_up_auth_provider.dart';
import 'types/auth_exception.dart';
import 'types/otp_delivery_channel.dart';
import 'types/registration_field.dart';
import '../../network/dio_provider.dart';
import '../db/database_provider.dart';
import '../sources/data_source_provider.dart';
import '../../domain/usecases/app_reset_use_case.dart';
import '../services/sentry_service.dart';
import '../services/webview_session_service.dart';
import '../providers/user_provider.dart';

part 'auth_provider.g.dart';

final authApiServiceProvider = Provider((ref) {
  return AuthApiService(
    dio: ref.watch(dioProvider),
    sentryService: ref.watch(sentryServiceProvider),
  );
});

final registrationFormProvider =
    FutureProvider.autoDispose<List<RegistrationField>>((ref) {
      return ref.watch(authRepositoryProvider).fetchRegistrationForm();
    });

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSource();
});

final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  final serverClientId = AppConfig.googleServerClientId;
  return serverClientId.isNotEmpty
      ? GoogleSignIn(serverClientId: serverClientId)
      : GoogleSignIn();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    apiService: ref.watch(authApiServiceProvider),
    localDataSource: ref.watch(authLocalDataSourceProvider),
    dataSource: ref.watch(dataSourceProvider),
    googleSignIn: ref.watch(googleSignInProvider),
    sentryService: ref.watch(sentryServiceProvider),
  );
});

/// Holds the session-expired message from a 401 response.
/// `null` = no session expiry in progress.
/// Non-null = show the SessionExpiredDialog with this message.
final sessionExpiredProvider = StateProvider<String?>((ref) => null);

/// Non-null when the authenticated session is blocked by parallel-login rules.
final parallelLoginRequiredProvider = StateProvider<String?>((ref) => null);

/// Tracks whether student data completion is required (detected proactively or reactively via 302).
final enforceStudentDataRequiredProvider = StateProvider<bool>((ref) => false);

/// Checks whether student data has been collected when institute settings enforce it.
final studentDataCollectedProvider = FutureProvider<bool>((ref) async {
  final authState = ref.watch(authProvider);
  if (authState.valueOrNull != true) return true;

  final authRepo = ref.watch(authRepositoryProvider);
  return authRepo.checkStudentDataCollected();
});

/// Tracks whether a manual logout operation is currently in progress.
/// Used by [AuthInterceptor] to suppress false-positive 401 session expiry
/// dialogs while tearing down the session.
final isLoggingOutProvider = StateProvider<bool>((ref) => false);

/// Cached pre-boot auth signal set in main() before runApp().
///
/// This is the synchronous routing hint used by [goRouterProvider] to set
/// [initialLocation] correctly on cold start — read from [AuthLocalDataSource]
/// before [runApp] via [AuthLocalDataSource.checkCachedLogin].
///
/// [authProvider] still performs full async verification after launch.
/// Must be overridden in [ProviderScope] with the result of that pre-boot check.
final cachedAuthFlagProvider = Provider<bool>((ref) => false);

/// Returns whether the user is authenticated, falling back to
/// [cachedAuthFlagProvider] while [authProvider] is still loading.
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.valueOrNull ?? ref.watch(cachedAuthFlagProvider);
});

@Riverpod(keepAlive: true)
class Auth extends _$Auth {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  void _resetEnforceStudentDataState() {
    ref.read(enforceStudentDataRequiredProvider.notifier).state = false;
  }

  /// Tracks the in-flight logout cleanup so login methods can wait for it
  /// before writing new session data to the DB — prevents stale cleanup from
  /// wiping a freshly written session.
  ///
  /// logout() now awaits this future before flipping auth state, so the Login
  /// screen only appears after cleanup is complete. The field is still assigned
  /// so any concurrent login call (e.g. loginWithPassword called before the
  /// logout future resolves) correctly gates on the real in-flight cleanup.
  Future<void> _cleanupFuture = Future.value();

  @override
  FutureOr<bool> build() async {
    final isLoggedIn = await _repository.isUserLoggedIn();
    if (!isLoggedIn) return false;

    try {
      await _repository.verifyLogin();
    } on ParallelLoginException catch (e) {
      ref.read(parallelLoginRequiredProvider.notifier).state = e.message;
    }

    return true;
  }

  Future<void> loginWithPassword({
    required String username,
    required String password,
  }) async {
    // Wait for any in-flight logout cleanup to finish before writing
    // new session data — prevents stale cleanup from wiping a fresh login.
    await _cleanupFuture;
    await _repository.loginWithPassword(username: username, password: password);
    ref.read(sessionExpiredProvider.notifier).state = null;
    ref.read(parallelLoginRequiredProvider.notifier).state = null;
    _resetEnforceStudentDataState();

    state = const AsyncData(true);
  }

  Future<void> loginWithGoogle() async {
    await _cleanupFuture;
    await _repository.loginWithGoogle();
    ref.read(sessionExpiredProvider.notifier).state = null;
    ref.read(parallelLoginRequiredProvider.notifier).state = null;
    _resetEnforceStudentDataState();

    state = const AsyncData(true);
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
    String? phone,
    String? countryCode,
    String? firstName,
    Map<String, Object> customFields = const {},
    Map<String, RegistrationUpload> uploads = const {},
    bool signInAfterRegistration = true,
  }) async {
    await _cleanupFuture;
    await _repository.register(
      username: username,
      email: email,
      password: password,
      phone: phone,
      countryCode: countryCode,
      firstName: firstName,
      customFields: customFields,
      uploads: uploads,
      signInAfterRegistration: signInAfterRegistration,
    );
    if (!signInAfterRegistration) return;
    ref.read(sessionExpiredProvider.notifier).state = null;
    ref.read(parallelLoginRequiredProvider.notifier).state = null;
    _resetEnforceStudentDataState();

    state = const AsyncData(true);
  }

  Future<void> verifyRegistration({
    required String username,
    required String code,
  }) => _repository.verifyRegistration(username: username, code: code);

  Future<void> generateOtp({
    required String phoneNumber,
    required String countryCode,
    String? email,
    OtpDeliveryChannel? channel,
  }) async {
    await _repository.generateOtp(
      phoneNumber: phoneNumber,
      countryCode: countryCode,
      email: email,
      channel: channel,
    );
  }

  Future<void> verifyOtp({
    required String otp,
    required String phoneNumber,
    String? email,
  }) async {
    await _cleanupFuture;
    await _repository.verifyOtp(
      otp: otp,
      phoneNumber: phoneNumber,
      email: email,
    );
    ref.read(sessionExpiredProvider.notifier).state = null;
    _resetEnforceStudentDataState();

    state = const AsyncData(true);
  }

  Future<void> logout() async {
    // Indicate that manual logout is in progress so in-flight requests that
    // fail with 401 during teardown do not trigger false-positive session expiry dialogs.
    ref.read(isLoggingOutProvider.notifier).state = true;
    try {
      // Assign _cleanupFuture before awaiting so any concurrent login call
      // (loginWithPassword, loginWithGoogle, etc.) that runs while cleanup is
      // in-flight will correctly gate on the real cleanup future — not a
      // resolved no-op — and won’t write new session data until cleanup is done.
      _cleanupFuture = _runCleanup();
      // Await cleanup before flipping state: the loading button on the sheet/
      // dialog stays visible for the full purge duration, and GoRouter only
      // redirects to Login once everything is wiped.
      await _cleanupFuture;
      state = const AsyncData(false);
    } finally {
      ref.read(isLoggingOutProvider.notifier).state = false;
      ref.read(sessionExpiredProvider.notifier).state = null;
      _resetEnforceStudentDataState();
    }
  }

  /// Deletes the authenticated user's account and clears local session state.
  Future<void> deleteAccount() async {
    ref.read(isLoggingOutProvider.notifier).state = true;
    try {
      await _repository.deleteAccount();
      _cleanupFuture = _runCleanup(callLogoutApi: false);
      await _cleanupFuture;
      state = const AsyncData(false);
    } finally {
      ref.read(isLoggingOutProvider.notifier).state = false;
      ref.read(sessionExpiredProvider.notifier).state = null;
      _resetEnforceStudentDataState();
    }
  }

  Future<void> _runCleanup({bool callLogoutApi = true}) async {
    try {
      try {
        await ref.read(webViewSessionServiceProvider).clearSession();
      } catch (e, stackTrace) {
        ref
            .read(sentryServiceProvider)
            .captureException(
              e,
              stackTrace: stackTrace,
              tags: const {'feature': 'webview_session_cleanup'},
            );
      }

      // Safety net: explicitly clear the user row to guarantee no stale data
      // leaks if the full purge fails.
      final userRepo = await ref.read(userRepositoryProvider.future);
      await userRepo.clearCurrentUser();

      final resetUseCase = await ref.read(appResetUseCaseProvider.future);
      await resetUseCase.execute();

      if (callLogoutApi) {
        await _repository.logout();
      } else {
        await _repository.clearLocalSession();
      }
      ref.read(stepUpAuthProvider.notifier).reset();
      _resetEnforceStudentDataState();

      // Clear the session-expired overlay before the state flip so the Login
      // screen never appears behind a stale session dialog.
      ref.read(sessionExpiredProvider.notifier).state = null;
    } catch (e, stackTrace) {
      // Even on failure, clear the session overlay so the user isn’t stuck.
      ref.read(sessionExpiredProvider.notifier).state = null;
      ref.read(stepUpAuthProvider.notifier).reset();
      _resetEnforceStudentDataState();
      ref
          .read(sentryServiceProvider)
          .captureException(
            e,
            stackTrace: stackTrace,
            level: AppErrorLevel.error,
          );
    }
  }

  Future<void> refreshProfileSafely() async {
    try {
      final userRepo = await ref.read(userRepositoryProvider.future);
      await userRepo.refreshProfile();
    } catch (e, stack) {
      ref
          .read(sentryServiceProvider)
          .captureException(
            e,
            stackTrace: stack,
            tags: const {'feature': 'profile_refresh'},
          );
    }
  }

  Future<void> logoutOtherDevices() async {
    await _repository.logoutOtherDevices();
    // Re-verify the session — if the restriction is cleared, mark as authenticated.
    await _repository.verifyLogin();

    await refreshProfileSafely();

    ref.read(parallelLoginRequiredProvider.notifier).state = null;
    state = const AsyncData(true);
  }
}

@Riverpod(keepAlive: true)
Stream<String?> userId(UserIdRef ref) async* {
  final db = await ref.watch(appDatabaseProvider.future);
  yield* db.select(db.usersTable).watchSingleOrNull().map((user) => user?.id);
}
