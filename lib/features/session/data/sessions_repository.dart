import '../../../core/network/api_failure.dart';
import 'session_api.dart';
import 'session_models.dart';

/// Wraps the device/session-management endpoints in the same
/// [ApiResult] pattern the rest of the app uses — kept separate from
/// [SessionApi]'s bare `logout()` since that one is intentionally
/// best-effort (see [SessionController.logout]), while these need proper
/// success/error feedback in the UI.
class SessionsRepository {
  SessionsRepository(this._api);
  final SessionApi _api;

  Future<ApiResult<ActiveSessionsAndDevices>> getActiveSessionsAndDevices() =>
      guardApiCall(() => _api.getActiveSessionsAndDevices());

  Future<ApiResult<void>> logoutFromSession(String sessionId) =>
      guardApiCall(() => _api.logoutFromSession(sessionId));

  Future<ApiResult<void>> logoutFromOtherDevices() =>
      guardApiCall(() => _api.logoutFromOtherDevices());
}
