import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/providers/core_providers.dart';
import '../data/feed_api.dart';
import '../data/feed_repository.dart';
import '../data/post_model.dart';

final feedApiProvider = Provider((ref) => FeedApi(ref.watch(dioProvider)));
final feedRepositoryProvider = Provider(
  (ref) => FeedRepository(ref.watch(feedApiProvider)),
);

class FeedState {
  const FeedState({
    this.posts = const [],
    this.isLoadingInitial = true,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.currentPage = 1,
    this.failure,
  });

  final List<PostOverview> posts;
  final bool isLoadingInitial;
  final bool isLoadingMore;
  final bool hasMore;
  final int currentPage;
  final ApiFailure? failure;

  FeedState copyWith({
    List<PostOverview>? posts,
    bool? isLoadingInitial,
    bool? isLoadingMore,
    bool? hasMore,
    int? currentPage,
    ApiFailure? failure,
    bool clearFailure = false,
  }) => FeedState(
    posts: posts ?? this.posts,
    isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    hasMore: hasMore ?? this.hasMore,
    currentPage: currentPage ?? this.currentPage,
    failure: clearFailure ? null : (failure ?? this.failure),
  );
}

final feedControllerProvider = NotifierProvider<FeedController, FeedState>(
  FeedController.new,
);

class FeedController extends Notifier<FeedState> {
  static const _pageSize = 10;

  @override
  FeedState build() {
    Future.microtask(refresh);
    return const FeedState();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoadingInitial: true, clearFailure: true);
    final result = await ref
        .read(feedRepositoryProvider)
        .getFeed(currentPage: 1, pageSize: _pageSize);

    switch (result) {
      case ApiSuccess(:final data):
        state = FeedState(
          posts: data,
          isLoadingInitial: false,
          hasMore: data.length >= _pageSize,
          currentPage: 2,
        );
      case ApiError(:final failure):
        state = state.copyWith(isLoadingInitial: false, failure: failure);
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.isLoadingInitial) return;
    state = state.copyWith(isLoadingMore: true);

    final result = await ref
        .read(feedRepositoryProvider)
        .getFeed(currentPage: state.currentPage, pageSize: _pageSize);

    switch (result) {
      case ApiSuccess(:final data):
        state = state.copyWith(
          posts: [...state.posts, ...data],
          isLoadingMore: false,
          hasMore: data.length >= _pageSize,
          currentPage: state.currentPage + 1,
        );
      case ApiError():
        // A failed "load more" shouldn't nuke the already-loaded page —
        // just stop paginating quietly.
        state = state.copyWith(isLoadingMore: false, hasMore: false);
    }
  }

  Future<ApiResult<void>> createPost({
    required String title,
    required String content,
  }) async {
    final result = await ref
        .read(feedRepositoryProvider)
        .createPost(title: title, content: content);
    if (result is ApiSuccess) await refresh();
    return result;
  }
}
