import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/brand_top_bar.dart';

enum AccountSettingsSection {
  home,
  personalInformation,
  securitySettings,
  sessions,
  passwordManagement,
  archive,
}

/// Desktop/web gets a persistent left sidebar (multi-column layout);
/// mobile gets a single-column screen reached through a hamburger-triggered
/// drawer, matching SNS.Web's `settings-layout` shell: a constant brand bar
/// (hamburger/logo/site-name — never a per-page title) plus a `sidebar-menu`
/// that's inline on desktop and an overlay on mobile.
class AccountSettingsScaffold extends StatelessWidget {
  const AccountSettingsScaffold({
    super.key,
    required this.section,
    required this.title,
    required this.body,
    this.subtitle,
    this.actions,
  });

  final AccountSettingsSection section;
  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget>? actions;

  static const _wideBreakpoint = 840.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideBreakpoint;
        return Scaffold(
          appBar: BrandTopBar(
            leading: isWide
                ? null
                : Builder(
                    builder: (context) => IconButton(
                      icon: const Icon(Icons.menu),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),
          ),
          drawer: isWide
              ? null
              : Drawer(
                  width: MediaQuery.sizeOf(context).width,
                  child: _AccountSettingsDrawerContent(current: section),
                ),
          body: isWide
              ? Row(
                  children: [
                    SizedBox(
                      // Matches SNS.Web's `--sidebar-width: 300px`.
                      width: 300,
                      child: _AccountSettingsNav(current: section),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: _SectionBody(
                        section: section,
                        title: title,
                        subtitle: subtitle,
                        actions: actions,
                        body: body,
                      ),
                    ),
                  ],
                )
              : _SectionBody(
                  section: section,
                  title: title,
                  subtitle: subtitle,
                  actions: actions,
                  body: body,
                ),
        );
      },
    );
  }
}

/// The reference's `home-content` shows no heading at all (the avatar/name
/// header speaks for itself); every other sub-page loses its former AppBar
/// title now that the top bar is constant, so it gets a lightweight in-body
/// heading instead.
class _SectionBody extends StatelessWidget {
  const _SectionBody({
    required this.section,
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.body,
  });

  final AccountSettingsSection section;
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    if (section == AccountSettingsSection.home) return body;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    // `.title-section h1` (header-3, bold) / `.subtitle-text` (text-base,
    // text-secondary) from SNS.Web's `_utilities.css`.
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  if (actions != null) ...actions!,
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(
                  subtitle!,
                  style: TextStyle(fontSize: 16, color: scheme.textSecondary),
                ),
              ],
            ],
          ),
        ),
        Expanded(child: body),
      ],
    );
  }
}

/// Full-height drawer content: the brand bar (with a close `X` in place of
/// the hamburger) on top, then the same nav list used on desktop.
class _AccountSettingsDrawerContent extends StatelessWidget {
  const _AccountSettingsDrawerContent({required this.current});
  final AccountSettingsSection current;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BrandTopBar(
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
        Expanded(
          child: SafeArea(
            top: false,
            child: _AccountSettingsNav(current: current),
          ),
        ),
      ],
    );
  }
}

/// Icon tint pairs ported verbatim from SNS.Web's `settings-layout.css`
/// (`.home-icon-style`, `.personal-info-icon-style`, `.security-icon-style`
/// — shared by both Security Settings and Sessions in the reference's own
/// `SETTINGS_CONFIG` — and `.archive-icon-style`).
class _NavTint {
  const _NavTint(this.background, this.icon);
  final Color background;
  final Color icon;
}

const _homeTint = _NavTint(Color(0xFFEADDFF), Color(0xFF4F378B));
const _personalInfoTint = _NavTint(Color(0xFFBBF7D0), Color(0xFF166534));
const _securityTint = _NavTint(Color(0xFFBAE6FD), Color(0xFF0369A1));
const _archiveTint = _NavTint(Color(0xFFFED7AA), Color(0xFF9A3412));

/// Selected-row highlight, matched to the live reference screenshot.
const _selectedRowColor = Color(0xFFF3EFE6);

class _AccountSettingsNav extends StatelessWidget {
  const _AccountSettingsNav({required this.current});
  final AccountSettingsSection current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items =
        <(AccountSettingsSection, IconData, _NavTint, String, String)>[
          (
            AccountSettingsSection.home,
            Icons.home_rounded,
            _homeTint,
            l10n.accountSettingsNavHome,
            AppRoutes.account,
          ),
          (
            AccountSettingsSection.personalInformation,
            Icons.badge_rounded,
            _personalInfoTint,
            l10n.personalInformationTitle,
            AppRoutes.personalInformation,
          ),
          (
            AccountSettingsSection.securitySettings,
            Icons.fingerprint_rounded,
            _securityTint,
            l10n.securitySettingsTitle,
            AppRoutes.securitySettings,
          ),
          (
            AccountSettingsSection.sessions,
            Icons.gpp_good_rounded,
            _securityTint,
            l10n.accountSettingsNavSessions,
            AppRoutes.sessions,
          ),
          (
            AccountSettingsSection.archive,
            Icons.archive_rounded,
            _archiveTint,
            l10n.accountArchiveTitle,
            AppRoutes.accountArchive,
          ),
        ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 12),
            child: Text(
              l10n.accountSettingsDrawerTitle,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ...items.map(
            (item) => _NavCard(
              icon: item.$2,
              tint: item.$3,
              label: item.$4,
              selected: item.$1 == current,
              onTap: () {
                if (Scaffold.maybeOf(context)?.hasDrawer ?? false) {
                  Navigator.maybeOf(context)?.maybePop();
                }
                context.go(item.$5);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  const _NavCard({
    required this.icon,
    required this.tint,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final _NavTint tint;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected
            ? (isDark
                  ? AppColors.primary.withValues(alpha: 0.18)
                  : _selectedRowColor)
            : scheme.bgCard,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: selected ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: selected ? AppColors.primary : scheme.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tint.background,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: tint.icon, size: 22),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
