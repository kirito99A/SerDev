import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';

/// Attaches the bearer token to every request except the handful of public
/// identity endpoints (login, register, verify, resend-code) — mirrors
/// SNS.Web's auth interceptor / guest guard split.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage);

  final SecureStorageService _storage;

  static const _publicPathFragments = [
    'login/with-password',
    'login/resend-tfa-code',
    'login/validate-tfa-code',
    'registeration',
  ];

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.path.toLowerCase();
    final isPublic = _publicPathFragments.any(path.contains);

    if (!isPublic) {
      final token = await _storage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }
}
