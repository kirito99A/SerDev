import '../../../core/network/api_failure.dart';
import 'notification_model.dart';
import 'notifications_api.dart';

class NotificationsRepository {
  NotificationsRepository(this._api);
  final NotificationsApi _api;

  Future<ApiResult<List<AppNotification>>> getNotifications({
    int currentPage = 1,
  }) => guardApiCall(() => _api.getNotifications(currentPage: currentPage));

  Future<ApiResult<void>> markAllRead() => guardApiCall(_api.markAllRead);

  Future<ApiResult<void>> markSingleRead(String notificationId) =>
      guardApiCall(() => _api.markSingleRead(notificationId));
}
