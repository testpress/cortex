import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:courses/courses.dart';
import 'package:exams/exams.dart';
import '../../widgets/christmas_decorations.dart';
import '../../widgets/study_course_snow.dart';
import 'exams_routes.dart';

class StudyRoutes {
  static List<RouteBase> routes(GlobalKey<NavigatorState> rootNavigatorKey) => [
    GoRoute(
      name: AppRouteNames.study,
      path: '/study',
      builder: (context, state) => Consumer(
        builder: (context, ref, child) {
          final showSnow = ref.watch(christmasDecorationsActiveProvider);
          return StudyScreen(
            firstCourseCardBuilder: (context, card) =>
                ChristmasSnowTrimCard(showSnow: showSnow, child: card),
          );
        },
      ),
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
                  onLessonClick: (lesson) => LessonRouter.navigateToLesson(
                    context,
                    id: lesson.id,
                    type: lesson.type,
                    extra: lesson,
                  ),
                );
              },
            ),
          ],
        ),
        GoRoute(
          name: AppRouteNames.lessonDetail,
          path: 'lesson/:id',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            final extraLesson = state.extra is LessonDto
                ? state.extra as LessonDto
                : null;
            return Consumer(
              builder: (context, ref, child) {
                final lessonAsync = ref.watch(lessonDetailProvider(id));
                final detailLesson = lessonAsync.valueOrNull;
                final activeLesson = detailLesson != null
                    ? (extraLesson?.isFreePreview == true &&
                              !detailLesson.isFreePreview
                          ? detailLesson.copyWith(isFreePreview: true)
                          : detailLesson)
                    : extraLesson;

                if (activeLesson != null) {
                  final isPreview =
                      state.uri.queryParameters['preview'] == 'true' &&
                      activeLesson.isFreePreview;
                  return _LessonRedirector(
                    lesson: activeLesson,
                    child: LessonDetailOrchestrator(
                      lesson: activeLesson,
                      error: lessonAsync.hasError ? lessonAsync.error : null,
                      onRetry: () async {
                        final repo = await ref.read(
                          courseRepositoryProvider.future,
                        );
                        await repo.refreshLesson(id);
                        ref.invalidate(lessonDetailProvider(id));
                      },
                      enableBookmarks: !isPreview,
                      enableCompletion: !isPreview,
                      enableDownloads: !isPreview,
                      enableHelpdesk: !isPreview,
                      onNext: (!isPreview && activeLesson.nextContentId != null)
                          ? () => context.pushReplacement(
                              '/study/lesson/${activeLesson.nextContentId}',
                            )
                          : null,
                      onPrevious:
                          (!isPreview && activeLesson.previousContentId != null)
                          ? () => context.pushReplacement(
                              '/study/lesson/${activeLesson.previousContentId}',
                            )
                          : null,
                    ),
                  );
                }

                return lessonAsync.when(
                  data: (lesson) {
                    if (lesson == null) {
                      return Center(
                        child: AppText.body(
                          L10n.of(context).lessonNotFound,
                          color: Design.of(context).colors.textSecondary,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  loading: () => Container(
                    color: Design.of(context).colors.surface,
                    child: const Center(child: AppLoadingIndicator()),
                  ),
                  error: (error, _) {
                    return AppErrorView(
                      error: error,
                      onRetry: () async {
                        final repo = await ref.read(
                          courseRepositoryProvider.future,
                        );
                        await repo.refreshLesson(id);
                        ref.invalidate(lessonDetailProvider(id));
                      },
                    );
                  },
                );
              },
            );
          },
        ),
        GoRoute(
          name: AppRouteNames.videoDetail,
          path: 'video/:id',
          redirect: (context, state) =>
              '/study/lesson/${state.pathParameters['id']}',
        ),
        GoRoute(
          name: AppRouteNames.testDetail,
          path: 'test/:id',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            final extra = state.extra;
            final lesson = extra is LessonDto ? extra : null;
            final isOffline =
                AppConfig.enableOfflineExams &&
                state.uri.queryParameters['isOffline'] == 'true';
            return ExamPrescreen(
              testId: id,
              lesson: lesson,
              isOfflineOnly: isOffline,
              onClose: () => context.pop(),
              onStartAttempt:
                  (
                    isQuizMode, {
                    bool isPartial = false,
                    bool isOffline = false,
                  }) async {
                    await context.push(
                      '/study/test/$id/player?isQuizMode=$isQuizMode&isPartial=$isPartial&isOffline=$isOffline',
                      extra: lesson,
                    );
                  },
            );
          },
          routes: [
            GoRoute(
              path: 'player',
              parentNavigatorKey: rootNavigatorKey,
              builder: (context, state) {
                final id = state.pathParameters['id']!;
                final extra = state.extra;
                final lesson = extra is LessonDto ? extra : null;
                final isQuizMode =
                    state.uri.queryParameters['isQuizMode'] == 'true';
                final isPartial =
                    state.uri.queryParameters['isPartial'] == 'true';
                final isOffline =
                    AppConfig.enableOfflineExams &&
                    state.uri.queryParameters['isOffline'] == 'true';
                return TestDetailScreen(
                  testId: id,
                  lesson: lesson,
                  isQuizMode: isQuizMode,
                  isPartial: isPartial,
                  isOfflineMode: isOffline,
                  onClose: () => context.pop(),
                );
              },
            ),
            ..._buildReviewRoutes(rootNavigatorKey),
          ],
        ),
        GoRoute(
          name: AppRouteNames.assessmentDetail,
          path: 'assessment/:id',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            final extra = state.extra;
            final lesson = extra is LessonDto ? extra : null;
            final isOffline =
                AppConfig.enableOfflineExams &&
                state.uri.queryParameters['isOffline'] == 'true';
            return ExamPrescreen(
              testId: id,
              lesson: lesson,
              isOfflineOnly: isOffline,
              onClose: () => context.pop(),
              onStartAttempt:
                  (
                    isQuizMode, {
                    bool isPartial = false,
                    bool isOffline = false,
                  }) async {
                    await context.push(
                      '/study/assessment/$id/player?isQuizMode=$isQuizMode&isPartial=$isPartial&isOffline=$isOffline',
                      extra: lesson,
                    );
                  },
            );
          },
          routes: [
            GoRoute(
              path: 'player',
              parentNavigatorKey: rootNavigatorKey,
              builder: (context, state) {
                final id = state.pathParameters['id']!;
                final extra = state.extra;
                final lesson = extra is LessonDto ? extra : null;
                return AssessmentDetailScreen(
                  assessmentId: id,
                  lesson: lesson,
                  isPartial: state.uri.queryParameters['isPartial'] == 'true',
                  onClose: () => context.pop(),
                );
              },
            ),
            ..._buildReviewRoutes(rootNavigatorKey),
          ],
        ),
      ],
    ),
  ];
}

List<RouteBase> _buildReviewRoutes(GlobalKey<NavigatorState> rootNavigatorKey) {
  return [
    GoRoute(
      path: 'review-analytics',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        final payload = state.extra as ReviewRoutePayload?;
        return ReviewAnalyticsScreen(
          testId: id,
          assessmentTitle:
              payload?.assessmentTitle ?? payload?.exam?.title ?? '',
          questions: payload?.questions ?? const <QuestionDto>[],
          attemptStates: payload?.attemptStates ?? const <String, AnswerDto>{},
          attempt: payload?.attempt,
          exam: payload?.exam,
          onBack: () => context.pop(),
        );
      },
      routes: [
        ExamsRoutes.timeAnalyticsRoute(rootNavigatorKey),
        GoRoute(
          path: 'subject-performance',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final payload = state.extra as ReviewRoutePayload?;
            return ReviewSubjectPerformanceScreen(
              assessmentTitle:
                  payload?.assessmentTitle ?? payload?.exam?.title ?? '',
              questions: payload?.questions ?? const <QuestionDto>[],
              attemptStates:
                  payload?.attemptStates ?? const <String, AnswerDto>{},
              attempt: payload?.attempt,
              exam: payload?.exam,
              onBack: () => context.pop(),
            );
          },
        ),
      ],
    ),
    GoRoute(
      path: 'review-answers',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final payload = state.extra as ReviewRoutePayload?;
        return ReviewAnswerDetailScreen(
          assessmentTitle:
              payload?.assessmentTitle ?? payload?.exam?.title ?? '',
          questions: payload?.questions ?? const <QuestionDto>[],
          attemptStates: payload?.attemptStates ?? const <String, AnswerDto>{},
          attempt: payload?.attempt,
          exam: payload?.exam,
          onBack: () => context.pop(),
        );
      },
    ),
  ];
}

/// An internal widget to handle redirects for specific lesson types.
class _LessonRedirector extends StatefulWidget {
  final LessonDto lesson;
  final Widget child;

  const _LessonRedirector({required this.lesson, required this.child});

  @override
  State<_LessonRedirector> createState() => _LessonRedirectorState();
}

class _LessonRedirectorState extends State<_LessonRedirector> {
  @override
  void initState() {
    super.initState();
    _checkRedirect();
  }

  @override
  void didUpdateWidget(_LessonRedirector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.lesson.id != oldWidget.lesson.id) {
      _checkRedirect();
    }
  }

  void _checkRedirect() {
    if (widget.lesson.type == LessonType.test) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.pushReplacement(
            '/study/test/${widget.lesson.id}',
            extra: widget.lesson,
          );
        }
      });
    } else if (widget.lesson.type == LessonType.assessment) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.pushReplacement(
            '/study/assessment/${widget.lesson.id}',
            extra: widget.lesson,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
