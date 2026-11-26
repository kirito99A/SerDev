import 'package:dio/dio.dart';

/// Central place to react to a 401: clear the stored session and let
/// whoever owns app-level state (the session controller) redirect to
/// login. Without this, an expired token used to just show a generic
/// "something went wrong" on every screen.
class UnauthorizedInterceptor extends Interceptor {
  UnauthorizedInterceptor(this._onUnauthorized);

  final Future<void> Function() _onUnauthorized;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      _onUnauthorized();
    }
    handler.next(err);
  }
}
