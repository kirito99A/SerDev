class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.title,
    required this.content,
    this.authorSpecialization,
    this.authorProfilePictureUrl,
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
  final String title;
  final String content;
  final String? authorSpecialization;
  final String? authorProfilePictureUrl;
  final DateTime? createdAt;
  final String? firstMediaUrl;
  final int mediaCount;
  final List<String> tags;
  final int commentsCount;
  final int reactionsCount;
  final int viewsCount;

  Post copyWith({int? commentsCount}) => Post(
    id: id,
    authorId: authorId,
    authorName: authorName,
    title: title,
    content: content,
    authorSpecialization: authorSpecialization,
    authorProfilePictureUrl: authorProfilePictureUrl,
    createdAt: createdAt,
    firstMediaUrl: firstMediaUrl,
    mediaCount: mediaCount,
    tags: tags,
    commentsCount: commentsCount ?? this.commentsCount,
    reactionsCount: reactionsCount,
    viewsCount: viewsCount,
  );

  String get displayAuthorName {
    if (authorName.trim().isNotEmpty && authorName != 'مستخدم') {
      return authorName;
    }
    return _mockAuthors[_profileIndex(id)].$1;
  }

  String get displaySpecialization =>
      authorSpecialization?.trim().isNotEmpty == true
      ? authorSpecialization!
      : _mockAuthors[_profileIndex(id)].$2;

  factory Post.fromJson(Map<String, dynamic> json) => Post(
    id: json['id']?.toString() ?? '',
    authorId: json['authorId']?.toString() ?? '',
    authorName: _mockAuthor(
      json['id']?.toString(),
      json['authorName']?.toString(),
    ),
    title: json['title']?.toString() ?? '',
    content: json['content']?.toString() ?? '',
    authorSpecialization: _mockSpecialization(
      json['id']?.toString(),
      json['authorSpecialization']?.toString(),
    ),
    authorProfilePictureUrl: json['authorProfilePictureUrl']?.toString(),
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    firstMediaUrl: json['firstMediaUrl']?.toString(),
    mediaCount: (json['mediaCount'] as num?)?.toInt() ?? 0,
    tags:
        (json['tags'] as List?)?.map((tag) => tag.toString()).toList() ??
        const [],
    commentsCount: (json['commentsCount'] as num?)?.toInt() ?? 0,
    reactionsCount: (json['reactionsCount'] as num?)?.toInt() ?? 0,
    viewsCount: (json['viewsCount'] as num?)?.toInt() ?? 0,
  );

  static const _mockAuthors = [
    ('أحمد علي', 'Flutter Developer'),
    ('رنا قاسم', 'Full Stack Developer'),
    ('سارة محمود', 'Data Scientist'),
    ('محمد الخالد', 'DevOps Engineer'),
  ];

  static String _mockAuthor(String? id, String? value) {
    if (value != null && value.trim().isNotEmpty && value != 'مستخدم') {
      return value;
    }
    return _mockAuthors[_profileIndex(id)].$1;
  }

  static String _mockSpecialization(String? id, String? value) {
    if (value != null && value.trim().isNotEmpty) return value;
    return _mockAuthors[_profileIndex(id)].$2;
  }

  static int _profileIndex(String? id) =>
      (id?.codeUnits.fold<int>(0, (sum, code) => sum + code) ?? 0) %
      _mockAuthors.length;
}
