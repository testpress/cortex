import 'package:core/data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../repositories/course_repository.dart';
import 'course_list_provider.dart';

part 'filtered_lessons_provider.g.dart';

class FilteredLessonsState {
  static const _noError = Object();

  const FilteredLessonsState({
    required this.lessons,
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    this.error,
  });

  final List<LessonDto> lessons;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final Object? error;

  FilteredLessonsState copyWith({
    List<LessonDto>? lessons,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    Object? error = _noError,
  }) {
    return FilteredLessonsState(
      lessons: lessons ?? this.lessons,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: identical(error, _noError) ? this.error : error,
    );
  }
}

@riverpod
class FilteredLessons extends _$FilteredLessons {
  LessonPaginationController? _controller;

  @override
  FilteredLessonsState build(
    String courseId, {
    String? chapterId,
    String? type,
  }) {
    // Watch the repository FutureProvider and init subscriptions once ready.
    final repoAsync = ref.watch(courseRepositoryProvider);
    final repo = repoAsync.valueOrNull;
    if (repo == null) {
      return const FilteredLessonsState(
        lessons: [],
        isLoading: true,
        isLoadingMore: true,
        hasMore: true,
      );
    }

    _controller = repo.getFilteredLessonsController(
      courseId,
      chapterId: chapterId,
      type: type,
    );
    return _bindPaginationController(
      ref,
      _controller!,
      (updater) => state = updater(state),
    );
  }

  void fetchNextPage() {
    _controller?.fetchNextPage();
  }

  Future<void> refresh() async {
    if (_controller != null) {
      await _controller!.refresh();
    }
  }
}

class FolderContentSearchParams {
  const FolderContentSearchParams({
    required this.courseId,
    this.chapterId,
    this.type,
    required this.query,
  });

  final String courseId;
  final String? chapterId;
  final String? type;
  final String query;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FolderContentSearchParams &&
          runtimeType == other.runtimeType &&
          courseId == other.courseId &&
          chapterId == other.chapterId &&
          type == other.type &&
          query == other.query;

  @override
  int get hashCode => Object.hash(courseId, chapterId, type, query);
}

final folderContentSearchProvider = NotifierProvider.autoDispose.family<
    FolderContentSearch,
    FilteredLessonsState,
    FolderContentSearchParams>(FolderContentSearch.new);

class FolderContentSearch extends AutoDisposeFamilyNotifier<
    FilteredLessonsState, FolderContentSearchParams> {
  LessonPaginationController? _controller;

  @override
  FilteredLessonsState build(FolderContentSearchParams arg) {
    final repoAsync = ref.watch(courseRepositoryProvider);
    final repo = repoAsync.valueOrNull;
    if (repo == null) {
      return const FilteredLessonsState(
        lessons: [],
        isLoading: true,
        isLoadingMore: true,
        hasMore: true,
      );
    }

    _controller = repo.getSearchLessonsController(
      arg.courseId,
      chapterId: arg.chapterId,
      type: arg.type,
      query: arg.query,
    );
    return _bindPaginationController(
      ref,
      _controller!,
      (updater) => state = updater(state),
    );
  }

  void fetchNextPage() {
    _controller?.fetchNextPage();
  }

  Future<void> refresh() async {
    if (_controller != null) {
      await _controller!.refresh();
    }
  }
}

FilteredLessonsState _bindPaginationController(
  Ref ref,
  LessonPaginationController controller,
  void Function(FilteredLessonsState Function(FilteredLessonsState))
      updateState,
) {
  final lessonsSub = controller.lessonsStream.listen((lessons) {
    updateState((s) => s.copyWith(
          lessons: lessons,
          isLoading: false,
          error: null,
        ));
  });
  final isLoadingMoreSub =
      controller.isLoadingMoreStream.listen((isLoadingMore) {
    updateState((s) => s.copyWith(isLoadingMore: isLoadingMore));
  });
  final hasMoreSub = controller.hasMoreStream.listen((hasMore) {
    updateState((s) => s.copyWith(hasMore: hasMore));
  });
  final errorSub = controller.errorStream?.listen((error) {
    updateState((s) => s.copyWith(
          error: error,
          isLoading: error != null ? false : s.isLoading,
        ));
  });

  ref.onDispose(() {
    lessonsSub.cancel();
    isLoadingMoreSub.cancel();
    hasMoreSub.cancel();
    errorSub?.cancel();
    controller.dispose();
  });

  return const FilteredLessonsState(
    lessons: [],
    isLoading: true,
    isLoadingMore: true,
    hasMore: true,
  );
}
