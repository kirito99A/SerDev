import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/brand_top_bar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../session/application/session_controller.dart';
import '../../../session/application/session_state.dart';

class _DemoRole {
  const _DemoRole(this.id, this.email, this.icon);
  final String id;
  final String email;
  final IconData icon;
}

/// Mirrors SNS.Web's `RoleSwitcher` exactly: 5 seeded demo accounts,
/// signed in with one shared password against the real
/// `Login/with-password` endpoint — this is a functional QA shortcut in
/// the reference app, not a mock UI, so it's wired the same way here.
const _sharedDemoPassword = 'alimallohi0947041713A';

const _demoRoles = [
  _DemoRole('admin', 'admin_omar@example.com', Icons.shield_outlined),
  _DemoRole('user', 'engalimallouhe@gmail.com', Icons.person_outline),
  _DemoRole(
    'moderator',
    'moderator_sara@example.com',
    Icons.how_to_reg_outlined,
  ),
  _DemoRole('support', 'support_ahmad@example.com', Icons.support_outlined),
  _DemoRole('ghost', 'deleted_user@gmail.com', Icons.visibility_off_outlined),
];

// The reference's `.status-badge.authenticated` uses a literal
// `rgba(34, 197, 94, .15)` background (Tailwind green-500), distinct from
// this app's own dark-teal `AppColors.success` token — kept as a one-off
// literal here to match the live screenshot exactly.
const _liveGreen = Color(0xFF22C55E);

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() =>
      _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  bool _isLoading = false;
  _DemoRole? _activeRole;

  Future<void> _selectRole(_DemoRole role) async {
    if (_isLoading) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _isLoading = true);
    final result = await ref
        .read(authRepositoryProvider)
        .login(
          identifier: role.email,
          password: _sharedDemoPassword,
          rememberMe: false,
        );
    if (!mounted) return;
    setState(() => _isLoading = false);

    switch (result) {
      case ApiSuccess(data: final login)
          when login.accessToken != null && login.userId != null:
        await ref
            .read(sessionControllerProvider.notifier)
            .setAuthenticated(
              accessToken: login.accessToken!,
              userId: login.userId!,
            );
        if (!mounted) return;
        setState(() => _activeRole = role);
        // Pushed (not `.go`) so back returns to the role picker rather
        // than the picker being dropped from the stack — matches tapping
        // the status card above it, which already pushes here too.
        context.push(AppRoutes.demoDashboard);
      case ApiSuccess():
        // MFA-gated or suspended demo accounts aren't a scenario the
        // shared-password shortcut handles — same as the web reference.
        _showMessage(l10n.roleSelectionLoginFailed);
      case ApiError(:final failure):
        _showMessage(
          failure.kind == ApiFailureKind.unauthorized
              ? l10n.roleSelectionAccountNotSeeded
              : failure.debugMessage,
        );
    }
  }

  Future<void> _logout() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.profileLogout,
      message: l10n.profileLogoutConfirm,
    );
    if (!confirmed) return;
    await ref.read(sessionControllerProvider.notifier).logout();
    if (!mounted) return;
    setState(() => _activeRole = null);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionControllerProvider);
    final isAuthenticated = session is SessionAuthenticated;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: BrandTopBar(
          leading: isAuthenticated
              ? TextButton(
                  onPressed: _logout,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                  ),
                  child: Text(l10n.profileLogout),
                )
              : null,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.roleSelectionSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  _StatusCard(
                    isAuthenticated: isAuthenticated,
                    activeRole: _activeRole,
                    userId: isAuthenticated ? session.userId : null,
                    onTap: () => context.push(AppRoutes.demoDashboard),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  ..._demoRoles.map(
                    (r) => _RoleCard(
                      icon: r.icon,
                      label: _roleLabel(l10n, r.id),
                      isLoading: _isLoading,
                      onTap: () => _selectRole(r),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _roleLabel(AppLocalizations l10n, String id) => switch (id) {
    'admin' => l10n.roleAdministrator,
    'user' => l10n.roleStandardUser,
    'moderator' => l10n.roleModerator,
    'support' => l10n.roleSupportStaff,
    'ghost' => l10n.roleGhostMode,
    _ => id,
  };
}

/// Ported from SNS.Web's `.status-card`: a header row (label + badge pill)
/// separated by a divider from the active-role display below it.
class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.isAuthenticated,
    required this.activeRole,
    required this.userId,
    required this.onTap,
  });

  final bool isAuthenticated;
  final _DemoRole? activeRole;
  final String? userId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;

    final title = activeRole != null
        ? _roleLabelFor(l10n, activeRole!.id)
        : (isAuthenticated
              ? l10n.roleSelectionCurrentRoleAuthenticated(userId ?? '')
              : l10n.roleSelectionGuestTitle);
    final subtitle = activeRole?.email ?? l10n.roleSelectionGuestSubtitle;
    final icon = activeRole?.icon ?? Icons.person_outline;

    return Material(
      color: scheme.bgSurface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: scheme.border),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _StatusBadge(isAuthenticated: isAuthenticated),
                  const Spacer(),
                  Text(
                    l10n.roleSelectionCurrentRoleLabel,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: scheme.textSecondary,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
                child: Divider(height: 1, color: scheme.border),
              ),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isAuthenticated
                          ? AppColors.primary
                          : scheme.textMuted,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(icon, color: scheme.textInverse, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.s4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: scheme.textPrimary,
                          ),
                        ),
                        Text(
                          subtitle,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _roleLabelFor(AppLocalizations l10n, String id) => switch (id) {
    'admin' => l10n.roleAdministrator,
    'user' => l10n.roleStandardUser,
    'moderator' => l10n.roleModerator,
    'support' => l10n.roleSupportStaff,
    'ghost' => l10n.roleGhostMode,
    _ => id,
  };
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isAuthenticated});
  final bool isAuthenticated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = isAuthenticated ? _liveGreen : AppColors.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.full),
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
            isAuthenticated
                ? l10n.roleSelectionAuthenticatedBadge
                : l10n.roleSelectionGuestBadge,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

/// Ported from SNS.Web's `.role-card`: a solid primary-color icon square
/// on the physical right, the role label to its left.
class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.label,
    required this.isLoading,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: Material(
        color: scheme.bgMain,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          onTap: isLoading ? null : onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: scheme.border),
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            padding: const EdgeInsets.all(AppSpacing.s4),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(icon, color: scheme.textInverse, size: 24),
                ),
                const SizedBox(width: AppSpacing.s4),
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
