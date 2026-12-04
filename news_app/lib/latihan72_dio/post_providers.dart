import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_exception.dart';
import '../models/post.dart';
import 'dio_client.dart';
import 'mock_post_repository.dart';
import 'post_repository.dart';
import 'post_repository_impl.dart';

const pakaiMock = false;

final postRepositoryProvider = Provider<PostRepository>((ref) {
  if (pakaiMock) return MockPostRepository();
  return PostRepositoryImpl(createDio());
});

final postListProvider = AsyncNotifierProvider<PostListNotifier, List<Post>>(
  PostListNotifier.new,
);

class PostListNotifier extends AsyncNotifier<List<Post>> {
  PostRepository get _repo => ref.read(postRepositoryProvider);

  static const _limit = 20;
  int _page = 1;

  bool hasMore = true;
  bool isLoadingMore = false;
  String? loadMoreError;

  @override
  Future<List<Post>> build() {
    _page = 1;
    hasMore = true;
    loadMoreError = null;
    return ref
        .watch(postRepositoryProvider)
        .getPosts(page: _page, limit: _limit);
  }

  Future<void> tambah(String title, String body) async {
    final baru = await _repo.createPost(
      Post(id: 0, userId: 1, title: title, body: body),
    );
    state = AsyncData([baru, ...?state.value]);
  }

  Future<void> ubah(Post post) async {
    final hasil = await _repo.updatePost(post);
    state = AsyncData([
      for (final p in state.value ?? <Post>[]) p.id == hasil.id ? hasil : p,
    ]);
  }

  Future<void> hapus(int id) async {
    await _repo.deletePost(id);
    state = AsyncData([
      for (final p in state.value ?? <Post>[])
        if (p.id != id) p,
    ]);
  }

  Future<void> loadMore() async {
    final sekarang = state.value;
    if (sekarang == null || isLoadingMore || !hasMore) return;

    isLoadingMore = true;
    loadMoreError = null;
    state = AsyncData([...sekarang]);
    try {
      final berikut = await _repo.getPosts(page: _page + 1, limit: _limit);
      _page++;
      hasMore = berikut.length == _limit;
      state = AsyncData([...sekarang, ...berikut]);
    } on ApiException catch (e) {
      loadMoreError = e.message;
      state = AsyncData([...sekarang]);
    } finally {
      isLoadingMore = false;
    }
  }
}
