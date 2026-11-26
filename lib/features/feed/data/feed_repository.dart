import '../../../core/network/api_failure.dart';
import 'feed_api.dart';
import 'post_model.dart';

class FeedRepository {
  FeedRepository(this._api);
  final FeedApi _api;

  Future<ApiResult<List<PostOverview>>> getFeed({
    int currentPage = 1,
    int pageSize = 10,
  }) => guardApiCall(
    () => _api.getFeed(currentPage: currentPage, pageSize: pageSize),
  );

  Future<ApiResult<void>> createPost({
    required String title,
    required String content,
  }) => guardApiCall(() => _api.createPost(title: title, content: content));
}
