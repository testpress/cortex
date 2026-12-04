import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../auth/auth_provider.dart';
import '../models/post_dto.dart';
import '../repositories/repository_providers.dart';
import '../services/pagination_service.dart';

part 'announcements_provider.g.dart';

@riverpod
class Announcements extends _$Announcements {
  PaginationState _paginationState = const PaginationState();
  final _paginationService = const PaginationService();
  // Tracks the in-flight page 1 fetch so loadMore() can wait for it
  // before reading _paginationState, preventing a race where nextPage=1.
  Future<void>? _initialFetch;
  int _buildGeneration = 0;

  @override
  Stream<List<PostDto>> build() async* {
    ref.watch(isAuthenticatedProvider);
    final generation = ++_buildGeneration;
    _paginationState = const PaginationState();
    final repository = await ref.watch(postsRepositoryProvider.future);

    // Check if we have cached posts to decide how aggressively to handle errors.
    final cachedPosts = await repository.watchPosts().first;

    if (cachedPosts.isEmpty) {
      // First launch or cleared cache: await the fetch so a network failure
      // surfaces as a stream error and the UI shows AppErrorView + retry.
      try {
        _initialFetch = _fetchPage(1, generation: generation);
        await _initialFetch;
      } catch (e, stack) {
        yield* Stream.error(e, stack);
        return;
      }
    } else {
      // We already have cached data: show it immediately and sync in background.
      // Errors here are non-critical — the user still sees their cached content.
      _initialFetch = _fetchPage(1, generation: generation).catchError((_) {});
    }

    yield* repository.watchPosts();
  }

  Future<void> _fetchPage(int page, {required int generation}) async {
    final repository = await ref.read(postsRepositoryProvider.future);
    final response = await repository.fetchPosts(page: page);
    if (generation != _buildGeneration) return;

    _paginationState = _paginationService.calculateNextState(
      response: response,
      currentPage: page,
    );
  }

  Future<void> loadMore() async {
    final generation = _buildGeneration;
    // Wait for page 1 to finish so _paginationState.nextPage is correct.
    await _initialFetch;
    if (generation != _buildGeneration) return;

    if (!_paginationState.hasMore) return;
    if (ref.read(announcementsFetchingPageProvider)) return;

    ref.read(announcementsFetchingPageProvider.notifier).setFetching(true);
    try {
      // We don't need to manually update state since it's a stream watching the DB.
      // Fetching the page inserts it into the DB, triggering a stream update automatically!
      await _fetchPage(_paginationState.nextPage, generation: generation);
    } catch (e, stack) {
      // Rethrow so the UI layer (scroll listener) can show a toast to the user.
      Error.throwWithStackTrace(e, stack);
    } finally {
      ref.read(announcementsFetchingPageProvider.notifier).setFetching(false);
    }
  }

  Future<void> refresh() async {
    _paginationState = const PaginationState();
    _initialFetch = _fetchPage(1, generation: _buildGeneration);
    await _initialFetch;
  }
}

@riverpod
class PostCategories extends _$PostCategories {
  @override
  Stream<List<PostCategoryDto>> build() async* {
    ref.watch(isAuthenticatedProvider);
    final repository = await ref.watch(postsRepositoryProvider.future);

    // Fetch categories in background to keep DB up to date
    repository.fetchPostCategories().catchError((_) => <PostCategoryDto>[]);

    yield* repository.watchPostCategories();
  }
}

@riverpod
class AnnouncementsFetchingPage extends _$AnnouncementsFetchingPage {
  @override
  bool build() => false;

  void setFetching(bool fetching) => state = fetching;
}

/// Fetches posts filtered by a specific category slug directly from the server.
///
/// This is intentionally NOT cached to the local DB — it's a fresh, server-side
/// filtered view used when filtering announcements by category.
@riverpod
class CategoryPosts extends _$CategoryPosts {
  PaginationState _paginationState = const PaginationState();
  final _paginationService = const PaginationService();
  Future<void>? _initialFetch;
  late String _categorySlug;

  @override
  Future<List<PostDto>> build(String categorySlug) async {
    _categorySlug = categorySlug;
    _paginationState = const PaginationState();
    final repository = await ref.watch(postsRepositoryProvider.future);
    final response = await repository.fetchPostsOnlineOnly(
      page: 1,
      categorySlug: categorySlug,
    );
    _paginationState = _paginationService.calculateNextState(
      response: response,
      currentPage: 1,
    );
    _initialFetch = Future.value();
    return response.results;
  }

  Future<void> loadMore() async {
    await _initialFetch;
    if (!_paginationState.hasMore) return;
    if (ref.read(categoryPostsFetchingPageProvider)) return;

    ref.read(categoryPostsFetchingPageProvider.notifier).setFetching(true);
    try {
      final repository = await ref.read(postsRepositoryProvider.future);
      final response = await repository.fetchPostsOnlineOnly(
        page: _paginationState.nextPage,
        categorySlug: _categorySlug,
      );
      _paginationState = _paginationService.calculateNextState(
        response: response,
        currentPage: _paginationState.nextPage,
      );
      state = AsyncData([...state.requireValue, ...response.results]);
    } catch (e, stack) {
      Error.throwWithStackTrace(e, stack);
    } finally {
      ref.read(categoryPostsFetchingPageProvider.notifier).setFetching(false);
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    _paginationState = const PaginationState();
    final repository = await ref.read(postsRepositoryProvider.future);
    final response = await repository.fetchPostsOnlineOnly(
      page: 1,
      categorySlug: _categorySlug,
    );
    _paginationState = _paginationService.calculateNextState(
      response: response,
      currentPage: 1,
    );
    state = AsyncData(response.results);
  }
}

@riverpod
class CategoryPostsFetchingPage extends _$CategoryPostsFetchingPage {
  @override
  bool build() => false;

  void setFetching(bool fetching) => state = fetching;
}

@riverpod
Stream<PostDto?> postDetail(
  PostDetailRef ref,
  String slug, {
  bool isShortLink = false,
}) async* {
  final repository = await ref.watch(postsRepositoryProvider.future);

  final cached = await repository
      .watchPostBySlug(slug, isShortLink: isShortLink)
      .first;

  if (cached == null) {
    try {
      final fetched = await repository.fetchPost(
        slug,
        isShortLink: isShortLink,
      );
      yield fetched;
    } catch (e, stack) {
      yield* Stream.error(e, stack);
      return;
    }
  } else {
    // If the post was already cached, return it immediately and attempt a background refresh.
    // If the refresh fails (e.g. offline), the user continues to see their cached copy.
    unawaited(
      repository
          .fetchPost(slug, isShortLink: isShortLink)
          .then<void>((_) {})
          .catchError((Object e) {
            debugPrint('Background refresh failed for post $slug: $e');
          }),
    );
  }

  yield* repository.watchPostBySlug(slug, isShortLink: isShortLink);
}
