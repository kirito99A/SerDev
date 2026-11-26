import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syrian_devs_app/core/network/device_token_interceptor.dart';
import 'package:syrian_devs_app/core/storage/secure_storage_service.dart';

/// Overrides only the device-token methods so the test never touches the
/// real FlutterSecureStorage platform channel (unavailable in plain
/// `flutter_test`).
class _InMemorySecureStorageService extends SecureStorageService {
  String? _deviceToken;

  @override
  Future<String?> readDeviceToken() async => _deviceToken;

  @override
  Future<void> saveDeviceToken(String token) async => _deviceToken = token;
}

class _CapturingAdapter implements HttpClientAdapter {
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _buildDio(SecureStorageService storage, _CapturingAdapter adapter) {
  return Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..httpClientAdapter = adapter
    ..interceptors.add(DeviceTokenInterceptor(storage));
}

void main() {
  group('DeviceTokenInterceptor', () {
    late _InMemorySecureStorageService storage;

    setUp(() {
      storage = _InMemorySecureStorageService();
    });

    test('attaches a strictly 32-char hex device token', () async {
      final adapter = _CapturingAdapter();
      final dio = _buildDio(storage, adapter);

      await dio.get('/ping');

      final header = adapter.lastRequest!.headers['X-Device-Token'] as String;
      expect(header, matches(RegExp(r'^[0-9a-f]{32}$')));
    });

    test('reuses the same token across repeated requests', () async {
      final adapter = _CapturingAdapter();
      final dio = _buildDio(storage, adapter);

      await dio.get('/ping');
      final first = adapter.lastRequest!.headers['X-Device-Token'];

      await dio.get('/ping');
      final second = adapter.lastRequest!.headers['X-Device-Token'];

      expect(second, equals(first));
    });

    test(
      'persists across a fresh Dio/interceptor instance (simulated app restart)',
      () async {
        final adapter1 = _CapturingAdapter();
        await _buildDio(storage, adapter1).get('/ping');
        final first = adapter1.lastRequest!.headers['X-Device-Token'];

        // Same underlying storage, brand-new interceptor instance — mirrors
        // what happens on a real app relaunch.
        final adapter2 = _CapturingAdapter();
        await _buildDio(storage, adapter2).get('/ping');
        final second = adapter2.lastRequest!.headers['X-Device-Token'];

        expect(second, equals(first));
      },
    );
  });
}
