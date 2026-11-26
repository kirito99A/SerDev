/// Endpoint paths, grouped by API tag exactly as documented in the live
/// OpenAPI spec at `<baseUrl>/openapi/v1.json` ("Syrian Developers Network
/// API v1"). Only endpoints used by this app's current scope are listed —
/// see the project plan for what's deferred (passkeys, MFA setup, admin,
/// archive, sessions/devices UI).
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.syrian-devs.duckdns.org';

  // ---- identity / security-sessions / Login ----
  static const String loginWithPassword =
      '/api/v1/identity/security-sessions/Login/with-password';
  static const String loginWithAuthenticatorApp =
      '/api/v1/identity/security-sessions/Login/with-authenticator-app';
  static const String loginResendTfaCode =
      '/api/v1/identity/security-sessions/Login/resend-tfa-code';
  static const String loginValidateTfaCode =
      '/api/v1/identity/security-sessions/Login/validate-tfa-code';
  static const String initiatePasskeyLogin =
      '/api/v1/identity/security-sessions/Login/initiate-passkey-login';
  static const String completePasskeyLogin =
      '/api/v1/identity/security-sessions/Login/complete-passkey-login';

  // ---- identity / security-sessions / SessionsManagement ----
  static const String logout =
      '/api/v1/identity/security-sessions/SessionsManagement/logout';
  static const String logoutFromSession =
      '/api/v1/identity/security-sessions/SessionsManagement/logout-from-session';
  static const String logoutFromOtherDevices =
      '/api/v1/identity/security-sessions/SessionsManagement/logout-from-other-devices';
  static const String userActiveSessionsAndDevices =
      '/api/v1/identity/security-sessions/SessionsManagement/user-active-sessions-and-devices';

  // ---- identity / users / Registeration ----
  static const String register = '/api/v1/identity/users/Registeration';
  static const String resendVerifyCode =
      '/api/v1/identity/users/Registeration/resend-verify-code';
  static const String verifyUser =
      '/api/v1/identity/users/Registeration/verify-user';

  // ---- identity / users / UserManagement ----
  static const String userInformation =
      '/api/v1/identity/users/UserManagement/user-information';
  static const String userSecurityDetails =
      '/api/v1/identity/users/UserManagement/user-security-details';
  static const String updateUsername =
      '/api/v1/identity/users/UserManagement/update-username';
  static const String updateUserPreferredLanguage =
      '/api/v1/identity/users/UserManagement/update-user-preferred-language';
  static const String usernameAvailable =
      '/api/v1/identity/users/UserManagement/username-available';

  // ---- identity / security-settings / MfaManagement ----
  static const String changeMfaProvider =
      '/api/v1/identity/security-settings/MfaManagement/change-mfa-provider';
  static const String enableMfa =
      '/api/v1/identity/security-settings/MfaManagement/enable-mfa';
  static const String disableMfa =
      '/api/v1/identity/security-settings/MfaManagement/disable-mfa';
  static const String changeDefaultCommunicationMethod =
      '/api/v1/identity/security-settings/MfaManagement/change-default-communication-method';
  static const String initiateAuthenticatorRegistration =
      '/api/v1/identity/security-settings/MfaManagement/initiate-authenticator-registration';
  static const String completeAuthenticatorRegistration =
      '/api/v1/identity/security-settings/MfaManagement/complete-authenticator-registration';
  static const String removeAuthenticatorApp =
      '/api/v1/identity/security-settings/MfaManagement/authenticator-app';
  static const String initiatePasskeyRegistration =
      '/api/v1/identity/security-settings/MfaManagement/initiate-passkey-registration';
  static const String completePasskeyRegistration =
      '/api/v1/identity/security-settings/MfaManagement/complete-passkey-registration';
  static const String userPasskeys =
      '/api/v1/identity/security-settings/MfaManagement/user-passkeys';
  static const String removePasskey =
      '/api/v1/identity/security-settings/MfaManagement/remove-passkey';
  static const String initialRecoveryEmailChange =
      '/api/v1/identity/security-settings/MfaManagement/initial-recovery-email-change';
  static const String resendRecoveryEmailChangeCode =
      '/api/v1/identity/security-settings/MfaManagement/resend-recovery-email-change-verification-code';
  // Backend route bug: the controller's [HttpPost] attribute literally
  // starts with a hyphen ("-verify-recovery-email-change") — verified
  // against `MfaManagementController.cs`, not a typo on our side.
  static const String verifyRecoveryEmailChange =
      '/api/v1/identity/security-settings/MfaManagement/-verify-recovery-email-change';

  // ---- identity / password-management / PasswordManagement ----
  // Note the doubled "password-management" segment — the controller's
  // own [Route] prefix already includes it, and `[controller]` then
  // resolves to "PasswordManagement" again. Verified against the actual
  // backend route attribute, not a typo on our side.
  static const String changePassword =
      '/api/v1/identity/password-management/PasswordManagement/change-password';

  // ---- identity / security-settings / EmailChange ----
  static const String initiateEmailChange =
      '/api/v1/identity/security-settings/EmailChange/initiate-email-change';
  static const String resendEmailChangeCode =
      '/api/v1/identity/security-settings/EmailChange/resend-email-change-code';
  static const String verifyEmailChange =
      '/api/v1/identity/security-settings/EmailChange/verify-email-change';

  // ---- identity / ArchiveManagement ----
  static const String userArchive =
      '/api/v1/identity/ArchiveManagement/user-archive';
  static const String userIdentityArchive =
      '/api/v1/identity/ArchiveManagement/user-identity-archive';
  static const String userPasswordArchive =
      '/api/v1/identity/ArchiveManagement/user-password-archive';
  static const String exportAccountData =
      '/api/v1/identity/ArchiveManagement/export-account-data';

  // ---- identity / Notifications ----
  static const String userNotifications =
      '/api/v1/identity/Notifications/user-notification';
  static const String markAllNotificationsRead =
      '/api/v1/identity/Notifications/mark-all-notification-as-read';
  static const String markSingleNotificationRead =
      '/api/v1/identity/Notifications/mark-single-notification-as-read';

  // ---- profiles / Profiles ----
  static const String createProfile = '/api/v1/profiles/Profiles';
  static const String profileBase = '/api/v1/profiles/Profiles/base';
  static const String profileBasicInformation =
      '/api/v1/profiles/Profiles/basic-information';
  static const String profilePicture =
      '/api/v1/profiles/Profiles/profile-picture';
  static const String profileSocialLinks =
      '/api/v1/profiles/Profiles/social-links';
  static const String profileSkill = '/api/v1/profiles/ProfileSkill';

  /// Backend bug: `ProfilesController.GetProfileAsync` is declared as
  /// `[HttpGet(":id{guid}")]` instead of the standard `{id:guid}` route
  /// syntax, so ASP.NET registers a route with a literal `:id` prefix
  /// before the `{guid}` parameter — the clean `/Profiles/{id}` shape
  /// 404s. Verified live by probing the server directly: only a literal
  /// `:id`-prefixed URL matches. Revert this to the plain
  /// `/api/v1/profiles/Profiles/$id` form once the backend route is fixed.
  static String profileById(String id) => '/api/v1/profiles/Profiles/:id$id';

  // ---- profiles / social-graph / Follows ----
  static String follow(String targetProfileId) =>
      '/api/v1/profiles/social-graph/Follows/$targetProfileId';
  static String followers(String profileId) =>
      '/api/v1/profiles/social-graph/Follows/$profileId/followers';
  static String followings(String profileId) =>
      '/api/v1/profiles/social-graph/Follows/$profileId/followings';

  // ---- profiles / social-graph / Blocks ----
  static String block(String targetProfileId) =>
      '/api/v1/profiles/social-graph/Blocks/$targetProfileId';

  // ---- content-managment / Posts ----
  static const String postsFeed = '/api/v1/content-managment/Posts/feed';
  static const String createPost = '/api/v1/content-managment/Posts';
}
