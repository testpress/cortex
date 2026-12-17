import 'dart:async';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../navigation/app_router.dart';
import '../navigation/bootstrap_provider.dart';
import 'push_notification_service.dart';

/// Computes Java/Kotlin's 32-bit signed `String.hashCode()` so Android
/// notifications match `TPStreamsAndroidPlayer`'s `assetId.hashCode()`.
@visibleForTesting
int javaStringHashCode(String value) {
  var hash = 0;
  for (var i = 0; i < value.length; i++) {
    hash = (31 * hash + value.codeUnitAt(i)).toSigned(32);
  }
  return hash;
}

/// Routes background_downloader notification taps to the corresponding
/// lesson/content screen when available, falling back to the Downloads screen.
final downloadNotificationRouterProvider = Provider<void>((ref) {
  final downloadsService = ref.watch(downloadsServiceProvider);
  var isDisposed = false;
  final inFlightVideoIds = <String>{};

  String lessonDetailPath(String lessonId) => '/study/lesson/$lessonId';

  String? extractLessonIdFromTaskId(String taskId) {
    if (taskId.startsWith('pdf_') && !taskId.startsWith('pdf_temp_')) {
      final id = taskId.substring(4);
      return id.isNotEmpty ? id : null;
    }
    if (taskId.startsWith('att_')) {
      final id = taskId.substring(4);
      return id.isNotEmpty ? id : null;
    }
    if (taskId.startsWith('video_')) {
      final id = taskId.substring(6);
      return id.isNotEmpty ? id : null;
    }
    return null;
  }

  Future<String?> resolveLessonId(DownloadNotificationTap tap) async {
    if (tap.taskId.isNotEmpty) {
      // Video DownloadItem.id is the asset UUID, not lessonId; prefer video_ prefix.
      if (tap.taskId.startsWith('video_')) {
        return extractLessonIdFromTaskId(tap.taskId);
      }
      try {
        final repo = await ref.read(downloadsRepositoryProvider.future);
        final item = await repo.getDownloadByTaskId(tap.taskId);
        if (item != null && item.id.isNotEmpty) {
          return item.type == DownloadType.video
              ? extractLessonIdFromTaskId(item.taskId ?? '')
              : item.id;
        }
      } catch (e, st) {
        ref
            .read(sentryServiceProvider)
            .captureException(
              e,
              stackTrace: st,
              level: AppErrorLevel.warning,
              tags: {'action': 'resolveLessonId', 'taskId': tap.taskId},
            );
        // Fall back to taskId prefix or Downloads screen when DB lookup fails.
      }
      return extractLessonIdFromTaskId(tap.taskId);
    }
    return null;
  }

  void runWithMountedNavigator(void Function(GoRouter router) action) {
    if (isDisposed ||
        ref.read(bootstrapProvider) != BootstrapState.authenticated) {
      return;
    }
    final router = ref.read(goRouterProvider);
    if (router.routerDelegate.navigatorKey.currentState == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isDisposed ||
            ref.read(bootstrapProvider) != BootstrapState.authenticated) {
          return;
        }
        final deferredRouter = ref.read(goRouterProvider);
        if (deferredRouter.routerDelegate.navigatorKey.currentState == null) {
          return;
        }
        action(deferredRouter);
      });
      return;
    }
    action(router);
  }

  void navigateToDownloads() {
    runWithMountedNavigator((router) {
      final config = router.routerDelegate.currentConfiguration;
      final lastMatch = config.matches.lastOrNull;
      if (lastMatch != null && lastMatch.matchedLocation == '/downloads') {
        if (config.uri.queryParameters['tab'] != 'attachments') {
          router.pushReplacement('/downloads?tab=attachments');
        }
        return;
      }
      router.push('/downloads?tab=attachments');
    });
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
      runWithMountedNavigator((router) {
        // Matches study_routes.dart (AppRouteNames.lessonDetail: '/study/lesson/:id').
        final targetPath = lessonDetailPath(lessonId);
        final lastMatch =
            router.routerDelegate.currentConfiguration.matches.lastOrNull;
        if (lastMatch != null && lastMatch.matchedLocation == targetPath) {
          return;
        }
        router.push(targetPath);
      });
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

  // TPSDownloadService passes null PendingIntent on Android, so post a
  // tappable local notification when an in-flight video download completes.
  final videoSub = downloadsService.downloadsStream.listen((items) {
    if (isDisposed) return;
    for (final item in items) {
      if (item.status == DownloadStatus.downloading ||
          item.status == DownloadStatus.paused) {
        inFlightVideoIds.add(item.id);
      } else if (item.status == DownloadStatus.completed &&
          inFlightVideoIds.remove(item.id)) {
        final taskId = item.taskId;
        final lessonId = taskId != null
            ? extractLessonIdFromTaskId(taskId)
            : null;
        final payload = lessonId != null
            ? lessonDetailPath(lessonId)
            : '/downloads?tab=video';
        unawaited(
          ref
              .read(pushNotificationServiceProvider)
              .showDownloadCompleteNotification(
                title: item.title,
                payload: payload,
                notificationId: javaStringHashCode(item.id),
              ),
        );
      } else if (item.status == DownloadStatus.error) {
        inFlightVideoIds.remove(item.id);
      }
    }
  });

  // Handle the case where bootstrap is already authenticated at subscription time.
  if (ref.read(bootstrapProvider) == BootstrapState.authenticated) {
    final pending = downloadsService.consumePendingNotificationTap();
    if (pending != null) {
      scheduleMicrotask(() {
        if (!isDisposed) handleTapNavigation(pending);
      });
    }
  }

  ref.onDispose(() {
    isDisposed = true;
    sub.cancel();
    videoSub.cancel();
  });
});
