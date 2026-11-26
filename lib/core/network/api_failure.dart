import 'package:dio/dio.dart';

/// Buckets an API error into what the UI actually needs to branch on.
/// Maps to the RFC-7807 ProblemDetails shape ({type,title,status,detail,
/// instance}) every error response in the spec uses.
enum ApiFailureKind {
  network,
  unauthorized,
  forbidden,
  methodNotAllowed,
  notFound,
  validation,
  tooManyRequests,
  server,
  unknown,
}

class ApiFailure {
  const ApiFailure({
    required this.kind,
    this.statusCode,
    this.detail,
    this.title,
    this.rawBody,
    this.exceptionMessage,
  });

  final ApiFailureKind kind;
  final int? statusCode;
  final String? detail;
  final String? title;

  /// The raw, unparsed response body text — populated whenever the server
  /// returned *something* that didn't match either the ProblemDetails or
  /// the `{value,isSuccess,statusCode}` envelope shape (e.g. a bare 500
  /// with an empty or non-JSON body). Kept separate from [detail] so UI
  /// code can choose whether to show this developer-facing detail.
  final String? rawBody;

  /// Dio's own exception message (e.g. "Http status error [500]"), the
  /// last-resort fallback when there's no response body at all — the
  /// `verify-user` 500s observed live from the backend had none.
  final String? exceptionMessage;

  /// Always non-null, developer-facing: status code plus whatever detail
  /// is available, falling back through detail -> raw body -> the Dio
  /// exception's own message -> a final "no details" marker. Intended for
  /// screens that want to surface *why* a call failed instead of a
  /// generic "something went wrong" — most useful while a backend issue
  /// like the Redis-outage 500s is actively being diagnosed.
  String get debugMessage {
    final codePart = statusCode != null ? '[$statusCode] ' : '';
    final bodyPart =
        detail ?? rawBody ?? exceptionMessage ?? '(no response body)';
    return '$codePart$bodyPart';
  }

  factory ApiFailure.fromDioException(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return ApiFailure(
        kind: ApiFailureKind.network,
        exceptionMessage: e.message,
      );
    }

    final response = e.response;
    final status = response?.statusCode;
    final data = response?.data;

    String? detail;
    String? title;
    String? rawBody;
    if (data is Map) {
      // Most endpoints use RFC-7807 ProblemDetails ({detail,title}); a
      // handful (Registeration, MFA, ...) instead use a
      // {value,isSuccess,statusCode:{category,code}} envelope with no
      // human-readable message at all — surface the business code so the
      // failure isn't a silent "something went wrong".
      detail =
          data['detail']?.toString() ??
          data['message']?.toString() ??
          data['errors']?.toString();
      title = data['title']?.toString();
      if (detail == null && data['statusCode'] is Map) {
        final sc = data['statusCode'] as Map;
        final category = sc['category'];
        final code = sc['code'];
        if (category != null || code != null) {
          detail = '$category ${code ?? ''}'.trim();
        }
      }
    } else if (data != null) {
      // Non-JSON / non-Map body (plain text, HTML error page, or empty
      // string) — keep it as-is so debugMessage can still show something.
      final text = data.toString();
      if (text.isNotEmpty) rawBody = text;
    }

    final kind = switch (status) {
      401 => ApiFailureKind.unauthorized,
      403 => ApiFailureKind.forbidden,
      405 => ApiFailureKind.methodNotAllowed,
      404 => ApiFailureKind.notFound,
      400 || 409 || 422 => ApiFailureKind.validation,
      429 => ApiFailureKind.tooManyRequests,
      int s when s >= 500 => ApiFailureKind.server,
      _ => ApiFailureKind.unknown,
    };

    return ApiFailure(
      kind: kind,
      statusCode: status,
      detail: detail,
      title: title,
      rawBody: rawBody,
      exceptionMessage: e.message,
    );
  }
}

/// Lightweight result type so feature repositories don't leak Dio types
/// (or throw) into the presentation layer.
sealed class ApiResult<T> {
  const ApiResult();
}

class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.data);
  final T data;
}

class ApiError<T> extends ApiResult<T> {
  const ApiError(this.failure);
  final ApiFailure failure;
}

Future<ApiResult<T>> guardApiCall<T>(Future<T> Function() call) async {
  try {
    return ApiSuccess(await call());
  } on DioException catch (e) {
    return ApiError(ApiFailure.fromDioException(e));
  } catch (e) {
    // Anything that isn't a DioException (a bad cast while parsing a
    // response body, for instance) would otherwise escape this as an
    // uncaught exception and crash to the red/black error screen instead
    // of a friendly message — every repository funnels through here, so
    // this is the one place that needs to catch it.
    return ApiError(
      ApiFailure(kind: ApiFailureKind.unknown, exceptionMessage: e.toString()),
    );
  }
}
