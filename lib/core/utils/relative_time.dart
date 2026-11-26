import '../l10n/gen/app_localizations.dart';

/// Shared "12m / 3h / 2d" style relative-time formatting — was duplicated
/// privately inside `PostCard`; notifications need the exact same
/// formatting instead of a raw `DateTime.toString()`.
String formatRelativeTime(AppLocalizations l10n, DateTime dt) {
  final diff = DateTime.now().difference(dt);
  if (diff.inMinutes < 1) return l10n.timeJustNow;
  if (diff.inHours < 1) return l10n.timeMinutesAgo(diff.inMinutes);
  if (diff.inDays < 1) return l10n.timeHoursAgo(diff.inHours);
  return l10n.timeDaysAgo(diff.inDays);
}
