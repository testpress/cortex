import 'dart:async';
import 'package:core/data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../navigation/app_router.dart';
import '../navigation/bootstrap_provider.dart';

/// Routes background_downloader notification taps to the corresponding
/// lesson/content screen when available, falling back to the Downloads screen.
final downloadNotificationRouterProvider = Provider<void>((ref) {
  final downloadsService = ref.watch(downloadsServiceProvider);
  var isDisposed = false;

  String? extractLessonIdFromTaskId(String taskId) {
    if (taskId.startsWith('pdf_') && !taskId.startsWith('pdf_temp_')) {
      final id = taskId.substring(4);
      return id.isNotEmpty ? id : null;
    }
    if (taskId.startsWith('att_')) {
      final id = taskId.substring(4);
      return id.isNotEmpty ? id : null;
    }
    return null;
  }

  Future<String?> resolveLessonId(DownloadNotificationTap tap) async {
    if (tap.taskId.isNotEmpty) {
      try {
        final repo = await ref.read(downloadsRepositoryProvider.future);
        final item = await repo.getDownloadByTaskId(tap.taskId);
        if (item != null && item.id.isNotEmpty) {
          return item.id;
        }
      } catch (_) {
        // Fall back to taskId prefix or Downloads screen when DB lookup fails.
      }
      return extractLessonIdFromTaskId(tap.taskId);
    }
    return null;
  }

  void navigateToDownloads() {
    if (isDisposed ||
        ref.read(bootstrapProvider) != BootstrapState.authenticated) {
      return;
    }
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

  Future<void> handleTapNavigation(DownloadNotificationTap tap) async {
    if (isDisposed ||
        ref.read(bootstrapProvider) != BootstrapState.authenticated) {
      return;
    }

    final lessonId = await resolveLessonId(tap);
    if (isDisposed ||
        ref.read(bootstrapProvider) != BootstrapState.authenticated) {
      return;
    }

    if (lessonId != null) {
      final router = ref.read(goRouterProvider);
      final targetPath = '/study/lesson/$lessonId';
      final lastMatch =
          router.routerDelegate.currentConfiguration.matches.lastOrNull;
      if (lastMatch != null && lastMatch.matchedLocation == targetPath) return;
      router.push(targetPath);
      return;
    }

    navigateToDownloads();
  }

  final sub = downloadsService.notificationTaps.listen((tap) {
    final state = ref.read(bootstrapProvider);
    if (state == BootstrapState.authenticated) {
      unawaited(handleTapNavigation(tap));
      return;
    }
    if (state == BootstrapState.loading) {
      downloadsService.bufferNotificationTap(tap);
      return;
    }
    downloadsService.clearPendingNotificationTap();
  });

  // Flush any cold-start notification tap once bootstrap reaches authenticated,
  // or discard it once bootstrap settles to a non-authenticated state.
  ref.listen<BootstrapState>(bootstrapProvider, (_, next) {
    if (next == BootstrapState.authenticated) {
      final pending = downloadsService.consumePendingNotificationTap();
      if (pending != null) {
        unawaited(handleTapNavigation(pending));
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
  if (ref.read(bootstrapProvider) == BootstrapState.authenticated) {
    final pending = downloadsService.consumePendingNotificationTap();
    if (pending != null) {
      scheduleMicrotask(() => handleTapNavigation(pending));
    }
  }

  ref.onDispose(() {
    isDisposed = true;
    sub.cancel();
  });
});
