import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/envelope.dart';
import 'profile_models.dart';

class ProfileApi {
  ProfileApi(this._dio);
  final Dio _dio;

  Future<ProfileBase> getMyProfileBase() async {
    final res = await _dio.get(ApiEndpoints.profileBase);
    return ProfileBase.fromJson(unwrapEnvelopeAsMap(res.data));
  }

  Future<ProfileDetail> getProfileById(String id) async {
    final res = await _dio.get(ApiEndpoints.profileById(id));
    return ProfileDetail.fromJson(unwrapEnvelopeAsMap(res.data));
  }

  /// Creates the current user's profile. Returns the fresh access token the
  /// API issues once a profile exists (see `AuthTokenDto` in the spec) —
  /// callers must persist it, replacing the pre-profile token.
  Future<String> createProfile({
    required String fullName,
    String? specialization,
    String? bio,
    File? profilePicture,
  }) async {
    final form = FormData.fromMap({
      'FullName': fullName,
      if (specialization != null && specialization.isNotEmpty)
        'Specialization': specialization,
      if (bio != null && bio.isNotEmpty) 'Bio': bio,
      if (profilePicture != null)
        'ProfilePicture': await MultipartFile.fromFile(profilePicture.path),
    });
    final res = await _dio.post(ApiEndpoints.createProfile, data: form);
    final value = unwrapEnvelope(res.data);
    if (value is! Map) return '';
    return value['token']?.toString() ?? '';
  }

  Future<void> updateBasicInformation({
    required String fullName,
    String? bio,
    String? specialization,
    String? location,
  }) {
    return _dio.put(
      ApiEndpoints.profileBasicInformation,
      data: {
        'fullName': fullName,
        'bio': bio,
        'specialization': specialization,
        'location': location,
      },
    );
  }

  /// Field name is intentionally lowercase `profilePicture` here — unlike
  /// [createProfile]'s capitalized `ProfilePicture`, that's what this
  /// endpoint's schema actually documents.
  Future<void> updateProfilePicture(File profilePicture) {
    final form = FormData.fromMap({
      'profilePicture': MultipartFile.fromFileSync(profilePicture.path),
    });
    return _dio.put(ApiEndpoints.profilePicture, data: form);
  }

  Future<SocialLinks> getSocialLinks() async {
    final res = await _dio.get(ApiEndpoints.profileSocialLinks);
    return SocialLinks.fromJson(unwrapEnvelopeAsMap(res.data));
  }

  Future<void> updateSocialLinks(SocialLinks links) {
    return _dio.put(ApiEndpoints.profileSocialLinks, data: links.toWriteJson());
  }

  /// Verified live: unlike the documented bare-`boolean` response, this
  /// actually ships wrapped as `{value: bool, isSuccess, statusCode}` —
  /// same envelope as everywhere else. Checking `res.data == true`
  /// directly against that Map is always false, so this silently showed
  /// every username as taken regardless of the real answer.
  Future<bool> isUsernameAvailable(String username) async {
    final res = await _dio.get(
      ApiEndpoints.usernameAvailable,
      queryParameters: {'username': username},
    );
    return unwrapEnvelope(res.data) == true;
  }

  Future<void> updateUsername(String newUserName) {
    return _dio.put(
      ApiEndpoints.updateUsername,
      data: {'newUserName': newUserName},
    );
  }

  Future<Map<String, dynamic>> getUserInformation() async {
    final res = await _dio.get(ApiEndpoints.userInformation);
    return unwrapEnvelopeAsMap(res.data);
  }

  /// `skillId` here is the profile-skill *association* id (see the
  /// [ProfileSkill.id] doc comment), not the underlying skill's own id —
  /// the backend command field is misleadingly named `SkillId` either way.
  Future<void> removeSkill(String skillId) {
    return _dio.delete(ApiEndpoints.profileSkill, data: {'skillId': skillId});
  }
}
