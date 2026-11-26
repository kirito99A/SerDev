import 'dart:math';

import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';

/// Attaches a per-installation device token to every request, as requested
/// by the backend team. The token is a random 32-character hex string
/// generated once and persisted — it identifies the installation, not the
/// logged-in session, so it stays stable across login/logout.
class DeviceTokenInterceptor extends Interceptor {
  DeviceTokenInterceptor(this._storage);

  final SecureStorageService _storage;

  static const _headerName = 'X-Device-Token';

  Future<String>? _pendingToken;

  Future<String> _getOrCreateToken() {
    return _pendingToken ??= _resolveToken();
  }

  Future<String> _resolveToken() async {
    final existing = await _storage.readDeviceToken();
    if (existing != null && existing.isNotEmpty) return existing;

    final generated = _generateToken();
    await _storage.saveDeviceToken(generated);
    return generated;
  }

  String _generateToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _getOrCreateToken();
    options.headers[_headerName] = token;
    handler.next(options);
  }
}
