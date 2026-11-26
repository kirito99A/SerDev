import '../../../core/network/api_failure.dart';
import 'connection_models.dart';
import 'connections_api.dart';

class ConnectionsRepository {
  ConnectionsRepository(this._api);
  final ConnectionsApi _api;

  Future<ApiResult<PagedResult<ProfileFollow>>> getFollowers(
    String profileId, {
    int currentPage = 1,
    String? searchTerm,
  }) => guardApiCall(
    () => _api.getFollowers(
      profileId,
      currentPage: currentPage,
      searchTerm: searchTerm,
    ),
  );

  Future<ApiResult<PagedResult<ProfileFollow>>> getFollowings(
    String profileId, {
    int currentPage = 1,
    String? searchTerm,
  }) => guardApiCall(
    () => _api.getFollowings(
      profileId,
      currentPage: currentPage,
      searchTerm: searchTerm,
    ),
  );

  Future<ApiResult<void>> follow(String targetProfileId) =>
      guardApiCall(() => _api.follow(targetProfileId));

  Future<ApiResult<void>> unfollow(String targetProfileId) =>
      guardApiCall(() => _api.unfollow(targetProfileId));

  Future<ApiResult<void>> block(String targetProfileId) =>
      guardApiCall(() => _api.block(targetProfileId));

  Future<ApiResult<void>> unblock(String targetProfileId) =>
      guardApiCall(() => _api.unblock(targetProfileId));
}
