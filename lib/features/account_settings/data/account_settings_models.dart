/// Mirrors `UserInformationResult` exactly — feeds both the "General
/// Information" and "Account Overview" cards on Personal Information.
class UserInformation {
  const UserInformation({
    required this.userName,
    required this.roleName,
    required this.email,
    required this.preferredLanguage,
    this.lastPasswordChange,
    this.location,
    this.lastActiveLocation,
    required this.hasActiveDataDownloadRequest,
  });

  final String userName;
  final String roleName;
  final String email;
  final String preferredLanguage;
  final DateTime? lastPasswordChange;
  final String? location;
  final String? lastActiveLocation;
  final bool hasActiveDataDownloadRequest;

  factory UserInformation.fromJson(Map<String, dynamic> json) =>
      UserInformation(
        userName: json['userName']?.toString() ?? '',
        roleName: json['roleName']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        preferredLanguage: json['preferredLanguage']?.toString() ?? '',
        lastPasswordChange: DateTime.tryParse(
          json['lastPasswordChange']?.toString() ?? '',
        ),
        location: json['location']?.toString(),
        lastActiveLocation: json['lastActiveLocation']?.toString(),
        hasActiveDataDownloadRequest:
            json['hasActiveDataDownloadRequest'] == true,
      );
}

/// Mirrors `UserSecurityDetailsResult` exactly.
class UserSecurityDetails {
  const UserSecurityDetails({
    required this.isMfaEnabled,
    required this.mfaProvider,
    required this.isAuthenticatorAppLinked,
    required this.defaultCommunicationMethod,
    required this.passkeysCount,
    this.lastPasswordChange,
    required this.totalDevicesCount,
    this.recoveryEmail,
    required this.usedRecoveryCodesCount,
    required this.unusedRecoveryCodesCount,
  });

  final bool isMfaEnabled;
  final String mfaProvider;
  final bool isAuthenticatorAppLinked;
  final String defaultCommunicationMethod;
  final int passkeysCount;
  final DateTime? lastPasswordChange;
  final int totalDevicesCount;
  final String? recoveryEmail;
  final int usedRecoveryCodesCount;
  final int unusedRecoveryCodesCount;

  factory UserSecurityDetails.fromJson(Map<String, dynamic> json) =>
      UserSecurityDetails(
        isMfaEnabled: json['isMfaEnabled'] == true,
        mfaProvider: json['mfaProvider']?.toString() ?? 'None',
        isAuthenticatorAppLinked: json['isAuthenticatorAppLinked'] == true,
        // Backend typo'd the field name `defualtCommunicationMethod` on the
        // record — verified against `UserSecurityDetailsResult.cs`.
        defaultCommunicationMethod:
            json['defualtCommunicationMethod']?.toString() ?? 'Email',
        passkeysCount: (json['passkeysCount'] as num?)?.toInt() ?? 0,
        lastPasswordChange: DateTime.tryParse(
          json['lastPasswordChange']?.toString() ?? '',
        ),
        totalDevicesCount: (json['totalDevicesCount'] as num?)?.toInt() ?? 0,
        recoveryEmail: json['recoveryEmail']?.toString(),
        usedRecoveryCodesCount:
            (json['usedRecoveryCodesCount'] as num?)?.toInt() ?? 0,
        unusedRecoveryCodesCount:
            (json['unusedRecoveryCodesCount'] as num?)?.toInt() ?? 0,
      );
}

/// Mirrors `AuthenticatorSetupDto`.
class AuthenticatorSetup {
  const AuthenticatorSetup({required this.secretKey, required this.qrCodeUri});

  final String secretKey;
  final String qrCodeUri;

  factory AuthenticatorSetup.fromJson(Map<String, dynamic> json) =>
      AuthenticatorSetup(
        secretKey: json['secretKey']?.toString() ?? '',
        qrCodeUri: json['qrCodeUri']?.toString() ?? '',
      );
}

/// Mirrors `PasskeyDto`.
class Passkey {
  const Passkey({
    required this.id,
    required this.credentialId,
    required this.deviceName,
    this.createdAt,
  });

  final String id;
  final String credentialId;
  final String deviceName;
  final DateTime? createdAt;

  factory Passkey.fromJson(Map<String, dynamic> json) => Passkey(
    id: json['id']?.toString() ?? '',
    credentialId: json['credentialId']?.toString() ?? '',
    deviceName: json['deviceName']?.toString() ?? '',
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
  );
}

/// A single page of [IdentityArchiveEntry] items, preserving `Paged<T>`
/// metadata for the full paginated identity-history screen.
class PagedIdentityArchive {
  const PagedIdentityArchive({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
  });

  final List<IdentityArchiveEntry> items;
  final int currentPage;
  final int totalPages;
  final int totalCount;

  factory PagedIdentityArchive.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    return PagedIdentityArchive(
      items: items is List
          ? items
                .map(
                  (e) =>
                      IdentityArchiveEntry.fromJson(e as Map<String, dynamic>),
                )
                .toList()
          : const [],
      currentPage: (json['currentPage'] as num?)?.toInt() ?? 1,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// A single page of [PasswordArchiveEntry] items, preserving `Paged<T>`
/// metadata for the full paginated password-history screen.
class PagedPasswordArchive {
  const PagedPasswordArchive({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
  });

  final List<PasswordArchiveEntry> items;
  final int currentPage;
  final int totalPages;
  final int totalCount;

  factory PagedPasswordArchive.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    return PagedPasswordArchive(
      items: items is List
          ? items
                .map(
                  (e) =>
                      PasswordArchiveEntry.fromJson(e as Map<String, dynamic>),
                )
                .toList()
          : const [],
      currentPage: (json['currentPage'] as num?)?.toInt() ?? 1,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Mirrors `UserIdentityArchiveSummaryDto`.
class IdentityArchiveEntry {
  const IdentityArchiveEntry({
    required this.id,
    required this.oldIdentifier,
    required this.newIdentifier,
    required this.type,
    this.createdAt,
  });

  final String id;
  final String oldIdentifier;
  final String newIdentifier;
  final String type;
  final DateTime? createdAt;

  factory IdentityArchiveEntry.fromJson(Map<String, dynamic> json) =>
      IdentityArchiveEntry(
        id: json['id']?.toString() ?? '',
        oldIdentifier: json['oldIdentifier']?.toString() ?? '',
        newIdentifier: json['newIdentifier']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      );
}

/// Mirrors `UserPasswordArchiveSummaryDto`.
class PasswordArchiveEntry {
  const PasswordArchiveEntry({required this.id, this.changedAt});

  final String id;
  final DateTime? changedAt;

  factory PasswordArchiveEntry.fromJson(Map<String, dynamic> json) =>
      PasswordArchiveEntry(
        id: json['id']?.toString() ?? '',
        changedAt: DateTime.tryParse(json['changedAt']?.toString() ?? ''),
      );
}

/// A single page of [ArchiveEntry] items, preserving the backend's
/// `Paged<T>` metadata (`totalPages` etc.) that the summary-only
/// `getUserArchive` call discards — needed for the full paginated history
/// screen.
class PagedArchive {
  const PagedArchive({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
  });

  final List<ArchiveEntry> items;
  final int currentPage;
  final int totalPages;
  final int totalCount;

  factory PagedArchive.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    return PagedArchive(
      items: items is List
          ? items
                .map((e) => ArchiveEntry.fromJson(e as Map<String, dynamic>))
                .toList()
          : const [],
      currentPage: (json['currentPage'] as num?)?.toInt() ?? 1,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Mirrors `UserArchiveSummaryDto`.
class ArchiveEntry {
  const ArchiveEntry({
    required this.id,
    required this.type,
    required this.reason,
    required this.performedByUserName,
    this.createdAt,
  });

  final String id;
  final String type;
  final String reason;
  final String performedByUserName;
  final DateTime? createdAt;

  factory ArchiveEntry.fromJson(Map<String, dynamic> json) => ArchiveEntry(
    id: json['id']?.toString() ?? '',
    type: json['type']?.toString() ?? '',
    reason: json['reason']?.toString() ?? '',
    performedByUserName: json['performedByUserName']?.toString() ?? '',
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
  );
}
