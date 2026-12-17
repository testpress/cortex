import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/course_detail_provider.dart';
import '../providers/course_list_provider.dart';
import '../providers/filtered_lessons_provider.dart';
import '../widgets/chapters_filter_tab_bar.dart';
import '../widgets/chapter_curriculum_item.dart';
import '../widgets/curriculum_header.dart';
import '../widgets/lesson_list_item.dart';
import '../widgets/chapters_filter_rules.dart';
import 'course_enrollment_screen.dart';

/// Screen displaying the full curriculum (chapters and lessons) of a course.
class ChaptersListPage extends ConsumerStatefulWidget {
  const ChaptersListPage({
    super.key,
    required this.courseId,
    this.parentId,
    this.isLeaf = false,
    this.onBack,
    this.showFilters = true,
    this.basePath = '/study',
  });

  final String courseId;
  final String? parentId;
  final bool isLeaf;
  final VoidCallback? onBack;
  final bool showFilters;
  final String basePath;

  @override
  ConsumerState<ChaptersListPage> createState() => _ChaptersListPageState();
}

class _ChaptersListPageState extends ConsumerState<ChaptersListPage> {
  static const _searchDebounceDuration = Duration(milliseconds: 300);

  CurriculumFilter? _activeFilter;
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;
  Timer? _searchDebounce;
  String _searchQuery = '';
  bool _hasRedirected = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _searchController = TextEditingController();
  }

  bool get _isSearching => widget.showFilters && _searchQuery.isNotEmpty;

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200) {
      final type = _apiTypeForFilter(_resolvedActiveFilter);
      if (_isSearching) {
        ref
            .read(folderContentSearchProvider(
              widget.courseId,
              chapterId: widget.parentId,
              type: type,
              query: _searchQuery,
            ).notifier)
            .fetchNextPage();
      } else {
        ref
            .read(filteredLessonsProvider(
              widget.courseId,
              chapterId: widget.parentId,
              type: type,
            ).notifier)
            .fetchNextPage();
      }
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      if (_searchQuery.isNotEmpty) {
        setState(() {
          _searchQuery = '';
        });
      }
      return;
    }

    _searchDebounce = Timer(_searchDebounceDuration, () {
      if (!mounted) return;
      if (_searchQuery != trimmed) {
        setState(() {
          _searchQuery = trimmed;
        });
      }
    });
  }

  void _onSearchSubmitted(String value) {
    _searchDebounce?.cancel();
    final trimmed = value.trim();
    if (_searchQuery != trimmed) {
      setState(() {
        _searchQuery = trimmed;
      });
    }
  }

  void _onSearchCleared() {
    _searchDebounce?.cancel();
    if (_searchQuery.isNotEmpty) {
      setState(() {
        _searchQuery = '';
      });
    }
  }

  CurriculumFilter? get _resolvedActiveFilter {
    final visibleFilters = ChaptersFilterRules.getVisibleFilters();
    return _activeFilter != null && !visibleFilters.contains(_activeFilter)
        ? null
        : _activeFilter;
  }

  void _onFilterChanged(CurriculumFilter? filter) {
    setState(() {
      _activeFilter = filter;
    });
  }

  String? _apiTypeForFilter(CurriculumFilter? filter) {
    if (filter == null || filter == CurriculumFilter.all) return null;
    // Note: The remote API natively groups subtypes for 'notes' and 'attachment'.
    // Fetching type=notes returns both standard notes and embedContent (HTML with iframes).
    // Fetching type=attachment returns standard attachments.
    // Fetching type=pdf returns pdfs.
    return filter.name;
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _redirectToEnrollment(CourseDto course) {
    if (_hasRedirected || course.externalContentLink == null) return;
    _hasRedirected = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pushReplacement(
          AppRoute(
            page: CourseEnrollmentScreen(
              url: course.externalContentLink!,
              title: course.enrollmentTitle,
            ),
          ),
        );
      }
    });
  }

  Widget _buildStickyHeader({
    required DesignConfig design,
    required AppLocalizations l10n,
    required String courseTitle,
    required int chapterCount,
    required CurriculumFilter? activeFilter,
    required List<CurriculumFilter> visibleFilters,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: design.colors.card,
        border: Border(
          bottom: BorderSide(color: design.colors.border, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CurriculumHeader(
            courseTitle: courseTitle,
            chapterCount: chapterCount,
            onBack: widget.onBack,
          ),
          if (widget.showFilters) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                design.spacing.md,
                0,
                design.spacing.md,
                design.spacing.sm,
              ),
              child: AppSearchBar(
                controller: _searchController,
                hintText: l10n.courseFolderSearchHint,
                onChanged: _onSearchChanged,
                onSubmitted: _onSearchSubmitted,
                onClear: _onSearchCleared,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: design.spacing.sm),
              child: ChaptersFilterTabBar(
                activeFilter: activeFilter,
                onFilterChanged: _onFilterChanged,
                visibleFilters: visibleFilters,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final visibleFilters = ChaptersFilterRules.getVisibleFilters();
    final activeFilter = _resolvedActiveFilter;

    final chaptersAsync = ref.watch(
      subChaptersProvider(widget.courseId, widget.parentId),
    );
    final courseAsync = ref.watch(courseDetailProvider(widget.courseId));
    final course = courseAsync.maybeWhen(
      data: (c) => c,
      orElse: () => null,
    );

    if (course != null && course.requiresExternalRegistration) {
      _redirectToEnrollment(course);
      return Container(
        color: design.colors.canvas,
        child: const Center(
          child: AppLoadingIndicator(),
        ),
      );
    }

    return Container(
      color: design.colors.canvas,
      child: chaptersAsync.when(
        data: (chapters) {
          // Show lessons when the route explicitly says this is a leaf,
          // a filter tab is active, or a search query is active.
          final isSearching = _isSearching;
          final showLessons =
              widget.isLeaf || activeFilter != null || isSearching;

          final lessons = <LessonDto>[];
          bool isLoadingFilter = false;
          bool isLoadingMore = false;
          Object? searchError;
          final type = _apiTypeForFilter(activeFilter);

          if (showLessons) {
            if (isSearching) {
              final searchState = ref.watch(folderContentSearchProvider(
                widget.courseId,
                chapterId: widget.parentId,
                type: type,
                query: _searchQuery,
              ));
              lessons.addAll(searchState.lessons);
              isLoadingFilter = searchState.isLoading;
              isLoadingMore = searchState.isLoadingMore;
              searchError = searchState.error;
            } else {
              final allFilterState = ref.watch(filteredLessonsProvider(
                widget.courseId,
                chapterId: widget.parentId,
                type: null,
              ));

              final filterState = ref.watch(filteredLessonsProvider(
                widget.courseId,
                chapterId: widget.parentId,
                type: type,
              ));

              // Optimistic UI: If the specific filter is loading and has no data yet,
              // fallback to the 'All' tab's cached data to prevent skeleton flickering.
              if (filterState.lessons.isEmpty &&
                  filterState.isLoading &&
                  type != null) {
                lessons.addAll(allFilterState.lessons);
                isLoadingFilter =
                    false; // Hide skeleton since we have optimistic data
              } else {
                lessons.addAll(filterState.lessons);
                isLoadingFilter = filterState.isLoading;
              }
              isLoadingMore = filterState.isLoadingMore;
            }
          }

          final filteredLessons =
              activeFilter == null || activeFilter == CurriculumFilter.all
                  ? lessons
                  : lessons.where((l) {
                      final targetTypes = switch (activeFilter) {
                        CurriculumFilter.video => [LessonType.video],
                        CurriculumFilter.pdf => [LessonType.pdf],
                        CurriculumFilter.attachment => [LessonType.attachment],
                        CurriculumFilter.assessment => [LessonType.assessment],
                        CurriculumFilter.test => [LessonType.test],
                        CurriculumFilter.all => const <LessonType>[],
                      };
                      return targetTypes.contains(l.type);
                    }).toList();

          // Show chapters pane whenever we are not in leaf/filter mode,
          // even if the chapters list is temporarily empty (e.g. DB wipe).
          final showChapters = !showLessons;
          String headerTitle = course?.title ?? 'Curriculum';

          return Column(
            children: [
              _buildStickyHeader(
                design: design,
                l10n: l10n,
                courseTitle: headerTitle,
                chapterCount: chapters.length,
                activeFilter: activeFilter,
                visibleFilters: visibleFilters,
              ),
              Expanded(
                child: AppRefreshIndicator(
                  semanticsLabel: l10n.pullToRefresh,
                  onRefresh: () async {
                    try {
                      if (isSearching) {
                        await ref
                            .read(folderContentSearchProvider(
                              widget.courseId,
                              chapterId: widget.parentId,
                              type: type,
                              query: _searchQuery,
                            ).notifier)
                            .refresh();
                      } else if (showChapters) {
                        final repo =
                            await ref.read(courseRepositoryProvider.future);
                        // Await the network call directly so the pull-to-refresh
                        // spinner stays visible until it completes.
                        await repo.refreshChapters(widget.courseId,
                            parentId: widget.parentId);
                      } else {
                        final type = _apiTypeForFilter(activeFilter);
                        // Await the custom refresh method on the provider which
                        // fetches page 1 without dropping the existing cache.
                        await ref
                            .read(filteredLessonsProvider(
                              widget.courseId,
                              chapterId: widget.parentId,
                              type: type,
                            ).notifier)
                            .refresh();
                      }
                    } catch (_) {
                      if (!context.mounted) return;
                      AppToast.show(
                        context,
                        message: l10n.refreshFailed,
                        isError: true,
                      );
                    }
                  },
                  child: showChapters
                      ? AppScroll(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: design.spacing.md,
                            vertical: design.spacing.md,
                          ),
                          children: [
                            ...chapters.asMap().entries.map((entry) {
                              final chapter = entry.value;
                              return ChapterCurriculumItem(
                                chapter: chapter,
                                index: entry.key,
                                onTap: () {
                                  if (chapter.isLeaf) {
                                    context.push(
                                      '${widget.basePath}/course/${widget.courseId}/chapters/${chapter.id}',
                                    );
                                  } else {
                                    context.push(
                                      '${widget.basePath}/course/${widget.courseId}/chapters?parentId=${chapter.id}',
                                    );
                                  }
                                },
                              );
                            }),
                            const SizedBox(height: 80),
                          ],
                        )
                      : (isLoadingFilter || isLoadingMore) &&
                              filteredLessons.isEmpty
                          ? ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: design.spacing.md,
                                vertical: design.spacing.md,
                              ),
                              itemCount: _skeletonLessons.length,
                              itemBuilder: (context, index) {
                                return LessonListItem(
                                  lesson: _skeletonLessons[index],
                                  isSkeleton: isLoadingFilter || isLoadingMore,
                                );
                              },
                            )
                          : isSearching &&
                                  searchError != null &&
                                  filteredLessons.isEmpty
                              ? AppErrorView(
                                  error: searchError,
                                  onRetry: () => ref
                                      .read(folderContentSearchProvider(
                                        widget.courseId,
                                        chapterId: widget.parentId,
                                        type: type,
                                        query: _searchQuery,
                                      ).notifier)
                                      .refresh(),
                                )
                              : filteredLessons.isEmpty
                                  ? CustomScrollView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(
                                        parent: BouncingScrollPhysics(),
                                      ),
                                      slivers: [
                                        SliverFillRemaining(
                                          hasScrollBody: false,
                                          child: Center(
                                            child: AppText.body(
                                              isSearching
                                                  ? l10n
                                                      .courseFolderSearchEmpty(
                                                          _searchQuery)
                                                  : l10n
                                                      .filterEmptyStateMessage(
                                                      widget.showFilters
                                                          ? (activeFilter
                                                                  ?.displayName(
                                                                      context) ??
                                                              l10n.labelContentsPlural)
                                                          : l10n.labelExams,
                                                    ),
                                              color:
                                                  design.colors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : ListView.builder(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(
                                        parent: BouncingScrollPhysics(),
                                      ),
                                      controller: _scrollController,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: design.spacing.md,
                                        vertical: design.spacing.md,
                                      ),
                                      itemCount: filteredLessons.length +
                                          (isLoadingMore || isLoadingFilter
                                              ? 1
                                              : 0),
                                      itemBuilder: (context, index) {
                                        if (index < filteredLessons.length) {
                                          final lesson = filteredLessons[index];
                                          return LessonListItem(
                                            lesson: lesson,
                                            onTap: () {
                                              final route =
                                                  switch (lesson.type) {
                                                LessonType.video ||
                                                LessonType.pdf ||
                                                LessonType.notes ||
                                                LessonType.embedContent ||
                                                LessonType.liveStream ||
                                                LessonType.videoConference ||
                                                LessonType.attachment ||
                                                LessonType.assignment =>
                                                  '${widget.basePath}/lesson/${lesson.id}',
                                                LessonType.assessment =>
                                                  '${widget.basePath}/assessment/${lesson.id}',
                                                LessonType.test =>
                                                  '${widget.basePath}/test/${lesson.id}',
                                                LessonType.unknown => null,
                                              };
                                              if (route != null) {
                                                context.push(route);
                                              }
                                            },
                                          );
                                        }
                                        return Padding(
                                          padding: EdgeInsets.only(
                                              bottom: design.spacing.md),
                                          child: LessonListItem(
                                            lesson: _skeletonLessons.first,
                                            isSkeleton: isLoadingMore ||
                                                isLoadingFilter,
                                          ),
                                        );
                                      },
                                    ),
                ),
              ),
            ],
          );
        },
        loading: () {
          final course = courseAsync.maybeWhen(
            data: (c) => c,
            orElse: () => null,
          );
          final headerTitle = course?.title ?? 'Curriculum';

          return Column(
            children: [
              _buildStickyHeader(
                design: design,
                l10n: l10n,
                courseTitle: headerTitle,
                chapterCount: 0,
                activeFilter: activeFilter,
                visibleFilters: visibleFilters,
              ),
              Expanded(
                child: AppScroll(
                  padding: EdgeInsets.symmetric(
                    horizontal: design.spacing.md,
                    vertical: design.spacing.md,
                  ),
                  children: [
                    ..._skeletonChapters.asMap().entries.map((entry) {
                      return ChapterCurriculumItem(
                        chapter: entry.value,
                        index: entry.key,
                        isSkeleton: chaptersAsync.isLoading,
                      );
                    }),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ],
          );
        },
        error: (error, _) {
          return AppErrorView(
            error: error,
            onRetry: () => ref.invalidate(
              subChaptersProvider(widget.courseId, widget.parentId),
            ),
          );
        },
      ),
    );
  }
}

final _skeletonChapters = List.generate(
  5,
  (index) => ChapterDto(
    id: 'skeleton-chapter-$index',
    courseId: 'skeleton-course-id',
    title: 'Loading course chapter title text',
    lessonCount: 4,
    assessmentCount: 2,
    orderIndex: index,
    isLeaf: true,
  ),
);

final _skeletonLessons = List.generate(
  5,
  (index) => LessonDto(
    id: 'skeleton-lesson-$index',
    chapterId: 'skeleton-chapter-0',
    title: 'Loading lesson title text content',
    chapterTitle: 'Loading chapter title text',
    type: LessonType.video,
    progressStatus: LessonProgressStatus.notStarted,
    isLocked: false,
    duration: '15 mins',
    orderIndex: index,
  ),
);
