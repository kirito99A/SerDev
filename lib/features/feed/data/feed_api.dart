import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/envelope.dart';
import 'post_model.dart';

class FeedApi {
  FeedApi(this._dio);
  final Dio _dio;

  Future<List<PostOverview>> getFeed({
    int currentPage = 1,
    int pageSize = 10,
  }) async {
    final res = await _dio.get(
      ApiEndpoints.postsFeed,
      queryParameters: {'CurrentPage': currentPage, 'PageSize': pageSize},
    );
    final data = unwrapEnvelope(res.data);
    if (data is! List) return const [];
    return data
        .map((e) => PostOverview.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Only personal-profile posts (no community, no media) are supported
  /// from the client today — Communities have no Flutter feature yet, and
  /// there's no media picker wired into the compose sheet.
  Future<void> createPost({
    required String title,
    required String content,
  }) async {
    const method = 'POST';
    final url = '${_dio.options.baseUrl}${ApiEndpoints.createPost}';
    if (kDebugMode) debugPrint('FEED_CREATE_POST: $method $url');

    try {
      await _dio.post(
        ApiEndpoints.createPost,
        data: FormData.fromMap({
          'Title': title,
          'Content': content,
          'IsPinned': false,
        }),
      );
    } on DioException catch (e) {
      if (kDebugMode) {
        // Log the exact resolved request (post-interceptor) and what came
        // back, so a 404 here can be checked against the backend route
        // table directly rather than guessed at.
        debugPrint(
          'FEED_CREATE_POST: ${e.requestOptions.method} '
          '${e.requestOptions.uri} -> ${e.response?.statusCode ?? "no response"}',
        );
      }
      rethrow;
    }
  }
}
