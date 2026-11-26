class AppNotification {
  const AppNotification({
    required this.id,
    this.actorProfileId,
    required this.source,
    required this.type,
    this.targetId,
    this.redirectUrl,
    required this.isRead,
    this.createdAt,
  });

  final String id;
  final String? actorProfileId;
  final String source;
  final String type;
  final String? targetId;
  final String? redirectUrl;
  final bool isRead;
  final DateTime? createdAt;

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id']?.toString() ?? '',
        actorProfileId: json['actorProfileId']?.toString(),
        source: json['source']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        targetId: json['targetId']?.toString(),
        redirectUrl: json['redirectUrl']?.toString(),
        isRead: json['isRead'] == true,
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      );
}
