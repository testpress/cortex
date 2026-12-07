import 'dart:async';
import 'package:core/data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../navigation/app_router.dart';
import '../navigation/bootstrap_provider.dart';

/// Routes background_downloader notification taps to the in-app Downloads
/// screen when the user is authenticated.
final downloadNotificationRouterProvider = Provider<void>((ref) {
  final downloadsService = ref.watch(downloadsServiceProvider);

  void navigateToDownloads() {
    if (ref.read(bootstrapProvider) != BootstrapState.authenticated) return;
    final router = ref.read(goRouterProvider);
    final config = router.routerDelegate.currentConfiguration;
    final lastMatch = config.matches.lastOrNull;
    if (lastMatch != null && lastMatch.matchedLocation == '/downloads') {
      if (config.uri.queryParameters['tab'] != 'attachments') {
        router.pushReplacement('/downloads?tab=attachments');
      }
      return;
    }
    router.push('/downloads?tab=attachments');
  }

  final sub = downloadsService.notificationTaps.listen((_) {
    navigateToDownloads();
  });

  // Flush any cold-start notification tap once bootstrap reaches authenticated.
  ref.listen<BootstrapState>(bootstrapProvider, (_, next) {
    if (next == BootstrapState.authenticated &&
        downloadsService.consumePendingNotificationTap() != null) {
      navigateToDownloads();
    }
  });

  // Clear stale pending taps when the user logs out.
  ref.listen(authProvider, (previous, next) {
    final wasLoggedIn = previous?.valueOrNull ?? false;
    final isLoggedIn = next.valueOrNull ?? false;
    if (wasLoggedIn && !isLoggedIn) {
      downloadsService.clearPendingNotificationTap();
    }
  });

  // Handle the case where bootstrap is already authenticated at subscription time.
  if (ref.read(bootstrapProvider) == BootstrapState.authenticated &&
      downloadsService.consumePendingNotificationTap() != null) {
    scheduleMicrotask(navigateToDownloads);
  }

  ref.onDispose(sub.cancel);
});
