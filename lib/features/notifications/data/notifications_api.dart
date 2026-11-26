import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/envelope.dart';
import 'notification_model.dart';

class NotificationsApi {
  NotificationsApi(this._dio);
  final Dio _dio;

  /// Verified live: despite being a GET, this endpoint's `[FromBody]`
  /// binding on `GetNotificationsQuery` genuinely requires a JSON request
  /// body (query params alone 400 with "A non-empty request body is
  /// required") — Dio supports sending a body on GET, unlike a browser
  /// fetch/plain HttpClient. Response shape is parsed defensively (plain
  /// array, `{items:[...]}` page wrapper, or a single object) on top of
  /// unwrapping the usual `{value,...}` envelope, since which of those
  /// this endpoint actually uses hasn't been pinned down live yet.
  Future<List<AppNotification>> getNotifications({
    bool? isRead,
    int currentPage = 1,
    int pageSize = 20,
  }) async {
    final res = await _dio.get(
      ApiEndpoints.userNotifications,
      data: {'currentPage': currentPage, 'pageSize': pageSize, 'isRead': isRead}
        ..removeWhere((_, v) => v == null),
    );
    final data = unwrapEnvelope(res.data);
    if (data is List) {
      return data
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    if (data is Map<String, dynamic>) {
      final items = data['items'];
      if (items is List) {
        return items
            .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [AppNotification.fromJson(data)];
    }
    return const [];
  }

  Future<void> markAllRead() =>
      _dio.post(ApiEndpoints.markAllNotificationsRead);

  Future<void> markSingleRead(String notificationId) => _dio.post(
    ApiEndpoints.markSingleNotificationRead,
    data: {'notificationId': notificationId},
  );
}
