/// Mirrors `ActiveSessionDto` exactly.
class ActiveSession {
  const ActiveSession({
    required this.sessionId,
    required this.deviceName,
    required this.browser,
    required this.operatingSystem,
    required this.ipAddress,
    this.location,
    this.createdAt,
    required this.isCurrentSession,
  });

  final String sessionId;
  final String deviceName;
  final String browser;
  final String operatingSystem;
  final String ipAddress;
  final String? location;
  final DateTime? createdAt;
  final bool isCurrentSession;

  factory ActiveSession.fromJson(Map<String, dynamic> json) => ActiveSession(
    sessionId: json['sessionId']?.toString() ?? '',
    deviceName: json['deviceName']?.toString() ?? '',
    browser: json['browser']?.toString() ?? '',
    operatingSystem: json['operatingSystem']?.toString() ?? '',
    ipAddress: json['ipAddress']?.toString() ?? '',
    location: json['location']?.toString(),
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    isCurrentSession: json['isCurrentSession'] == true,
  );
}

/// Mirrors `RegisteredDeviceDto` exactly.
class RegisteredDevice {
  const RegisteredDevice({
    required this.deviceId,
    required this.deviceName,
    required this.operatingSystem,
    this.firstSeenAt,
    this.lastSeenAt,
  });

  final String deviceId;
  final String deviceName;
  final String operatingSystem;
  final DateTime? firstSeenAt;
  final DateTime? lastSeenAt;

  factory RegisteredDevice.fromJson(Map<String, dynamic> json) =>
      RegisteredDevice(
        deviceId: json['deviceId']?.toString() ?? '',
        deviceName: json['deviceName']?.toString() ?? '',
        operatingSystem: json['operatingSystem']?.toString() ?? '',
        firstSeenAt: DateTime.tryParse(json['firstSeenAt']?.toString() ?? ''),
        lastSeenAt: DateTime.tryParse(json['lastSeenAt']?.toString() ?? ''),
      );
}

/// Mirrors `UserActiveSessionsAndDevicesResult` exactly.
class ActiveSessionsAndDevices {
  const ActiveSessionsAndDevices({
    this.activeSessions = const [],
    this.registeredDevices = const [],
  });

  final List<ActiveSession> activeSessions;
  final List<RegisteredDevice> registeredDevices;

  factory ActiveSessionsAndDevices.fromJson(Map<String, dynamic> json) =>
      ActiveSessionsAndDevices(
        activeSessions:
            (json['activeSessions'] as List?)
                ?.map((e) => ActiveSession.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        registeredDevices:
            (json['registeredDevices'] as List?)
                ?.map(
                  (e) => RegisteredDevice.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            const [],
      );
}
