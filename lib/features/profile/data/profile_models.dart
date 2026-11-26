class ProfileBase {
  const ProfileBase({
    required this.id,
    required this.fullName,
    this.specialization,
    this.profilePictureUrl,
    this.reputation = 0,
  });

  final String id;
  final String fullName;
  final String? specialization;
  final String? profilePictureUrl;
  final int reputation;

  factory ProfileBase.fromJson(Map<String, dynamic> json) => ProfileBase(
    id: json['id']?.toString() ?? '',
    fullName: json['fullName']?.toString() ?? '',
    specialization: json['specialization']?.toString(),
    profilePictureUrl: json['profilePictureUrl']?.toString(),
    reputation: (json['reputation'] as num?)?.toInt() ?? 0,
  );
}

class SocialLinks {
  const SocialLinks({
    this.gitHubUrl,
    this.linkedInUrl,
    this.facebookUrl,
    this.xUrl,
    this.website,
  });

  final String? gitHubUrl;
  final String? linkedInUrl;
  final String? facebookUrl;
  final String? xUrl;
  final String? website;

  factory SocialLinks.fromJson(Map<String, dynamic> json) => SocialLinks(
    gitHubUrl: json['gitHubUrl']?.toString(),
    linkedInUrl: json['linkedInUrl']?.toString(),
    facebookUrl: json['facebookUrl']?.toString(),
    xUrl: json['xUrl']?.toString(),
    website: json['website']?.toString(),
  );

  /// Field names match the *write* endpoint's schema, which — unlike the
  /// read endpoint — capitalizes `faceBookUrl` (verified against the live
  /// OpenAPI spec; not a typo on our side).
  Map<String, dynamic> toWriteJson() => {
    'faceBookUrl': facebookUrl,
    'linkedInUrl': linkedInUrl,
    'gitHubUrl': gitHubUrl,
    'xUrl': xUrl,
    'website': website,
  };
}

class ProfileSkill {
  const ProfileSkill({
    required this.id,
    required this.skillName,
    required this.proficiencyLevel,
  });

  /// The profile-skill association's own id — NOT the underlying skill's
  /// catalog id. Confirmed against the backend handler: `RemoveSkillFrom-
  /// ProfileCommand.SkillId` is actually looked up as this association id
  /// (`_profileSkillRepo.GetByIdAsync(request.SkillId, ...)` fetches a
  /// `ProfileSkill` row by its own `Id`), despite the misleading name.
  final String id;
  final String skillName;
  final String proficiencyLevel;

  factory ProfileSkill.fromJson(Map<String, dynamic> json) => ProfileSkill(
    id: json['id']?.toString() ?? '',
    skillName: json['skillName']?.toString() ?? '',
    proficiencyLevel: json['proficiencyLevel']?.toString() ?? '',
  );
}

class AcademicRecord {
  const AcademicRecord({required this.universityName, this.fieldOfStudy});

  final String universityName;
  final String? fieldOfStudy;

  factory AcademicRecord.fromJson(Map<String, dynamic> json) => AcademicRecord(
    universityName: json['universityName']?.toString() ?? '',
    fieldOfStudy: json['fieldOfStudy']?.toString(),
  );
}

class ProfileDetail {
  const ProfileDetail({
    required this.id,
    required this.fullName,
    this.bio,
    this.profilePictureUrl,
    this.specialization,
    this.followersCount = 0,
    this.followingsCount = 0,
    this.viewsCount = 0,
    this.location,
    this.socialLinks = const SocialLinks(),
    this.skills = const [],
    this.academicRecords = const [],
    this.isFollowedByViewer = false,
    this.isViewerOwner = false,
    this.isBlockedByViewer = false,
  });

  final String id;
  final String fullName;
  final String? bio;
  final String? profilePictureUrl;
  final String? specialization;
  final int followersCount;
  final int followingsCount;
  final int viewsCount;
  final String? location;
  final SocialLinks socialLinks;
  final List<ProfileSkill> skills;
  final List<AcademicRecord> academicRecords;
  final bool isFollowedByViewer;
  final bool isViewerOwner;
  final bool isBlockedByViewer;

  factory ProfileDetail.fromJson(Map<String, dynamic> json) => ProfileDetail(
    id: json['id']?.toString() ?? '',
    fullName: json['fullName']?.toString() ?? '',
    bio: json['bio']?.toString(),
    profilePictureUrl: json['profilePictureUrl']?.toString(),
    specialization: json['specialization']?.toString(),
    followersCount: (json['followersCount'] as num?)?.toInt() ?? 0,
    followingsCount: (json['followingsCount'] as num?)?.toInt() ?? 0,
    viewsCount: (json['viewsCount'] as num?)?.toInt() ?? 0,
    location: json['location']?.toString(),
    socialLinks: SocialLinks.fromJson(json),
    skills:
        (json['skills'] as List?)
            ?.map((e) => ProfileSkill.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [],
    academicRecords:
        (json['academicRecordSummaryDtos'] as List?)
            ?.map((e) => AcademicRecord.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [],
    isFollowedByViewer: json['isFollowedByViewer'] == true,
    isViewerOwner: json['isViewerOwner'] == true,
    isBlockedByViewer: json['isBlockedByViewer'] == true,
  );

  ProfileDetail copyWith({bool? isFollowedByViewer, bool? isBlockedByViewer}) =>
      ProfileDetail(
        id: id,
        fullName: fullName,
        bio: bio,
        profilePictureUrl: profilePictureUrl,
        specialization: specialization,
        followersCount: followersCount,
        followingsCount: followingsCount,
        viewsCount: viewsCount,
        location: location,
        socialLinks: socialLinks,
        skills: skills,
        academicRecords: academicRecords,
        isFollowedByViewer: isFollowedByViewer ?? this.isFollowedByViewer,
        isViewerOwner: isViewerOwner,
        isBlockedByViewer: isBlockedByViewer ?? this.isBlockedByViewer,
      );
}
