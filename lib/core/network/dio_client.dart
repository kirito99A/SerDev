import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_endpoints.dart';
import 'auth_event_bus.dart';
import 'auth_interceptor.dart';
import 'device_token_interceptor.dart';
import 'unauthorized_interceptor.dart';
import '../storage/secure_storage_service.dart';

Dio buildDioClient({
  required SecureStorageService storage,
  required AuthEventBus authEventBus,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.addAll([
    AuthInterceptor(storage),
    DeviceTokenInterceptor(storage),
    UnauthorizedInterceptor(() async => authEventBus.notifyUnauthorized()),
    if (kDebugMode)
      LogInterceptor(
        requestHeader: false,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        logPrint: (o) => debugPrint('DIO: $o'),
      ),
  ]);

  return dio;
}
