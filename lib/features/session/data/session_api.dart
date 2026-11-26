import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/envelope.dart';
import 'session_models.dart';

class SessionApi {
  SessionApi(this._dio);
  final Dio _dio;

  Future<void> logout() => _dio.post(ApiEndpoints.logout);

  Future<ActiveSessionsAndDevices> getActiveSessionsAndDevices() async {
    final res = await _dio.get(ApiEndpoints.userActiveSessionsAndDevices);
    return ActiveSessionsAndDevices.fromJson(unwrapEnvelopeAsMap(res.data));
  }

  Future<void> logoutFromSession(String sessionId) {
    return _dio.post(
      ApiEndpoints.logoutFromSession,
      data: {'sessionId': sessionId},
    );
  }

  Future<void> logoutFromOtherDevices() =>
      _dio.post(ApiEndpoints.logoutFromOtherDevices);
}
