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

  final sub = downloadsService.notificationTaps.listen((type) {
    final state = ref.read(bootstrapProvider);
    if (state == BootstrapState.authenticated) {
      navigateToDownloads();
      return;
    }
    if (state == BootstrapState.loading) {
      downloadsService.bufferNotificationTap(type);
      return;
    }
    downloadsService.clearPendingNotificationTap();
  });

  // Flush any cold-start notification tap once bootstrap reaches authenticated,
  // or discard it once bootstrap settles to a non-authenticated state.
  ref.listen<BootstrapState>(bootstrapProvider, (_, next) {
    if (next == BootstrapState.authenticated) {
      if (downloadsService.consumePendingNotificationTap() != null) {
        navigateToDownloads();
      }
    } else if (next != BootstrapState.loading) {
      downloadsService.clearPendingNotificationTap();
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
