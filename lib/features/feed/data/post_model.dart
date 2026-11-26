/// Mirrors `PostOverviewDto` from the live OpenAPI spec exactly — note
/// there is no `isLiked`/`likesCount` field because the API has no
/// like/react endpoint yet, only a read-only `reactionsCount`.
class PostOverview {
  const PostOverview({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorSpecialization,
    this.authorProfilePictureUrl,
    required this.title,
    required this.content,
    this.createdAt,
    this.firstMediaUrl,
    this.mediaCount = 0,
    this.tags = const [],
    this.commentsCount = 0,
    this.reactionsCount = 0,
    this.viewsCount = 0,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String? authorSpecialization;
  final String? authorProfilePictureUrl;
  final String title;
  final String content;
  final DateTime? createdAt;
  final String? firstMediaUrl;
  final int mediaCount;
  final List<String> tags;
  final int commentsCount;
  final int reactionsCount;
  final int viewsCount;

  factory PostOverview.fromJson(Map<String, dynamic> json) => PostOverview(
    id: json['id']?.toString() ?? '',
    authorId: json['authorId']?.toString() ?? '',
    authorName: json['authorName']?.toString() ?? '',
    authorSpecialization: json['authorSpecialization']?.toString(),
    authorProfilePictureUrl: json['authorProfilePictureUrl']?.toString(),
    title: json['title']?.toString() ?? '',
    content: json['content']?.toString() ?? '',
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    firstMediaUrl: json['firstMediaUrl']?.toString(),
    mediaCount: (json['mediaCount'] as num?)?.toInt() ?? 0,
    tags:
        (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? const [],
    commentsCount: (json['commentsCount'] as num?)?.toInt() ?? 0,
    reactionsCount: (json['reactionsCount'] as num?)?.toInt() ?? 0,
    viewsCount: (json['viewsCount'] as num?)?.toInt() ?? 0,
  );
}
