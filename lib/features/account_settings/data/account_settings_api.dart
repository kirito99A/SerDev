import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/envelope.dart';
import 'account_settings_models.dart';

class AccountSettingsApi {
  AccountSettingsApi(this._dio);
  final Dio _dio;

  Future<UserInformation> getUserInformation() async {
    final res = await _dio.get(ApiEndpoints.userInformation);
    return UserInformation.fromJson(unwrapEnvelopeAsMap(res.data));
  }

  Future<UserSecurityDetails> getUserSecurityDetails() async {
    final res = await _dio.get(ApiEndpoints.userSecurityDetails);
    return UserSecurityDetails.fromJson(unwrapEnvelopeAsMap(res.data));
  }

  Future<void> updateUsername(String newUserName) {
    return _dio.put(
      ApiEndpoints.updateUsername,
      data: {'newUserName': newUserName},
    );
  }

  /// `newLanguage` is the backend's `SupportedLanguage` enum name
  /// (`"Arabic"` / `"English"`), sent as a JSON string per its
  /// `JsonStringEnumConverter`.
  Future<void> updatePreferredLanguage(String newLanguage) {
    return _dio.post(
      ApiEndpoints.updateUserPreferredLanguage,
      data: {'newLanguage': newLanguage},
    );
  }

  Future<void> changeMfaProvider(String newProvider) {
    return _dio.post(
      ApiEndpoints.changeMfaProvider,
      data: {'newProvider': newProvider},
    );
  }

  Future<void> enableMfa(String mfaProvider) {
    return _dio.post(
      ApiEndpoints.enableMfa,
      data: {'mfaProvider': mfaProvider},
    );
  }

  Future<void> disableMfa() => _dio.post(ApiEndpoints.disableMfa);

  Future<void> changeDefaultCommunicationMethod(String newMethod) {
    return _dio.post(
      ApiEndpoints.changeDefaultCommunicationMethod,
      data: {'newCommunicationMethod': newMethod},
    );
  }

  Future<AuthenticatorSetup> initiateAuthenticatorRegistration() async {
    final res = await _dio.post(ApiEndpoints.initiateAuthenticatorRegistration);
    return AuthenticatorSetup.fromJson(unwrapEnvelopeAsMap(res.data));
  }

  Future<void> completeAuthenticatorRegistration(String code) {
    return _dio.post(
      ApiEndpoints.completeAuthenticatorRegistration,
      data: {'code': code},
    );
  }

  Future<void> removeAuthenticatorApp() =>
      _dio.delete(ApiEndpoints.removeAuthenticatorApp);

  Future<List<Passkey>> getUserPasskeys() async {
    final res = await _dio.get(ApiEndpoints.userPasskeys);
    final data = unwrapEnvelope(res.data);
    if (data is! List) return const [];
    return data
        .map((e) => Passkey.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> removePasskey(String passkeyId) {
    return _dio.post(
      ApiEndpoints.removePasskey,
      data: {'passkeyId': passkeyId},
    );
  }

  /// Returns `{userId, token, codeExpiryDate}`, like [initiateEmailChange]
  /// but for the recovery email — a separate, non-login identifier, so
  /// verifying it doesn't re-issue session tokens.
  Future<Map<String, dynamic>> initialRecoveryEmailChange(
    String newEmail,
  ) async {
    final res = await _dio.post(
      ApiEndpoints.initialRecoveryEmailChange,
      data: {'newEmail': newEmail},
    );
    return unwrapEnvelopeAsMap(res.data);
  }

  Future<void> resendRecoveryEmailChangeCode(String token) {
    return _dio.post(
      ApiEndpoints.resendRecoveryEmailChangeCode,
      data: {'token': token},
    );
  }

  Future<void> verifyRecoveryEmailChange({
    required String userId,
    required String token,
    required String code,
  }) {
    return _dio.post(
      ApiEndpoints.verifyRecoveryEmailChange,
      data: {'userId': userId, 'token': token, 'code': code},
    );
  }

  Future<List<ArchiveEntry>> getUserArchive({
    required String targetUserId,
    int currentPage = 1,
    int pageSize = 20,
  }) async {
    final res = await _dio.get(
      ApiEndpoints.userArchive,
      queryParameters: {
        'TargetUserId': targetUserId,
        'CurrentPage': currentPage,
        'PageSize': pageSize,
      },
    );
    final value = unwrapEnvelope(res.data);
    final items = value is Map ? value['items'] : null;
    if (items is! List) return const [];
    return items
        .map((e) => ArchiveEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Same endpoint as [getUserArchive], but keeps the `Paged<T>` metadata
  /// (`totalPages` etc.) for the dedicated full-history screen — the
  /// reference's own `AccountArchiveComponent` uses `pageSize=1` there
  /// (one entry per page), which is what drives its 4-page example.
  Future<PagedArchive> getUserArchivePage({
    required String targetUserId,
    required int currentPage,
    int pageSize = 1,
  }) async {
    final res = await _dio.get(
      ApiEndpoints.userArchive,
      queryParameters: {
        'TargetUserId': targetUserId,
        'CurrentPage': currentPage,
        'PageSize': pageSize,
      },
    );
    final value = unwrapEnvelope(res.data);
    return PagedArchive.fromJson(
      value is Map<String, dynamic> ? value : const {},
    );
  }

  Future<List<IdentityArchiveEntry>> getUserIdentityArchive({
    required String targetUserId,
    int currentPage = 1,
    int pageSize = 20,
  }) async {
    final res = await _dio.get(
      ApiEndpoints.userIdentityArchive,
      queryParameters: {
        'TargetUserId': targetUserId,
        'CurrentPage': currentPage,
        'PageSize': pageSize,
      },
    );
    final value = unwrapEnvelope(res.data);
    final items = value is Map ? value['items'] : null;
    if (items is! List) return const [];
    return items
        .map((e) => IdentityArchiveEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Same endpoint as [getUserIdentityArchive], but keeps `Paged<T>`
  /// metadata for the full history screen — `pageSize=10`, matching the
  /// reference's `IdentityArchiveComponent`.
  Future<PagedIdentityArchive> getUserIdentityArchivePage({
    required String targetUserId,
    required int currentPage,
    int pageSize = 10,
  }) async {
    final res = await _dio.get(
      ApiEndpoints.userIdentityArchive,
      queryParameters: {
        'TargetUserId': targetUserId,
        'CurrentPage': currentPage,
        'PageSize': pageSize,
      },
    );
    final value = unwrapEnvelope(res.data);
    return PagedIdentityArchive.fromJson(
      value is Map<String, dynamic> ? value : const {},
    );
  }

  Future<List<PasswordArchiveEntry>> getUserPasswordArchive({
    required String targetUserId,
    int currentPage = 1,
    int pageSize = 20,
  }) async {
    final res = await _dio.get(
      ApiEndpoints.userPasswordArchive,
      queryParameters: {
        'TargetUserId': targetUserId,
        'CurrentPage': currentPage,
        'PageSize': pageSize,
      },
    );
    final value = unwrapEnvelope(res.data);
    final items = value is Map ? value['items'] : null;
    if (items is! List) return const [];
    return items
        .map((e) => PasswordArchiveEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Same endpoint as [getUserPasswordArchive], but keeps `Paged<T>`
  /// metadata for the full history screen — `pageSize=10`, matching the
  /// reference's `PasswordArchiveComponent`.
  Future<PagedPasswordArchive> getUserPasswordArchivePage({
    required String targetUserId,
    required int currentPage,
    int pageSize = 10,
  }) async {
    final res = await _dio.get(
      ApiEndpoints.userPasswordArchive,
      queryParameters: {
        'TargetUserId': targetUserId,
        'CurrentPage': currentPage,
        'PageSize': pageSize,
      },
    );
    final value = unwrapEnvelope(res.data);
    return PagedPasswordArchive.fromJson(
      value is Map<String, dynamic> ? value : const {},
    );
  }

  Future<void> exportAccountData() => _dio.post(ApiEndpoints.exportAccountData);

  /// Returns the fresh `{token, refreshToken}` pair the backend re-issues
  /// on a successful password change.
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final res = await _dio.post(
      ApiEndpoints.changePassword,
      data: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
    return unwrapEnvelopeAsMap(res.data);
  }

  /// Returns `{userId, token, codeExpiryDate}` — `userId`/`token` must be
  /// echoed back in [verifyEmailChange] to complete the change.
  Future<Map<String, dynamic>> initiateEmailChange(String newEmail) async {
    final res = await _dio.put(
      ApiEndpoints.initiateEmailChange,
      data: {'newEmail': newEmail},
    );
    return unwrapEnvelopeAsMap(res.data);
  }

  Future<void> resendEmailChangeCode() =>
      _dio.put(ApiEndpoints.resendEmailChangeCode);

  /// Returns the fresh `{token, refreshToken}` pair the backend re-issues
  /// once the new email is confirmed.
  Future<Map<String, dynamic>> verifyEmailChange({
    required String userId,
    required String token,
    required String code,
  }) async {
    final res = await _dio.put(
      ApiEndpoints.verifyEmailChange,
      data: {'userId': userId, 'token': token, 'code': code},
    );
    return unwrapEnvelopeAsMap(res.data);
  }
}
