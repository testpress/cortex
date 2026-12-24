import 'dart:developer' as dev;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import '../deep_link_handler.dart';

/// Top-level routes that intercept external web URLs / Android App Links and
/// redirect them to the appropriate internal destination using [DeepLinkHandler].
class DeepLinkRoutes {
  static const List<String> paths = [
    // 1. Lessons & Chapter contents (Lecture, Video, PDF, Notes, Exam content)
    '/courses/:courseId/contents/:id',
    '/exams/chapter_content/:id',
    '/chapters/:chapterId/:id',

    // 2. Course modules (Chapters) & Course hierarchy
    '/courses/:courseId/chapters/:chapterId',
    '/courses/:courseId/chapters',
    '/courses/:courseId/:chapterId/:id',
    '/courses/:courseId',
    '/courses',
    '/chapters',
    '/chapters/:chapterId',
    '/study/course/:courseId',

    // 3. Learn aliases for courses & hierarchy
    '/learn/:courseId/chapters/:chapterId',
    '/learn/:courseId/contents/:id',
    '/learn/:courseId/chapters',
    '/learn/:courseId',
    '/learn',

    // 4. Store & Products
    '/products/:slug',
    '/products',

    // 5. Posts & Announcements (Blog posts)
    '/posts/:slug',
    '/p/:slug',
    '/posts',
    '/p',

    // 6. Dashboard / Home aliases
    '/dashboard',
    '/leaderboard',

    // 7. Discussions & Forum
    '/discussions/forum/posts/:slug',
    '/discussions/doubts/:id',
    '/discussions/doubts',
    '/discussions/forum',
    '/discussions',

    // 8. Authentication web aliases
    '/otp_login',
    '/password/reset',
    '/password/reset/:pathMatch(.*)',

    // 9. Exams web aliases
    '/exams/available',
    '/exams/upcoming',
    '/exams/history',

    // 10. Profile web aliases
    '/user',
    '/user/:sub',
  ];

  static String? _resolveAppHost(BuildContext context) {
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      return DeepLinkHandler.extractAppHost(
        container.read(instituteSettingsProvider),
      );
    } on StateError {
      // Fall back to build-time/platform hosts when router is outside ProviderScope.
      return null;
    } catch (error, stackTrace) {
      dev.log(
        'Failed to resolve app host',
        name: 'deep_link_routes',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  static List<RouteBase> get routes => paths
      .map(
        (path) => GoRoute(
          path: path,
          redirect: (context, state) => DeepLinkHandler.resolve(
            state.uri.toString(),
            appHost: _resolveAppHost(context),
          ),
        ),
      )
      .toList();
}
