import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/providers/core_providers.dart';
import '../data/post.dart';
import '../data/posts_remote_data_source.dart';
import '../data/posts_repository.dart';

final postsRepositoryProvider = Provider<PostsRepository>(
  (ref) => PostsRepositoryImpl(PostsRemoteDataSource(ref.watch(dioProvider))),
);

class PostsState {
  const PostsState({
    this.posts = const [],
    this.isLoading = true,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.nextPage = 1,
    this.failure,
  });

  final List<Post> posts;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final int nextPage;
  final ApiFailure? failure;

  PostsState copyWith({
    List<Post>? posts,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    int? nextPage,
    ApiFailure? failure,
    bool clearFailure = false,
  }) => PostsState(
    posts: posts ?? this.posts,
    isLoading: isLoading ?? this.isLoading,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    hasMore: hasMore ?? this.hasMore,
    nextPage: nextPage ?? this.nextPage,
    failure: clearFailure ? null : (failure ?? this.failure),
  );
}

final postsControllerProvider = NotifierProvider<PostsController, PostsState>(
  PostsController.new,
);

class PostsController extends Notifier<PostsState> {
  static const _pageSize = 10;

  @override
  PostsState build() {
    Future.microtask(refresh);
    return const PostsState();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, clearFailure: true);
    final result = await ref
        .read(postsRepositoryProvider)
        .getFeed(page: 1, pageSize: _pageSize);
    switch (result) {
      case ApiSuccess(:final data):
        state = PostsState(
          posts: data,
          isLoading: false,
          hasMore: data.length >= _pageSize,
          nextPage: 2,
        );
      case ApiError(:final failure):
        state = state.copyWith(isLoading: false, failure: failure);
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true);
    final result = await ref
        .read(postsRepositoryProvider)
        .getFeed(page: state.nextPage, pageSize: _pageSize);
    switch (result) {
      case ApiSuccess(:final data):
        state = state.copyWith(
          posts: [...state.posts, ...data],
          isLoadingMore: false,
          hasMore: data.length >= _pageSize,
          nextPage: state.nextPage + 1,
        );
      case ApiError(:final failure):
        state = state.copyWith(isLoadingMore: false, failure: failure);
    }
  }

  void incrementCommentCount(String postId) {
    state = state.copyWith(
      posts: [
        for (final post in state.posts)
          if (post.id == postId)
            post.copyWith(commentsCount: post.commentsCount + 1)
          else
            post,
      ],
    );
  }

  Future<ApiResult<void>> createPost({
    required String title,
    required String content,
  }) async {
    final result = await ref
        .read(postsRepositoryProvider)
        .createPost(title: title, content: content);
    if (result is ApiSuccess<void>) await refresh();
    return result;
  }
}
