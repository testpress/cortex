import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';

import '../../screens/bookmarks/bookmarks_screen.dart';
import '../../screens/my_report_screen.dart';
import '../../screens/messages_screen.dart';
import '../../screens/student_notes_screen.dart';
import '../../screens/dashboard/qotd_screen.dart';
import '../../screens/live_streams/live_stream_list_screen.dart';

class GlobalRoutes {
  static List<RouteBase> storeRoutes(
    GlobalKey<NavigatorState> rootNavigatorKey,
  ) => [
    GoRoute(
      path: '/store',
      builder: (context, state) => const StorePage(),
      routes: [
        GoRoute(
          path: 'product/:slug',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final slug = state.pathParameters['slug']!;
            final extraProduct = state.extra is ProductDto
                ? state.extra as ProductDto
                : null;
            if (extraProduct != null) {
              return ProductDetailScreen(product: extraProduct);
            }
            return Consumer(
              builder: (context, ref, child) {
                final cachedProduct = ref
                    .read(storeRepositoryProvider)
                    .getCachedProductDetail(slug);
                final productAsync = ref.watch(productDetailProvider(slug));
                if (cachedProduct != null) {
                  return ProductDetailScreen(
                    product: productAsync.valueOrNull ?? cachedProduct,
                  );
                }
                return productAsync.when(
                  data: (product) => ProductDetailScreen(product: product),
                  loading: () => Container(
                    color: Design.of(context).colors.surface,
                    child: const Center(child: AppLoadingIndicator()),
                  ),
                  error: (e, _) {
                    final l10n = L10n.of(context);
                    return AppErrorView(
                      title: l10n.errorGenericTitle,
                      error: e,
                    );
                  },
                );
              },
            );
          },
        ),
      ],
    ),
  ];

  static List<RouteBase> infoRoutes(
    GlobalKey<NavigatorState> rootNavigatorKey,
  ) => [
    GoRoute(
      path: '/info',
      builder: (context, state) => const InfoPage(),
      routes: [
        GoRoute(
          path: 'course/:courseId/chapters',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final courseId = state.pathParameters['courseId']!;
            final parentId = state.uri.queryParameters['parentId'];
            return ChaptersListPage(
              courseId: courseId,
              parentId: parentId,
              onBack: () => context.pop(),
              basePath: '/info',
              showFilters: false,
            );
          },
          routes: [
            GoRoute(
              path: ':chapterId',
              parentNavigatorKey: rootNavigatorKey,
              builder: (context, state) {
                final courseId = state.pathParameters['courseId']!;
                final chapterId = state.pathParameters['chapterId']!;
                return ChapterDetailPage(
                  courseId: courseId,
                  chapterId: chapterId,
                  onBack: () => context.pop(),
                  onLessonClick: (lesson) =>
                      context.push('/info/lesson/${lesson.id}'),
                  showFilters: false,
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: 'lesson/:id',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return Consumer(
              builder: (context, ref, child) {
                final lessonAsync = ref.watch(lessonDetailProvider(id));
                return lessonAsync.when(
                  data: (lesson) {
                    if (lesson == null) {
                      final l10n = L10n.of(context);
                      return AppErrorView(
                        title: l10n.errorGenericTitle,
                        message: l10n.chapterNotFound,
                      );
                    }
                    return LessonDetailOrchestrator(
                      lesson: lesson,
                      onNext: lesson.nextContentId != null
                          ? () => context.pushReplacement(
                              '/info/lesson/${lesson.nextContentId}',
                            )
                          : null,
                      onPrevious: lesson.previousContentId != null
                          ? () => context.pushReplacement(
                              '/info/lesson/${lesson.previousContentId}',
                            )
                          : null,
                    );
                  },
                  loading: () => Container(
                    color: Design.of(context).colors.surface,
                    child: const Center(child: AppLoadingIndicator()),
                  ),
                  error: (e, _) {
                    final l10n = L10n.of(context);
                    return AppErrorView(
                      title: l10n.errorGenericTitle,
                      error: e,
                    );
                  },
                );
              },
            );
          },
        ),
      ],
    ),
  ];

  static List<RouteBase> immersiveRoutes(
    GlobalKey<NavigatorState> rootNavigatorKey,
  ) => [
    GoRoute(
      path: '/my-report',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const MyReportScreen(),
    ),
    GoRoute(
      path: '/messages',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const MessagesScreen(),
    ),
    GoRoute(
      path: '/student-notes',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const StudentNotesScreen(),
    ),
    GoRoute(
      path: '/qotd',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const QotdScreen(),
    ),
    GoRoute(
      path: '/typography-gallery',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const TypographyGalleryScreen(),
    ),
    GoRoute(
      path: '/downloads',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final tab = state.uri.queryParameters['tab'];
        return DownloadsScreen(
          initialTab: tab == 'attachments' ? DownloadType.attachment : null,
        );
      },
    ),
    GoRoute(
      path: '/bookmarks',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const BookmarksScreen(),
    ),
    GoRoute(
      path: '/my-results',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const BPElearnMyResultsScreen(),
    ),
    GoRoute(
      path: '/brilliant-pala/announcements',
      parentNavigatorKey: rootNavigatorKey,
      redirect: (context, state) =>
          AppConfig.showBrilliantPalaAnnouncements ? null : '/home',
      builder: (context, state) => const AnnouncementsScreen(),
    ),
    GoRoute(
      path: '/live-classes',
      parentNavigatorKey: rootNavigatorKey,
      redirect: (context, state) =>
          AppConfig.enableLiveClasses ? null : '/home',
      builder: (context, state) => const LiveStreamListScreen(),
    ),
    GoRoute(
      path: '/live-classes/:id',
      parentNavigatorKey: rootNavigatorKey,
      redirect: (context, state) =>
          AppConfig.enableLiveClasses ? null : '/home',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return Consumer(
          builder: (context, ref, child) {
            final lessonAsync = ref.watch(liveClassDetailProvider(id));
            return lessonAsync.when(
              data: (lesson) {
                if (lesson == null) {
                  return Container(
                    color: Design.of(context).colors.surface,
                    child: const Center(child: AppLoadingIndicator()),
                  );
                }
                return LessonDetailOrchestrator(lesson: lesson);
              },
              loading: () => Container(
                color: Design.of(context).colors.surface,
                child: const Center(child: AppLoadingIndicator()),
              ),
              error: (e, _) => AppErrorView(error: e),
            );
          },
        );
      },
    ),
  ];
}
