import 'package:flutter/material.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Backend `ActionType` enum (`SNS.Domain.Identity.ArchiveManagement`) —
/// mapped to plain-language labels; anything new/unmapped falls back to a
/// humanized version of the raw name rather than a broken label. Shared
/// between the archive summary card and the full paginated history screen.
String archiveActionLabel(AppLocalizations l10n, String type) {
  final labels = <String, String>{
    'Login': l10n.archiveActionLogin,
    'Logout': l10n.archiveActionLogout,
    'PasswordChanged': l10n.archiveActionPasswordChanged,
    'EmailChanged': l10n.archiveActionEmailChanged,
    'TwoFactorEnabled': l10n.archiveActionTwoFactorEnabled,
    'TwoFactorDisabled': l10n.archiveActionTwoFactorDisabled,
    'SecurityCodeGenerated': l10n.archiveActionSecurityCodeGenerated,
    'Suspended': l10n.archiveActionSuspended,
    'SuspensionLifted': l10n.archiveActionSuspensionLifted,
    'SuspendedDueMaxFailedLoginAttempts':
        l10n.archiveActionSuspendedMaxFailedLogin,
    'Banned': l10n.archiveActionBanned,
    'BanLifted': l10n.archiveActionBanLifted,
    'AccountCreated': l10n.archiveActionAccountCreated,
    'AccountActivated': l10n.archiveActionAccountActivated,
    'AccountDeactivated': l10n.archiveActionAccountDeactivated,
    'AccountDeleted': l10n.archiveActionAccountDeleted,
    'RoleChanged': l10n.archiveActionRoleChanged,
    'ManualRecoveryRequested': l10n.archiveActionManualRecoveryRequested,
    'ManualRecoveryReviewed': l10n.archiveActionManualRecoveryReviewed,
  };
  final label = labels[type];
  if (label != null) return label;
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

/// Semantic tint per action, matching the reference's `action-badge-*`
/// classes: destructive/security-risk events read as danger, everyday
/// account actions as primary, positive/creation events as success.
Color archiveActionColor(String type) {
  const danger = {
    'Suspended',
    'SuspendedDueMaxFailedLoginAttempts',
    'Banned',
    'AccountDeactivated',
    'AccountDeleted',
    'TwoFactorDisabled',
  };
  const success = {
    'AccountCreated',
    'AccountActivated',
    'SuspensionLifted',
    'BanLifted',
    'TwoFactorEnabled',
  };
  if (danger.contains(type)) return AppColors.error;
  if (success.contains(type)) return AppColors.success;
  return AppColors.primary;
}

class ArchiveActionBadge extends StatelessWidget {
  const ArchiveActionBadge({super.key, required this.type, required this.l10n});
  final String type;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final color = archiveActionColor(type);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            archiveActionLabel(l10n, type),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
