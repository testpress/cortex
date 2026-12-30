import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:core/data/data.dart';

part 'doubt_providers.g.dart';

@Riverpod(keepAlive: true)
Future<DoubtRepository> doubtRepository(DoubtRepositoryRef ref) async {
  final database = await ref.watch(appDatabaseProvider.future);
  return DoubtRepository(
    dataSource: ref.watch(dataSourceProvider),
    db: database,
  );
}

@riverpod
class DoubtTypeFilter extends _$DoubtTypeFilter {
  @override
  DoubtQueryType? build() => null;

  void setFilter(DoubtQueryType? type) {
    state = type;
  }
}

@riverpod
Stream<List<DoubtDto>> doubtsList(DoubtsListRef ref) async* {
  final repository = await ref.watch(doubtRepositoryProvider.future);
  final filter = AppConfig.enableAiDoubt
      ? ref.watch(doubtTypeFilterProvider)
      : null;
  yield* repository.watchDoubts(queryType: filter);
}

@riverpod
Future<List<DoubtDto>> doubtsSearch(DoubtsSearchRef ref, String query) async {
  final repository = await ref.watch(doubtRepositoryProvider.future);
  final response = await repository.syncDoubts(page: 1, searchQuery: query);
  return response.results;
}

@riverpod
Stream<List<DoubtDto>> lessonDoubts(
  LessonDoubtsRef ref,
  int chapterContentId,
) async* {
  final repository = await ref.watch(doubtRepositoryProvider.future);
  final initial = await repository.watchDoubtsForLesson(chapterContentId).first;
  if (initial.isEmpty) {
    await repository.syncDoubts(page: 1, chapterContentId: chapterContentId);
  } else {
    repository.syncDoubts(page: 1, chapterContentId: chapterContentId).ignore();
  }

  yield* repository.watchDoubtsForLesson(chapterContentId);
}

@riverpod
class DoubtsSync extends _$DoubtsSync {
  int _nextPage = 2;

  @override
  Future<({bool hasMore, bool isLoadingMore})> build() async {
    final filter = AppConfig.enableAiDoubt
        ? ref.watch(doubtTypeFilterProvider)
        : null;
    final repo = await ref.watch(doubtRepositoryProvider.future);
    final response = await repo.syncDoubts(page: 1, queryType: filter);
    _nextPage = 2;
    return (hasMore: response.next != null, isLoadingMore: false);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData((hasMore: current.hasMore, isLoadingMore: true));
    try {
      final filter = AppConfig.enableAiDoubt
          ? ref.read(doubtTypeFilterProvider)
          : null;
      final repo = await ref.read(doubtRepositoryProvider.future);
      final response = await repo.syncDoubts(
        page: _nextPage,
        queryType: filter,
      );
      final hasMore = response.next != null;
      if (hasMore) _nextPage++;
      state = AsyncData((hasMore: hasMore, isLoadingMore: false));
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

@riverpod
Future<void> doubtTopicsSync(DoubtTopicsSyncRef ref) async {
  final repo = await ref.watch(doubtRepositoryProvider.future);
  return repo.syncTopics();
}

@riverpod
Future<DoubtDto> doubtDetail(DoubtDetailRef ref, String id) async {
  final repo = await ref.watch(doubtRepositoryProvider.future);
  final initialCompleter = Completer<DoubtDto?>();
  var isSyncing = false;

  final sub = repo
      .watchDoubt(id)
      .listen(
        (row) {
          if (!initialCompleter.isCompleted) {
            initialCompleter.complete(row);
            return;
          }
          if (!isSyncing) {
            ref.invalidateSelf();
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!initialCompleter.isCompleted) {
            initialCompleter.completeError(error, stackTrace);
          }
        },
      );
  ref.onDispose(sub.cancel);

  var doubt = await initialCompleter.future;
  if (doubt == null) {
    isSyncing = true;
    try {
      await repo.syncReplies(id);
    } finally {
      isSyncing = false;
    }
    doubt = await repo.watchDoubt(id).first;
  }
  if (doubt == null) {
    throw Exception('Doubt with ID $id not found.');
  }
  return doubt;
}

@riverpod
Stream<List<DoubtReplyDto>> doubtReplies(
  DoubtRepliesRef ref,
  String id,
) async* {
  final repo = await ref.watch(doubtRepositoryProvider.future);

  final initial = await repo.watchReplies(id).first;
  if (initial.isEmpty) {
    // If we have no cached replies, await the sync so the UI shows the skeleton (loading state).
    await repo.syncReplies(id);
  } else {
    // If we have cached replies, show them immediately and sync in the background.
    repo.syncReplies(id).ignore();
  }

  yield* repo.watchReplies(id);
}

@riverpod
Stream<List<DoubtTopicDto>> doubtSubtopics(
  DoubtSubtopicsRef ref,
  int? parentId,
) async* {
  final repo = await ref.watch(doubtRepositoryProvider.future);
  repo.syncTopics(parentId: parentId).ignore();
  yield* repo.watchTopics(parentId: parentId);
}

@riverpod
Stream<List<DoubtDto>> recentAiDoubts(RecentAiDoubtsRef ref) async* {
  final repo = await ref.watch(doubtRepositoryProvider.future);

  final initialDoubts = await repo
      .watchDoubts(queryType: DoubtQueryType.ai)
      .first;
  if (initialDoubts.isEmpty) {
    try {
      await repo.syncDoubts(page: 1, queryType: DoubtQueryType.ai);
    } catch (_) {}
  } else {
    repo.syncDoubts(page: 1, queryType: DoubtQueryType.ai).ignore();
  }

  yield* repo.watchDoubts(queryType: DoubtQueryType.ai);
}

@riverpod
class CreateDoubtNotifier extends _$CreateDoubtNotifier {
  @override
  FutureOr<void> build() {}

  Future<void> submit({
    required String title,
    required String description,
    int? topicId,
    int? chapterContentId,
    int? questionId,
    List<String> attachments = const [],
    DoubtQueryType? queryType,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = await ref.read(doubtRepositoryProvider.future);

      String finalContent = description;
      if (attachments.isNotEmpty) {
        final uploadFutures = attachments.map(
          (path) => repo.uploadDoubtImage(path),
        );
        final uploaded = await Future.wait(uploadFutures);
        for (final url in uploaded) {
          finalContent += '<br><img src="$url" />';
        }
      }

      await repo.createDoubt(
        title: title,
        description: finalContent,
        topicId: topicId,
        chapterContentId: chapterContentId,
        questionId: questionId,
        queryType: queryType,
      );
    });
  }
}

@riverpod
class PostDoubtReplyNotifier extends _$PostDoubtReplyNotifier {
  @override
  FutureOr<void> build() {}

  Future<void> submit({
    required String doubtId,
    String? comment,
    bool? shouldClose,
    List<String> attachments = const [],
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = await ref.read(doubtRepositoryProvider.future);

      String? finalContent = comment;
      if (attachments.isNotEmpty) {
        final uploadFutures = attachments.map(
          (path) => repo.uploadDoubtImage(path),
        );
        final uploaded = await Future.wait(uploadFutures);
        String tempContent = finalContent ?? '';
        for (final url in uploaded) {
          tempContent += '<br><img src="$url" />';
        }
        finalContent = tempContent;
      }

      await repo.postDoubtReply(
        doubtId: doubtId,
        comment: finalContent,
        shouldClose: shouldClose,
      );
    });
  }
}
