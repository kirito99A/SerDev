import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';
import '../../../../core/widgets/loading_indicators.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../account_settings/presentation/widgets/account_settings_scaffold.dart';
import '../../application/sessions_providers.dart';
import '../../data/session_models.dart';

/// Ported from SNS.Web's `sessions-and-devices.html`/`.css`: a grid of
/// bordered session cards (device icon, current-session pill, location/
/// start-date rows, logout + details actions) followed by a simple
/// registered-devices list — capped at 5 each with a "show all" expander,
/// matching the reference's own `recentSessions`/`hasMoreSessions` logic.
class ActiveSessionsScreen extends ConsumerStatefulWidget {
  const ActiveSessionsScreen({super.key});

  @override
  ConsumerState<ActiveSessionsScreen> createState() =>
      _ActiveSessionsScreenState();
}

class _ActiveSessionsScreenState extends ConsumerState<ActiveSessionsScreen> {
  ActiveSessionsAndDevices? _data;
  ApiFailure? _failure;
  final _pendingSessionIds = <String>{};
  bool _isLoggingOutOthers = false;
  bool _showAllSessions = false;
  bool _showAllDevices = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failure = null);
    final result = await ref
        .read(sessionsRepositoryProvider)
        .getActiveSessionsAndDevices();
    if (!mounted) return;
    switch (result) {
      case ApiSuccess(:final data):
        setState(() => _data = data);
      case ApiError(:final failure):
        setState(() => _failure = failure);
    }
  }

  Future<void> _logoutSession(ActiveSession session) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.sessionsLogOutDevice,
      message: l10n.sessionsLogOutDeviceConfirm,
    );
    if (!confirmed || !mounted) return;

    setState(() => _pendingSessionIds.add(session.sessionId));
    final result = await ref
        .read(sessionsRepositoryProvider)
        .logoutFromSession(session.sessionId);
    if (!mounted) return;
    setState(() => _pendingSessionIds.remove(session.sessionId));

    if (result is ApiSuccess) {
      final data = _data;
      if (data != null) {
        setState(() {
          _data = ActiveSessionsAndDevices(
            activeSessions: data.activeSessions
                .where((s) => s.sessionId != session.sessionId)
                .toList(),
            registeredDevices: data.registeredDevices,
          );
        });
      }
    } else if (result case ApiError(:final failure)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.debugMessage)));
    }
  }

  Future<void> _logoutOtherDevices() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.sessionsLogOutOtherDevices,
      message: l10n.sessionsLogOutOtherDevicesConfirm,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isLoggingOutOthers = true);
    final result = await ref
        .read(sessionsRepositoryProvider)
        .logoutFromOtherDevices();
    if (!mounted) return;
    setState(() => _isLoggingOutOthers = false);

    if (result is ApiSuccess) {
      await _load();
    } else if (result case ApiError(:final failure)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.debugMessage)));
    }
  }

  void _showSessionDetails(ActiveSession session) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          session.deviceName.isNotEmpty
              ? session.deviceName
              : session.ipAddress,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailRow(
              label: l10n.sessionDetailsBrowser,
              value: _orUnknown(l10n, session.browser),
            ),
            _DetailRow(
              label: l10n.sessionDetailsOperatingSystem,
              value: _orUnknown(l10n, session.operatingSystem),
            ),
            _DetailRow(
              label: l10n.sessionDetailsIpAddress,
              value: _orUnknown(l10n, session.ipAddress),
            ),
            _DetailRow(
              label: l10n.sessionDetailsLocation,
              value: session.location?.isNotEmpty ?? false
                  ? session.location!
                  : l10n.commonUnknown,
            ),
            _DetailRow(
              label: l10n.sessionDetailsSignedInAt,
              value: session.createdAt == null
                  ? l10n.commonUnknown
                  : DateFormat('y/M/d').format(session.createdAt!),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonClose),
          ),
        ],
      ),
    );
  }

  String _orUnknown(AppLocalizations l10n, String value) =>
      value.isNotEmpty ? value : l10n.commonUnknown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AccountSettingsScaffold(
      section: AccountSettingsSection.sessions,
      title: l10n.sessionsPageTitle,
      subtitle: l10n.sessionsPageSubtitle,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: _buildBody(l10n),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    final data = _data;
    if (data == null) {
      if (_failure != null) {
        return ErrorView(failure: _failure!, onRetry: _load);
      }
      return ListView.builder(
        itemCount: 5,
        itemBuilder: (_, _) => const SkeletonConnectionTile(),
      );
    }

    if (data.activeSessions.isEmpty && data.registeredDevices.isEmpty) {
      return EmptyView(
        message: l10n.sessionsEmpty,
        icon: Icons.devices_outlined,
      );
    }

    final otherSessionsCount = data.activeSessions
        .where((s) => !s.isCurrentSession)
        .length;
    final visibleSessions = _showAllSessions
        ? data.activeSessions
        : data.activeSessions.take(5).toList();
    final hasMoreSessions = data.activeSessions.length > 5;
    final visibleDevices = _showAllDevices
        ? data.registeredDevices
        : data.registeredDevices.take(5).toList();
    final hasMoreDevices = data.registeredDevices.length > 5;

    return AppRefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Active Sessions section
            if (data.activeSessions.isNotEmpty) ...[
              const _SectionHeaderRow(
                icon: Icons.wifi,
                titleKey: _SectionTitle.activeSessions,
              ),
              const SizedBox(height: AppSpacing.s4),
              for (final s in visibleSessions) ...[
                _SessionCard(
                  session: s,
                  isPending: _pendingSessionIds.contains(s.sessionId),
                  onLogout: () => _logoutSession(s),
                  onDetails: () => _showSessionDetails(s),
                ),
                const SizedBox(height: AppSpacing.s6),
              ],
              if (hasMoreSessions && !_showAllSessions)
                Center(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _showAllSessions = true),
                    child: Text(l10n.sessionsShowAllSessions),
                  ),
                ),
              if (otherSessionsCount > 0)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s2),
                  child: Center(
                    child: OutlinedButton(
                      onPressed: _isLoggingOutOthers
                          ? null
                          : _logoutOtherDevices,
                      child: _isLoggingOutOthers
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.sessionsLogOutOtherDevices),
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.s8),
            ],

            // Registered Devices section
            if (data.registeredDevices.isNotEmpty) ...[
              const _SectionHeaderRow(
                icon: Icons.verified_user_outlined,
                titleKey: _SectionTitle.registeredDevices,
                iconTrailing: true,
              ),
              const SizedBox(height: AppSpacing.s4),
              for (final d in visibleDevices) ...[
                _DeviceRow(device: d),
                const SizedBox(height: AppSpacing.s3),
              ],
              if (hasMoreDevices && !_showAllDevices)
                Center(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _showAllDevices = true),
                    child: Text(l10n.sessionsShowAllDevices),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _SectionTitle { activeSessions, registeredDevices }

/// `.section-header`/`.section-title-group`: icon + title, simple gapped
/// row. In the reference the icon comes before the title in the sessions
/// header but *after* it in the devices header (`iconTrailing`).
class _SectionHeaderRow extends StatelessWidget {
  const _SectionHeaderRow({
    required this.icon,
    required this.titleKey,
    this.iconTrailing = false,
  });

  final IconData icon;
  final _SectionTitle titleKey;
  final bool iconTrailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = titleKey == _SectionTitle.activeSessions
        ? l10n.sessionsActiveSessionsTitle
        : l10n.sessionsDevicesTitle;
    final iconWidget = Icon(icon, size: 22, color: AppColors.primary);
    final titleWidget = Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: iconTrailing
          ? [titleWidget, const SizedBox(width: AppSpacing.s2), iconWidget]
          : [iconWidget, const SizedBox(width: AppSpacing.s2), titleWidget],
    );
  }
}

IconData _deviceIcon(String os, String deviceName) {
  final normalized = '$os $deviceName'.toLowerCase();
  if (normalized.contains('tablet') || normalized.contains('ipad')) {
    return Icons.tablet_mac_outlined;
  }
  if (normalized.contains('android') ||
      normalized.contains('iphone') ||
      normalized.contains('ios') ||
      normalized.contains('phone')) {
    return Icons.smartphone_outlined;
  }
  return Icons.laptop_mac_outlined;
}

/// `.session-card`: bordered card, teal-tinted border + icon when it's the
/// current session, a divided header/body/footer layout.
class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.session,
    required this.isPending,
    required this.onLogout,
    required this.onDetails,
  });

  final ActiveSession session;
  final bool isPending;
  final VoidCallback onLogout;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    final isCurrent = session.isCurrentSession;

    return Container(
      decoration: BoxDecoration(
        color: scheme.bgCard,
        border: Border.all(
          color: isCurrent
              ? AppColors.primary.withValues(alpha: 0.3)
              : scheme.border,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // card-header
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s5,
              AppSpacing.s5,
              AppSpacing.s5,
              AppSpacing.s4,
            ),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: scheme.border)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : scheme.bgMain,
                    border: Border.all(color: scheme.border),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    _deviceIcon(session.operatingSystem, session.deviceName),
                    color: isCurrent ? AppColors.primary : scheme.textPrimary,
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        session.deviceName.isNotEmpty
                            ? session.deviceName
                            : l10n.commonUnknown,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_orUnknown(l10n, session.browser)} • '
                        '${_orUnknown(l10n, session.operatingSystem)}',
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      l10n.sessionsCurrentSessionBadge,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // card-body
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s5,
              AppSpacing.s4,
              AppSpacing.s5,
              AppSpacing.s4,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: scheme.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(
                      child: Text(
                        session.location?.isNotEmpty ?? false
                            ? session.location!
                            : l10n.commonUnknown,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s3),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 16,
                      color: scheme.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(
                      child: Text(
                        '${l10n.sessionsStartDateLabel}: '
                        '${session.createdAt == null ? l10n.commonUnknown : DateFormat('y/M/d').format(session.createdAt!)}',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // card-footer
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s5,
              0,
              AppSpacing.s5,
              AppSpacing.s4,
            ),
            child: Wrap(
              spacing: AppSpacing.s3,
              runSpacing: AppSpacing.s2,
              children: [
                isPending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : OutlinedButton.icon(
                        onPressed: onLogout,
                        icon: const Icon(Icons.logout, size: 16),
                        label: Text(l10n.sessionsLogOutDevice),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: BorderSide(
                            color: AppColors.error.withValues(alpha: 0.3),
                          ),
                        ),
                      ),
                OutlinedButton.icon(
                  onPressed: onDetails,
                  icon: const Icon(Icons.info_outline, size: 16),
                  label: Text(l10n.sessionsSessionDetailsAction),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _orUnknown(AppLocalizations l10n, String value) =>
      value.isNotEmpty ? value : l10n.commonUnknown;
}

/// `.device-row`: a single bordered card per registered device, name/OS on
/// one side, last/first-seen dates + gear/trash icons on the other.
class _DeviceRow extends StatelessWidget {
  const _DeviceRow({required this.device});
  final RegisteredDevice device;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;

    return Container(
      decoration: BoxDecoration(
        color: scheme.bgCard,
        border: Border.all(color: scheme.border),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s5,
        vertical: AppSpacing.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _deviceIcon(device.operatingSystem, device.deviceName),
                  size: 20,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      device.deviceName.isNotEmpty
                          ? device.deviceName
                          : l10n.commonUnknown,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      device.operatingSystem.isNotEmpty
                          ? device.operatingSystem
                          : l10n.commonUnknown,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // Placeholder actions — the reference's own gear/trash
              // buttons on this row aren't wired to anything yet either.
              IconButton(
                onPressed: null,
                icon: const Icon(Icons.settings_outlined, size: 20),
              ),
              IconButton(
                onPressed: null,
                icon: Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: AppColors.error.withValues(alpha: 0.4),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.s3,
            runSpacing: 4,
            children: [
              _DeviceDateChip(
                icon: Icons.history,
                label: l10n.sessionsLastSeenLabel,
                value: device.lastSeenAt == null
                    ? l10n.commonUnknown
                    : DateFormat('y/M/d').format(device.lastSeenAt!),
              ),
              _DeviceDateChip(
                icon: Icons.calendar_today_outlined,
                label: l10n.sessionsFirstSeenLabel,
                value: device.firstSeenAt == null
                    ? l10n.commonUnknown
                    : DateFormat('y/M/d').format(device.firstSeenAt!),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeviceDateChip extends StatelessWidget {
  const _DeviceDateChip({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: scheme.textSecondary),
        const SizedBox(width: 4),
        Text(
          '$label: $value',
          style: TextStyle(fontSize: 13, color: scheme.textSecondary),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(width: 12),
          Flexible(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
