/// Unwraps this API's common `{value, isSuccess, statusCode}` response
/// envelope. Verified live across many endpoints (Login, Registeration,
/// Profiles/base, username-available, ...) that the *actual* runtime
/// response wraps the real payload in `value` even where the OpenAPI spec
/// documents a flat/bare shape — one of these went unnoticed because it
/// fails silently: `Profiles/base`'s `id` field parsed as an empty
/// string instead of throwing, which then produced malformed URLs
/// downstream (e.g. `Follows//followers`).
///
/// Safe to call on an already-flat response too — it only unwraps when
/// the envelope shape is actually present.
dynamic unwrapEnvelope(dynamic data) {
  if (data is Map &&
      data.containsKey('isSuccess') &&
      data.containsKey('value')) {
    return data['value'];
  }
  return data;
}

/// [unwrapEnvelope] for the common case where the unwrapped payload is a
/// JSON object.
Map<String, dynamic> unwrapEnvelopeAsMap(dynamic data) {
  return unwrapEnvelope(data) as Map<String, dynamic>;
}
