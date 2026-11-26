import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/envelope.dart';
import 'post.dart';

class PostsRemoteDataSource {
  const PostsRemoteDataSource(this._client);

  final Dio _client;

  Future<List<Post>> getFeed({required int page, required int pageSize}) async {
    final response = await _client.get(
      ApiEndpoints.postsFeed,
      queryParameters: {'CurrentPage': page, 'PageSize': pageSize},
    );
    final data = unwrapEnvelope(response.data);
    if (data is! List) return const [];
    return data.whereType<Map<String, dynamic>>().map(Post.fromJson).toList();
  }

  Future<void> createPost({
    required String title,
    required String content,
  }) async {
    await _client.post(
      ApiEndpoints.createPost,
      data: FormData.fromMap({
        'Title': title,
        'Content': content,
        'IsPinned': false,
      }),
    );
  }
}
