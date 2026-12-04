import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_exception.dart';
import '../widgets/error_view.dart';
import '../widgets/post_card.dart';
import 'post_detail_dio_screen.dart';
import 'post_form_screen.dart';
import 'post_providers.dart';

class PostListDioScreen extends ConsumerStatefulWidget {
  const PostListDioScreen({super.key});

  @override
  ConsumerState<PostListDioScreen> createState() => _PostListDioScreenState();
}

class _PostListDioScreenState extends ConsumerState<PostListDioScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      ref.read(postListProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(postListProvider);
    final notifier = ref.read(postListProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Kelola post'),
            Text(
              'LATIHAN 7.2  /  DIO + RIVERPOD',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PostFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Post baru'),
      ),
      body: postsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          pesan: '$e',
          onRetry: () => ref.invalidate(postListProvider),
        ),
        data: (posts) => RefreshIndicator(
          onRefresh: () async {
            final messenger = ScaffoldMessenger.of(context);
            try {
              await ref.refresh(postListProvider.future).then<void>((_) {});
            } on ApiException catch (e) {
              if (!mounted) return;
              messenger.showSnackBar(
                SnackBar(
                    content: Text(e.message), backgroundColor: scheme.error),
              );
            }
          },
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.only(top: 10, bottom: 104),
            itemCount: posts.length + 2,
            itemBuilder: (context, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Semua post',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF202A27),
                                  ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${posts.length} DIMUAT',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: scheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                  ),
                        ),
                      ),
                    ],
                  ),
                );
              }
              if (i == posts.length + 1) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: notifier.loadMoreError != null
                        ? Column(
                            children: [
                              Text(
                                notifier.loadMoreError!,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: scheme.error),
                              ),
                              TextButton.icon(
                                onPressed: notifier.loadMore,
                                icon: const Icon(Icons.refresh_rounded),
                                label: const Text('Coba muat lagi'),
                              ),
                            ],
                          )
                        : notifier.isLoadingMore
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : notifier.hasMore
                                ? Text(
                                    'Gulir untuk memuat post lainnya',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                            color: scheme.onSurfaceVariant),
                                  )
                                : Text(
                                    'Kamu sudah sampai di akhir',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                            color: scheme.onSurfaceVariant),
                                  ),
                  ),
                );
              }
              final post = posts[i - 1];
              return PostCard(
                post: post,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => PostDetailDioScreen(post: post)),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
