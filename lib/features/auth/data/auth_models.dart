/// Response of `POST Login/with-password`. Flat shape straight off the
/// live OpenAPI spec — not wrapped in `value`/`data` like the old client
/// assumed.
class LoginResponse {
  const LoginResponse({
    this.userId,
    this.deviceId,
    this.accessToken,
    this.challengeToken,
    this.suspendedUntil,
    this.suspensionReason,
    required this.requiresTwoFactor,
    required this.isMfaRequired,
    this.mfaProviderType,
  });

  final String? userId;
  final String? deviceId;
  final String? accessToken;
  final String? challengeToken;
  final String? suspendedUntil;
  final String? suspensionReason;
  final bool requiresTwoFactor;
  final bool isMfaRequired;
  final String? mfaProviderType;

  bool get isSuspended => suspendedUntil != null && suspendedUntil!.isNotEmpty;
  bool get needsTfaChallenge => requiresTwoFactor || isMfaRequired;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    userId: _stringValue(json, 'userId', 'user_id'),
    deviceId: _stringValue(json, 'deviceId', 'device_id'),
    accessToken: _stringValue(json, 'accessToken', 'access_token', 'token'),
    challengeToken: _stringValue(json, 'challengeToken', 'challenge_token'),
    suspendedUntil: _stringValue(json, 'suspendedUntil', 'suspended_until'),
    suspensionReason: _stringValue(
      json,
      'suspensionReason',
      'suspension_reason',
    ),
    requiresTwoFactor:
        json['requiresTwoFactor'] == true ||
        json['requires_two_factor'] == true,
    isMfaRequired:
        json['isMfaRequired'] == true || json['is_mfa_required'] == true,
    mfaProviderType: _stringValue(json, 'mfaProviderType', 'mfa_provider_type'),
  );

  static String? _stringValue(
    Map<String, dynamic> json,
    String key, [
    String? alternate,
    String? secondAlternate,
  ]) {
    final value =
        json[key] ??
        (alternate == null ? null : json[alternate]) ??
        (secondAlternate == null ? null : json[secondAlternate]);
    return value?.toString();
  }
}

/// Shared shape of `Registeration` and `Registeration/verify-user` /
/// `resend-verify-code` responses.
class RegistrationResponse {
  const RegistrationResponse({
    required this.userId,
    this.token,
    this.isProfileCompleted,
    this.accessToken,
  });

  final String userId;
  final String? token;
  final bool? isProfileCompleted;
  final String? accessToken;

  factory RegistrationResponse.fromJson(Map<String, dynamic> json) =>
      RegistrationResponse(
        userId: json['userId']?.toString() ?? '',
        token: json['token']?.toString(),
        isProfileCompleted: json['isProfileCompleted'] as bool?,
        accessToken: json['accessToken']?.toString(),
      );
}
