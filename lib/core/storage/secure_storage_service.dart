import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Single source of truth for the access token — replaces the old
/// AuthInterceptor pattern of stashing the same token under three different
/// SharedPreferences keys in plaintext.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _accessTokenKey = 'access_token';
  static const _userIdKey = 'user_id';
  static const _deviceTokenKey = 'device_token';

  final FlutterSecureStorage _storage;

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: _accessTokenKey, value: token);

  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  Future<void> saveUserId(String userId) =>
      _storage.write(key: _userIdKey, value: userId);

  Future<String?> readUserId() => _storage.read(key: _userIdKey);

  // Not cleared by [clear] — this identifies the installation itself, not
  // the logged-in session, so it must survive logout.
  Future<String?> readDeviceToken() => _storage.read(key: _deviceTokenKey);

  Future<void> saveDeviceToken(String token) =>
      _storage.write(key: _deviceTokenKey, value: token);

  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _userIdKey);
  }
}
