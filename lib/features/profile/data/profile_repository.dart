import 'dart:io';

import '../../../core/network/api_failure.dart';
import 'profile_api.dart';
import 'profile_models.dart';

class ProfileRepository {
  ProfileRepository(this._api);
  final ProfileApi _api;

  Future<ApiResult<ProfileBase>> getMyProfileBase() =>
      guardApiCall(_api.getMyProfileBase);

  Future<ApiResult<ProfileDetail>> getProfileById(String id) =>
      guardApiCall(() => _api.getProfileById(id));

  Future<ApiResult<String>> createProfile({
    required String fullName,
    String? specialization,
    String? bio,
    File? profilePicture,
  }) => guardApiCall(
    () => _api.createProfile(
      fullName: fullName,
      specialization: specialization,
      bio: bio,
      profilePicture: profilePicture,
    ),
  );

  Future<ApiResult<void>> updateBasicInformation({
    required String fullName,
    String? bio,
    String? specialization,
    String? location,
  }) => guardApiCall(
    () => _api.updateBasicInformation(
      fullName: fullName,
      bio: bio,
      specialization: specialization,
      location: location,
    ),
  );

  Future<ApiResult<void>> updateProfilePicture(File profilePicture) =>
      guardApiCall(() => _api.updateProfilePicture(profilePicture));

  Future<ApiResult<SocialLinks>> getSocialLinks() =>
      guardApiCall(_api.getSocialLinks);

  Future<ApiResult<void>> updateSocialLinks(SocialLinks links) =>
      guardApiCall(() => _api.updateSocialLinks(links));

  Future<ApiResult<bool>> isUsernameAvailable(String username) =>
      guardApiCall(() => _api.isUsernameAvailable(username));

  Future<ApiResult<void>> updateUsername(String newUserName) =>
      guardApiCall(() => _api.updateUsername(newUserName));

  Future<ApiResult<Map<String, dynamic>>> getUserInformation() =>
      guardApiCall(_api.getUserInformation);

  Future<ApiResult<void>> removeSkill(String skillId) =>
      guardApiCall(() => _api.removeSkill(skillId));
}
