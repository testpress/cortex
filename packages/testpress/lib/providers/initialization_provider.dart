import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:core/data/data.dart';
import 'package:core/core.dart';
import 'package:courses/courses.dart';
import 'push_notification_service.dart';
import 'download_notification_router.dart';

import 'dart:developer' as dev;

part 'initialization_provider.g.dart';

Map<String, dynamic> _settingsFailureContext(Object error) {
  return {
    'api_host': AppConfig.apiBaseUrl,
    'endpoint': ApiEndpoints.instituteSettings,
    'exception_type': error.runtimeType.toString(),
    'exception': _sanitizeDiagnosticText(error),
    if (error is ApiException) ...{
      'api_error_type': error.type.name,
      if (error.statusCode != null) 'status_code': error.statusCode,
      if (error.dioDiagnostics != null) ...{
        'dio_type': error.dioDiagnostics!.dioType,
        'request_uri': error.dioDiagnostics!.requestUri,
        if (error.dioDiagnostics!.redirectLocation != null)
          'redirect_location': error.dioDiagnostics!.redirectLocation,
        if (error.dioDiagnostics!.underlyingErrorType != null)
          'underlying_error_type': error.dioDiagnostics!.underlyingErrorType,
        if (error.dioDiagnostics!.underlyingErrorText != null)
          'underlying_error_text': _sanitizeDiagnosticText(
            error.dioDiagnostics!.underlyingErrorText!,
          ),
        if (error.dioDiagnostics!.dioMessage != null)
          'dio_message': _sanitizeDiagnosticText(
            error.dioDiagnostics!.dioMessage!,
          ),
        'follow_redirects': error.dioDiagnostics!.followRedirects,
        'max_redirects': error.dioDiagnostics!.maxRedirects,
        'response_type': error.dioDiagnostics!.responseType,
        'connect_timeout_ms': error.dioDiagnostics!.connectTimeoutMs,
        'send_timeout_ms': error.dioDiagnostics!.sendTimeoutMs,
        'receive_timeout_ms': error.dioDiagnostics!.receiveTimeoutMs,
        'request_header_names': error.dioDiagnostics!.requestHeaderNames,
        'response_header_names': error.dioDiagnostics!.responseHeaderNames,
      },
      if (error.error != null)
        'underlying_error': _sanitizeDiagnosticText(error.error!),
    },
  };
}

String _sanitizeDiagnosticText(Object value) {
  final sanitized = value.toString().replaceAll(
    RegExp(r'https?://[^\s]+'),
    '<redacted-url>',
  );
  return sanitized.length <= 500
      ? sanitized
      : '${sanitized.substring(0, 500)}…';
}

/// Provider that handles app-wide data initialization and refresh logic.
/// This prevents side effects within UI-driven data providers.
@Riverpod(keepAlive: true)
Future<void> appInitialization(AppInitializationRef ref) async {
  final userRepo = await ref.watch(userRepositoryProvider.future);

  // Settings can load concurrently with the remaining startup work, but Sentry
  // must be ready first or the first failure can be lost during initialization.
  try {
    await ref.read(sentryServiceProvider).initialize();
  } catch (e, stack) {
    dev.log(
      'Sentry initialization failed (diagnostics disabled)',
      error: e,
      stackTrace: stack,
    );
  }
  unawaited(ref.read(settingsInitializationProvider.future));

  // Initialize Firebase Core & Push Notifications (fails silently if google-services.json was missing)
  try {
    await ref.read(pushNotificationServiceProvider).initialize();
  } catch (e, stack) {
    dev.log(
      'Firebase initialization failed (notifications disabled)',
      error: e,
      stackTrace: stack,
    );
  }

  // Register background_downloader notification tap routing early for cold-start taps
  try {
    ref.read(downloadNotificationRouterProvider);
  } catch (e, stack) {
    dev.log(
      'Download notification router initialization failed',
      error: e,
      stackTrace: stack,
    );
  }

  // Ensure 3rd party SDKs (TPStreams, etc) are initialized via core
  await ref.watch(sdkInitializationProvider.future);

  // Initialize Institute Settings before launching UI (runs exactly once)
  try {
    await ref.watch(settingsInitializationProvider.future);
  } catch (_) {
    // Settings error on cold start without cache is handled reactively by bootstrapProvider & ConnectionErrorScreen
  }

  final isLoggedIn = ref.watch(authProvider).asData?.value ?? false;
  if (!isLoggedIn) {
    await ref.read(festiveCampaignProvider.notifier).clear();
    return;
  }

  final festiveNotifier = ref.read(festiveCampaignProvider.notifier);
  festiveNotifier.loadCached();
  unawaited(festiveNotifier.refresh(force: true));

  ref.read(appleIapRecoveryCoordinatorProvider);

  // Initialize core data in background
  try {
    // Refresh user profile to see what was recently updated
    await userRepo.refreshProfile();
  } catch (e, stack) {
    dev.log('App initialization failed', error: e, stackTrace: stack);
    ref
        .read(sentryServiceProvider)
        .captureException(e, stackTrace: stack, level: AppErrorLevel.fatal);

    // Support offline mode: only rethrow if this is a first launch (no cached data).
    final cachedProfile = await userRepo.getCurrentProfile();
    if (cachedProfile == null) {
      rethrow;
    }
  }
}

/// Coordinates Apple IAP startup recovery and invalidates store/course
/// entitlements when transactions are restored.
@Riverpod(keepAlive: true)
void appleIapRecoveryCoordinator(AppleIapRecoveryCoordinatorRef ref) {
  final isLoggedIn = ref.watch(authProvider).asData?.value ?? false;
  final isSupported = ref.watch(appleIapSupportedProvider);
  final appleIapEnabled =
      ref.watch(instituteSettingsProvider)?.appleIapEnabled ?? false;

  if (!isLoggedIn || !isSupported || !appleIapEnabled) {
    return;
  }

  ref.read(appleIapRecoveryControllerProvider.notifier).startListening();
  ref.listen<AppleIapRecoveryState>(appleIapRecoveryControllerProvider, (
    prev,
    next,
  ) {
    if (next.restoredEpoch > (prev?.restoredEpoch ?? 0)) {
      ref.read(storeRepositoryProvider).clearAll();
      ref.invalidate(storeProductsProvider);
      ref.invalidate(storeCategoriesProvider);
      ref.read(courseListProvider.notifier).refresh();
    }
  });
}

@Riverpod(keepAlive: true)
Future<void> settingsInitialization(SettingsInitializationRef ref) async {
  final settingsRepo = ref.read(instituteSettingsRepositoryProvider);
  final cached = await settingsRepo.loadSettings();
  if (cached != null) {
    ref.read(instituteSettingsProvider.notifier).state = cached;
    settingsRepo
        .refreshSettings()
        .then((fresh) {
          ref.read(instituteSettingsProvider.notifier).state = fresh;
        })
        .catchError((_) {});
  } else {
    try {
      final fresh = await settingsRepo.refreshSettings();
      ref.read(instituteSettingsProvider.notifier).state = fresh;
    } catch (e, stack) {
      dev.log('Settings initialization failed', error: e, stackTrace: stack);
      final failureContext = _settingsFailureContext(e);

      // Connection failures are normally filtered from Sentry as expected
      // offline conditions. Cold-start settings failures must always produce
      // one diagnostic event because they block first launch and can also be
      // caused by redirects, TLS failures, or release-only request differences.
      final sentry = ref.read(sentryServiceProvider);
      final diagnostics = e is ApiException ? e.dioDiagnostics : null;
      dev.log(
        'Cold-start settings request diagnostics: '
        'dio_type=${diagnostics?.dioType}, '
        'underlying_type=${diagnostics?.underlyingErrorType}, '
        'underlying_error=${_sanitizeDiagnosticText(diagnostics?.underlyingErrorText ?? e)}, '
        'request_uri=${diagnostics?.requestUri}, '
        'status_code=${e is ApiException ? e.statusCode : null}, '
        'follow_redirects=${diagnostics?.followRedirects}, '
        'response_type=${diagnostics?.responseType}',
        error: e,
        stackTrace: stack,
      );
      final diagnosticTags = <String, String>{
        'failure_stage': 'cold_start_settings',
        if (diagnostics != null) 'dio_type': diagnostics.dioType,
        if (diagnostics?.underlyingErrorType != null)
          'dio_underlying_type': diagnostics!.underlyingErrorType!,
        if (diagnostics?.underlyingErrorText != null)
          'dio_underlying_error': _sanitizeDiagnosticText(
            diagnostics!.underlyingErrorText!,
          ),
        if (diagnostics != null)
          'dio_follow_redirects': diagnostics.followRedirects.toString(),
        if (diagnostics?.responseType != null)
          'dio_response_type': diagnostics!.responseType,
      };
      await sentry.captureException(
        e,
        stackTrace: stack,
        level: AppErrorLevel.error,
        tags: diagnosticTags,
        contexts: {'settings_request': failureContext},
        bypassFilter: true,
      );
      rethrow;
    }
  }
}
