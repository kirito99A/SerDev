import '../../../core/network/api_failure.dart';
import 'account_settings_api.dart';
import 'account_settings_models.dart';

class AccountSettingsRepository {
  AccountSettingsRepository(this._api);
  final AccountSettingsApi _api;

  Future<ApiResult<UserInformation>> getUserInformation() =>
      guardApiCall(_api.getUserInformation);

  Future<ApiResult<UserSecurityDetails>> getUserSecurityDetails() =>
      guardApiCall(_api.getUserSecurityDetails);

  Future<ApiResult<void>> updateUsername(String newUserName) =>
      guardApiCall(() => _api.updateUsername(newUserName));

  Future<ApiResult<void>> updatePreferredLanguage(String newLanguage) =>
      guardApiCall(() => _api.updatePreferredLanguage(newLanguage));

  Future<ApiResult<void>> changeMfaProvider(String newProvider) =>
      guardApiCall(() => _api.changeMfaProvider(newProvider));

  Future<ApiResult<void>> enableMfa(String mfaProvider) =>
      guardApiCall(() => _api.enableMfa(mfaProvider));

  Future<ApiResult<void>> disableMfa() => guardApiCall(_api.disableMfa);

  Future<ApiResult<void>> changeDefaultCommunicationMethod(String newMethod) =>
      guardApiCall(() => _api.changeDefaultCommunicationMethod(newMethod));

  Future<ApiResult<AuthenticatorSetup>> initiateAuthenticatorRegistration() =>
      guardApiCall(_api.initiateAuthenticatorRegistration);

  Future<ApiResult<void>> completeAuthenticatorRegistration(String code) =>
      guardApiCall(() => _api.completeAuthenticatorRegistration(code));

  Future<ApiResult<void>> removeAuthenticatorApp() =>
      guardApiCall(_api.removeAuthenticatorApp);

  Future<ApiResult<List<Passkey>>> getUserPasskeys() =>
      guardApiCall(_api.getUserPasskeys);

  Future<ApiResult<void>> removePasskey(String passkeyId) =>
      guardApiCall(() => _api.removePasskey(passkeyId));

  Future<ApiResult<Map<String, dynamic>>> initialRecoveryEmailChange(
    String newEmail,
  ) => guardApiCall(() => _api.initialRecoveryEmailChange(newEmail));

  Future<ApiResult<void>> resendRecoveryEmailChangeCode(String token) =>
      guardApiCall(() => _api.resendRecoveryEmailChangeCode(token));

  Future<ApiResult<void>> verifyRecoveryEmailChange({
    required String userId,
    required String token,
    required String code,
  }) => guardApiCall(
    () => _api.verifyRecoveryEmailChange(
      userId: userId,
      token: token,
      code: code,
    ),
  );

  Future<ApiResult<List<ArchiveEntry>>> getUserArchive({
    required String targetUserId,
    int currentPage = 1,
  }) => guardApiCall(
    () => _api.getUserArchive(
      targetUserId: targetUserId,
      currentPage: currentPage,
    ),
  );

  Future<ApiResult<PagedArchive>> getUserArchivePage({
    required String targetUserId,
    required int currentPage,
  }) => guardApiCall(
    () => _api.getUserArchivePage(
      targetUserId: targetUserId,
      currentPage: currentPage,
    ),
  );

  Future<ApiResult<List<IdentityArchiveEntry>>> getUserIdentityArchive({
    required String targetUserId,
    int currentPage = 1,
  }) => guardApiCall(
    () => _api.getUserIdentityArchive(
      targetUserId: targetUserId,
      currentPage: currentPage,
    ),
  );

  Future<ApiResult<PagedIdentityArchive>> getUserIdentityArchivePage({
    required String targetUserId,
    required int currentPage,
  }) => guardApiCall(
    () => _api.getUserIdentityArchivePage(
      targetUserId: targetUserId,
      currentPage: currentPage,
    ),
  );

  Future<ApiResult<List<PasswordArchiveEntry>>> getUserPasswordArchive({
    required String targetUserId,
    int currentPage = 1,
  }) => guardApiCall(
    () => _api.getUserPasswordArchive(
      targetUserId: targetUserId,
      currentPage: currentPage,
    ),
  );

  Future<ApiResult<PagedPasswordArchive>> getUserPasswordArchivePage({
    required String targetUserId,
    required int currentPage,
  }) => guardApiCall(
    () => _api.getUserPasswordArchivePage(
      targetUserId: targetUserId,
      currentPage: currentPage,
    ),
  );

  Future<ApiResult<void>> exportAccountData() =>
      guardApiCall(_api.exportAccountData);

  Future<ApiResult<Map<String, dynamic>>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => guardApiCall(
    () => _api.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    ),
  );

  Future<ApiResult<Map<String, dynamic>>> initiateEmailChange(
    String newEmail,
  ) => guardApiCall(() => _api.initiateEmailChange(newEmail));

  Future<ApiResult<void>> resendEmailChangeCode() =>
      guardApiCall(_api.resendEmailChangeCode);

  Future<ApiResult<Map<String, dynamic>>> verifyEmailChange({
    required String userId,
    required String token,
    required String code,
  }) => guardApiCall(
    () => _api.verifyEmailChange(userId: userId, token: token, code: code),
  );
}
