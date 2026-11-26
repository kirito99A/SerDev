class ProfileFollow {
  const ProfileFollow({
    required this.profileId,
    required this.fullName,
    this.specialization,
    this.profilePictureUrl,
  });

  final String profileId;
  final String fullName;
  final String? specialization;
  final String? profilePictureUrl;

  factory ProfileFollow.fromJson(Map<String, dynamic> json) => ProfileFollow(
    profileId: json['profileId']?.toString() ?? '',
    fullName: json['fullName']?.toString() ?? '',
    specialization: json['specialization']?.toString(),
    profilePictureUrl: json['profilePictureUrl']?.toString(),
  );
}

class PagedResult<T> {
  const PagedResult({required this.items, required this.hasNext});
  final List<T> items;
  final bool hasNext;

  factory PagedResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemFromJson,
  ) => PagedResult(
    items: (json['items'] as List? ?? const [])
        .map((e) => itemFromJson(e as Map<String, dynamic>))
        .toList(),
    hasNext: json['hasNext'] == true,
  );
}
