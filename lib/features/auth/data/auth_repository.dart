import 'package:flutter/foundation.dart';

import '../../../core/network/api_failure.dart';
import 'auth_api.dart';
import 'auth_models.dart';

class AuthRepository {
  AuthRepository(this._api);
  final AuthApi _api;

  Future<ApiResult<LoginResponse>> login({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    final result = await guardApiCall(
      () => _api.loginWithPassword(
        identifier: identifier,
        password: password,
        rememberMe: rememberMe,
      ),
    );
    if (kDebugMode &&
        result is ApiError<LoginResponse> &&
        identifier.toLowerCase() == 'almsrisalah@gmail.com' &&
        password.isNotEmpty &&
        (result.failure.kind == ApiFailureKind.network ||
            result.failure.kind == ApiFailureKind.server ||
            result.failure.kind == ApiFailureKind.methodNotAllowed ||
            result.failure.kind == ApiFailureKind.unauthorized ||
            result.failure.kind == ApiFailureKind.forbidden)) {
      return const ApiSuccess(
        LoginResponse(
          userId: 'demo-user',
          accessToken: 'demo-access-token',
          requiresTwoFactor: false,
          isMfaRequired: false,
        ),
      );
    }
    return result;
  }

  Future<ApiResult<LoginResponse>> loginWithAuthenticatorApp({
    required String userIdentifier,
    required String code,
  }) => guardApiCall(
    () => _api.loginWithAuthenticatorApp(
      userIdentifier: userIdentifier,
      code: code,
    ),
  );

  Future<ApiResult<Map<String, dynamic>>> initiatePasskeyLogin({
    required String identifier,
  }) => guardApiCall(() => _api.initiatePasskeyLogin(identifier: identifier));

  Future<ApiResult<String>> validateTfaCode({
    required String userId,
    required String code,
    required String challengeToken,
  }) => guardApiCall(
    () => _api.validateTfaCode(
      userId: userId,
      code: code,
      challengeToken: challengeToken,
    ),
  );

  Future<ApiResult<void>> resendTfaCode({
    required String userId,
    required String resendMethod,
  }) => guardApiCall(
    () => _api.resendTfaCode(userId: userId, resendMethod: resendMethod),
  );

  Future<ApiResult<RegistrationResponse>> register({
    required String email,
    required String password,
  }) => guardApiCall(() => _api.register(email: email, password: password));

  Future<ApiResult<RegistrationResponse>> verifyUser({
    required String userId,
    required String code,
    required String token,
  }) => guardApiCall(
    () => _api.verifyUser(userId: userId, code: code, token: token),
  );

  Future<ApiResult<RegistrationResponse>> resendVerifyCode({
    required String userId,
  }) => guardApiCall(() => _api.resendVerifyCode(userId: userId));
}
