import 'package:flutter/material.dart';

/// Maps the backend's `NotificationType` enum (raw strings like
/// `"PostLiked"`, `"CommentReplied"`) to human-readable copy and an icon —
/// the API gives us no message text, just the type name, and showing that
/// verbatim in the UI ("PostLiked") is not something a user should ever
/// see. Falls back to a humanized version of the raw type (inserting
/// spaces before capitals) for anything not explicitly listed here, so a
/// new backend notification type never regresses to a broken label.
class NotificationCopy {
  NotificationCopy._();

  static const _labels = <String, (String en, String ar)>{
    'PostCreated': ('New post', 'منشور جديد'),
    'PostLiked': ('Someone liked your post', 'أُعجب أحدهم بمنشورك'),
    'PostReacted': ('Someone reacted to your post', 'تفاعل أحدهم مع منشورك'),
    'PostCommented': (
      'Someone commented on your post',
      'علّق أحدهم على منشورك',
    ),
    'CommentReplied': (
      'Someone replied to your comment',
      'رد أحدهم على تعليقك',
    ),
    'CommunityJoinRequestApproved': (
      'Your join request was approved',
      'تمت الموافقة على طلب انضمامك',
    ),
    'CommunityJoinRequestRejected': (
      'Your join request was declined',
      'تم رفض طلب انضمامك',
    ),
    'CommunityInvitationReceived': (
      'You were invited to a community',
      'تمت دعوتك للانضمام إلى مجتمع',
    ),
    'CommunityInvitationAccepted': (
      'Your invitation was accepted',
      'تم قبول دعوتك',
    ),
    'CommunityInvitationRejected': (
      'Your invitation was declined',
      'تم رفض دعوتك',
    ),
    'CommunityRoleChanged': (
      'Your community role changed',
      'تغيّر دورك في المجتمع',
    ),
    'CommunityRulesUpdated': (
      'Community rules were updated',
      'تم تحديث قواعد المجتمع',
    ),
    'ProblemAnswered': ('Your problem got an answer', 'حصلت مشكلتك على إجابة'),
    'SolutionAccepted': ('Your solution was accepted', 'تم قبول حلّك'),
    'ProblemUpvoted': ('Your problem got an upvote', 'حصلت مشكلتك على تصويت'),
    'SolutionUpvoted': ('Your solution got an upvote', 'حصل حلّك على تصويت'),
    'Follow': ('Someone followed you', 'بدأ أحدهم بمتابعتك'),
    'ProjectRated': ('Your project was rated', 'تم تقييم مشروعك'),
    'ProjectContributorAdded': (
      'You were added to a project',
      'تمت إضافتك إلى مشروع',
    ),
    'ProjectContributorAccepted': (
      'Your contribution request was accepted',
      'تم قبول طلب مساهمتك',
    ),
    'ProjectContributorRejected': (
      'Your contribution request was declined',
      'تم رفض طلب مساهمتك',
    ),
    'ProjectMilestoneAdded': (
      'A new project milestone was added',
      'تمت إضافة مرحلة جديدة للمشروع',
    ),
    'NewAnnouncement': ('New announcement', 'إعلان جديد'),
    'AccountVerified': ('Your account was verified', 'تم تفعيل حسابك'),
    'AccountSuspended': ('Your account was suspended', 'تم إيقاف حسابك'),
    'NewLogin': ('New sign-in to your account', 'تسجيل دخول جديد لحسابك'),
    'PasswordChanged': ('Your password was changed', 'تم تغيير كلمة المرور'),
    'TwoFactorEnabled': (
      'Two-factor authentication enabled',
      'تم تفعيل التحقق بخطوتين',
    ),
    'TwoFactorDisabled': (
      'Two-factor authentication disabled',
      'تم تعطيل التحقق بخطوتين',
    ),
  };

  static const _icons = <String, IconData>{
    'PostCreated': Icons.dynamic_feed_outlined,
    'PostLiked': Icons.favorite_outline,
    'PostReacted': Icons.favorite_outline,
    'PostCommented': Icons.chat_bubble_outline,
    'CommentReplied': Icons.reply_outlined,
    'Follow': Icons.person_add_alt_outlined,
    'NewAnnouncement': Icons.campaign_outlined,
    'AccountVerified': Icons.verified_outlined,
    'AccountSuspended': Icons.block_outlined,
    'NewLogin': Icons.login_outlined,
    'PasswordChanged': Icons.lock_reset_outlined,
    'TwoFactorEnabled': Icons.shield_outlined,
    'TwoFactorDisabled': Icons.shield_outlined,
  };

  static String label(String type, String languageCode) {
    final entry = _labels[type];
    if (entry == null) return _humanize(type);
    return languageCode == 'ar' ? entry.$2 : entry.$1;
  }

  static IconData icon(String type) =>
      _icons[type] ?? Icons.notifications_none_outlined;

  static String _humanize(String type) {
    if (type.isEmpty) return type;
    final buffer = StringBuffer(type[0]);
    for (var i = 1; i < type.length; i++) {
      final char = type[i];
      if (char.toUpperCase() == char && char.toLowerCase() != char) {
        buffer.write(' ');
      }
      buffer.write(char);
    }
    return buffer.toString();
  }
}
