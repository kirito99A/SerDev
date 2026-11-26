import '../../../core/network/api_failure.dart';
import 'post.dart';
import 'posts_remote_data_source.dart';

abstract interface class PostsRepository {
  Future<ApiResult<List<Post>>> getFeed({
    required int page,
    required int pageSize,
  });

  Future<ApiResult<void>> createPost({
    required String title,
    required String content,
  });
}

final class PostsRepositoryImpl implements PostsRepository {
  const PostsRepositoryImpl(this._dataSource);

  final PostsRemoteDataSource _dataSource;

  @override
  Future<ApiResult<List<Post>>> getFeed({
    required int page,
    required int pageSize,
  }) => guardApiCall(() => _dataSource.getFeed(page: page, pageSize: pageSize));

  @override
  Future<ApiResult<void>> createPost({
    required String title,
    required String content,
  }) => guardApiCall(
    () => _dataSource.createPost(title: title, content: content),
  );
}
