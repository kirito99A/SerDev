import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/account_settings_models.dart';

final archiveDateFormat = DateFormat('MMM d, yyyy');

/// `.log-item`: tinted bordered card — date physically right, TYPE-CHANGE
/// badge physically left (matches the live reference exactly; the badge
/// label is deliberately left untranslated, same as the reference). Shared
/// between the archive summary card and the full identity-history screen.
class IdentityLogTile extends StatelessWidget {
  const IdentityLogTile({super.key, required this.entry, required this.l10n});
  final IdentityArchiveEntry entry;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s4),
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: scheme.bgSurface,
        border: Border.all(color: scheme.border),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                entry.createdAt != null
                    ? archiveDateFormat.format(entry.createdAt!.toLocal())
                    : '—',
                style: TextStyle(fontSize: 12, color: scheme.textMuted),
              ),
              Text(
                '${entry.type.toUpperCase()} CHANGE',
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          _IdentityDetailRow(
            label: l10n.accountArchiveIdentityOld,
            value: entry.oldIdentifier,
          ),
          const SizedBox(height: 4),
          _IdentityDetailRow(
            label: l10n.accountArchiveIdentityNew,
            value: entry.newIdentifier,
          ),
        ],
      ),
    );
  }
}

class _IdentityDetailRow extends StatelessWidget {
  const _IdentityDetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 48,
          child: Text(
            '$label:',
            style: TextStyle(fontSize: 13, color: scheme.textMuted),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 13, color: scheme.textPrimary),
          ),
        ),
      ],
    );
  }
}

/// `.password-item`: date on one side, a check-circle + "Password changed"
/// label on the other. Shared between the summary card and the full
/// password-history screen.
class PasswordLogTile extends StatelessWidget {
  const PasswordLogTile({super.key, required this.entry, required this.l10n});
  final PasswordArchiveEntry entry;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s3),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      decoration: BoxDecoration(
        color: scheme.bgSurface,
        border: Border.all(color: scheme.border),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            entry.changedAt != null
                ? archiveDateFormat.format(entry.changedAt!.toLocal())
                : '—',
            style: TextStyle(fontSize: 13, color: scheme.textMuted),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 16,
                color: AppColors.success,
              ),
              const SizedBox(width: AppSpacing.s2),
              Text(
                l10n.archiveActionPasswordChanged,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
