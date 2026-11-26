import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/envelope.dart';
import 'auth_models.dart';

/// Thin, typed wrapper around the identity endpoints this app uses. Kept
/// separate from [AuthRepository] so the raw Dio calls stay swappable/
/// mockable in tests.
class AuthApi {
  AuthApi(this._dio);
  final Dio _dio;

  /// The `Registeration` family wraps its body in `{value, isSuccess,
  /// statusCode}` and — verified live against the server — sometimes ships
  /// that envelope with a non-2xx HTTP status (e.g. 403) even though
  /// `isSuccess: true` and `value` carries a perfectly usable
  /// userId/token to resume the flow with. Dio treats the non-2xx as an
  /// exception; this re-derives success from the body when that happens
  /// instead of surfacing a false error. A `false` `isSuccess` still
  /// rethrows as a real failure.
  Future<RegistrationResponse> _postRegistrationEnvelope(
    String path,
    Map<String, dynamic> data,
  ) async {
    try {
      final res = await _dio.post(path, data: data);
      if (kDebugMode) {
        debugPrint('AUTH_FLOW [$path] response: ${res.data}');
      }
      return RegistrationResponse.fromJson(unwrapEnvelopeAsMap(res.data));
    } on DioException catch (e) {
      final body = e.response?.data;
      if (kDebugMode) {
        debugPrint('AUTH_FLOW [$path] error ${e.response?.statusCode}: $body');
      }
      if (body is Map<String, dynamic> && body['isSuccess'] == true) {
        return RegistrationResponse.fromJson(unwrapEnvelopeAsMap(body));
      }
      rethrow;
    }
  }

  /// Verified live: a *successful* login now returns HTTP 200 with the
  /// payload wrapped in `{value, isSuccess, statusCode}` — same envelope
  /// as the Registeration family, just this time on a clean 2xx instead
  /// of the 403-with-success quirk. `unwrapEnvelopeAsMap` handles both a
  /// wrapped and a flat body, so this works either way the backend ships it.
  Future<LoginResponse> loginWithPassword({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    final res = await _dio.post(
      ApiEndpoints.loginWithPassword,
      data: {
        'identifier': identifier,
        'password': password,
        'rememberMe': rememberMe,
      },
    );
    final payload = unwrapEnvelope(res.data);
    if (payload is! Map) {
      throw const FormatException('Login response did not contain an object');
    }
    return LoginResponse.fromJson(Map<String, dynamic>.from(payload));
  }

  Future<LoginResponse> loginWithAuthenticatorApp({
    required String userIdentifier,
    required String code,
  }) async {
    final res = await _dio.post(
      ApiEndpoints.loginWithAuthenticatorApp,
      data: {'userIdentifier': userIdentifier, 'code': code},
    );
    return LoginResponse.fromJson(unwrapEnvelopeAsMap(res.data));
  }

  /// Fetches the WebAuthn assertion challenge for passkey sign-in. Note:
  /// this app has no FIDO2/WebAuthn plugin wired in yet, so there is no
  /// way to actually sign the returned challenge with a platform
  /// passkey — this call succeeds, but [completePasskeyLogin] can't be
  /// reached from the UI until that native integration exists.
  Future<Map<String, dynamic>> initiatePasskeyLogin({
    required String identifier,
  }) async {
    final res = await _dio.post(
      ApiEndpoints.initiatePasskeyLogin,
      data: {'identifier': identifier},
    );
    return unwrapEnvelopeAsMap(res.data);
  }

  Future<String> validateTfaCode({
    required String userId,
    required String code,
    required String challengeToken,
  }) async {
    final res = await _dio.post(
      ApiEndpoints.loginValidateTfaCode,
      data: {'userId': userId, 'code': code, 'token': challengeToken},
    );
    return unwrapEnvelopeAsMap(res.data)['token']?.toString() ?? '';
  }

  Future<void> resendTfaCode({
    required String userId,
    required String resendMethod,
  }) {
    return _dio.post(
      ApiEndpoints.loginResendTfaCode,
      data: {'userId': userId, 'resendMethod': resendMethod},
    );
  }

  Future<RegistrationResponse> register({
    required String email,
    required String password,
  }) => _postRegistrationEnvelope(ApiEndpoints.register, {
    'email': email,
    'password': password,
  });

  Future<RegistrationResponse> verifyUser({
    required String userId,
    required String code,
    required String token,
  }) => _postRegistrationEnvelope(ApiEndpoints.verifyUser, {
    'userId': userId,
    'code': code,
    'token': token,
  });

  /// Also mints a fresh verification token (same response shape as
  /// [register]/[verifyUser]) — verified live: a `verify-user` attempt
  /// invalidates its challenge token even when it fails (500/404 on
  /// retrying with the same token+code), so callers MUST swap in this new
  /// token before letting the user try again.
  Future<RegistrationResponse> resendVerifyCode({required String userId}) =>
      _postRegistrationEnvelope(ApiEndpoints.resendVerifyCode, {
        'userId': userId,
      });
}
