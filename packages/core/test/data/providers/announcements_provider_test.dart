import 'dart:async';

import 'package:core/data/data.dart';
import 'package:core/data/repositories/posts_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePostsRepository extends Fake implements PostsRepository {
  final _controller = StreamController<List<PostDto>>.broadcast();
  List<PostDto> _currentPosts = [];
  int fetchPostsCalls = 0;

  void seedPosts(List<PostDto> posts) {
    _currentPosts = posts;
    _controller.add(_currentPosts);
  }

  void clearPosts() {
    _currentPosts = [];
    _controller.add(_currentPosts);
  }

  @override
  Stream<List<PostDto>> watchPosts() async* {
    yield _currentPosts;
    yield* _controller.stream;
  }

  @override
  Future<PaginatedResponseDto<PostDto>> fetchPosts({
    int page = 1,
    String? categorySlug,
  }) async {
    fetchPostsCalls++;
    const post = PostDto(
      id: 1,
      slug: 'guest-post',
      title: 'Guest Post',
      shortLink: 'https://example.com/p/guest-post',
      summary: 'Summary',
      contentHtml: '<p>Body</p>',
      publishedDate: '2026-01-01T00:00:00Z',
      allowComments: false,
    );
    _currentPosts = [post];
    _controller.add(_currentPosts);
    return PaginatedResponseDto<PostDto>(count: 1, results: const [post]);
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  test(
    'announcementsProvider re-fetches posts when isAuthenticatedProvider changes (e.g. logout)',
    () async {
      final fakeRepo = _FakePostsRepository();
      addTearDown(fakeRepo.dispose);

      final authStateProvider = StateProvider<bool>((ref) => true);

      final container = ProviderContainer(
        overrides: [
          isAuthenticatedProvider.overrideWith(
            (ref) => ref.watch(authStateProvider),
          ),
          postsRepositoryProvider.overrideWith((ref) async => fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      // Keep provider alive across rebuilds.
      final sub = container.listen(announcementsProvider, (_, _) {});
      addTearDown(sub.close);

      final initialPosts = await container.read(announcementsProvider.future);
      expect(initialPosts, hasLength(1));
      expect(fakeRepo.fetchPostsCalls, 1);

      // Simulate logout: DB is purged and auth state flips to false.
      fakeRepo.clearPosts();
      container.read(authStateProvider.notifier).state = false;

      // Allow the rebuilt provider to complete its fetch.
      await Future<void>.delayed(Duration.zero);
      final afterLogoutPosts = await container.read(
        announcementsProvider.future,
      );
      expect(afterLogoutPosts, hasLength(1));
      expect(fakeRepo.fetchPostsCalls, 2);
    },
  );
}
