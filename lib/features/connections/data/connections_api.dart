import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/envelope.dart';
import 'connection_models.dart';

class ConnectionsApi {
  ConnectionsApi(this._dio);
  final Dio _dio;

  Future<PagedResult<ProfileFollow>> getFollowers(
    String profileId, {
    int currentPage = 1,
    int pageSize = 20,
    String? searchTerm,
  }) async {
    final res = await _dio.get(
      ApiEndpoints.followers(profileId),
      queryParameters: {
        'CurrentPage': currentPage,
        'PageSize': pageSize,
        if (searchTerm != null && searchTerm.isNotEmpty)
          'SearchTerm': searchTerm,
      },
    );
    return PagedResult.fromJson(
      unwrapEnvelopeAsMap(res.data),
      ProfileFollow.fromJson,
    );
  }

  Future<PagedResult<ProfileFollow>> getFollowings(
    String profileId, {
    int currentPage = 1,
    int pageSize = 20,
    String? searchTerm,
  }) async {
    final res = await _dio.get(
      ApiEndpoints.followings(profileId),
      queryParameters: {
        'CurrentPage': currentPage,
        'PageSize': pageSize,
        if (searchTerm != null && searchTerm.isNotEmpty)
          'SearchTerm': searchTerm,
      },
    );
    return PagedResult.fromJson(
      unwrapEnvelopeAsMap(res.data),
      ProfileFollow.fromJson,
    );
  }

  Future<void> follow(String targetProfileId) =>
      _dio.post(ApiEndpoints.follow(targetProfileId));

  Future<void> unfollow(String targetProfileId) =>
      _dio.delete(ApiEndpoints.follow(targetProfileId));

  Future<void> block(String targetProfileId) =>
      _dio.post(ApiEndpoints.block(targetProfileId));

  Future<void> unblock(String targetProfileId) =>
      _dio.delete(ApiEndpoints.block(targetProfileId));
}
