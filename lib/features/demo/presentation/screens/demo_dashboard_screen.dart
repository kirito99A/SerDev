import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/brand_top_bar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../session/application/session_controller.dart';
import '../../../session/application/session_state.dart';

class _DemoPage {
  const _DemoPage(
    this.title,
    this.description,
    this.route,
    this.icon, {
    this.hasParams = false,
  });
  final String title;
  final String description;
  final String route;
  final IconData icon;
  // `generateQueryParams`/`queryParams` on the reference's own `DemoPage` —
  // shows the "Params" badge for routes that need dynamically-generated
  // values this demo shortcut can't supply, same set as `DEMO_CONFIG`.
  final bool hasParams;
}

/// A QA/navigation hub linking every screen in the app — mirrors
/// SNS.Web's `DEMO_CONFIG` exactly: 4 Authentication + 2 Registration +
/// 2 Demo Pages + 6 Account Settings = 14 total pages. Ported line-by-line
/// from `demo-dashboard.html`/`.css`: the shared `BrandTopBar` (matching
/// `demo-layout`'s own persistent nav), an in-body title/subtitle/count
/// pill (`.dashboard-header`), and — per page — a bordered card with an
/// icon badge, an optional "Params" tag, and a "فتح ←" open link
/// (`.page-card`).
class DemoDashboardScreen extends ConsumerStatefulWidget {
  const DemoDashboardScreen({super.key});

  @override
  ConsumerState<DemoDashboardScreen> createState() =>
      _DemoDashboardScreenState();
}

class _DemoDashboardScreenState extends ConsumerState<DemoDashboardScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
  }

  Map<String, List<_DemoPage>> _categories(AppLocalizations l10n) => {
    l10n.demoCategoryAuthentication: [
      _DemoPage(
        l10n.authSignIn,
        l10n.demoDescriptionLogin,
        AppRoutes.login,
        Icons.login,
      ),
      _DemoPage(
        l10n.passkeyLoginTitle,
        l10n.demoDescriptionPasskey,
        AppRoutes.passkeyLogin,
        Icons.key_outlined,
        hasParams: true,
      ),
      _DemoPage(
        l10n.authenticatorLoginTitle,
        l10n.demoDescriptionAuthenticator,
        AppRoutes.login,
        Icons.smartphone_outlined,
        hasParams: true,
      ),
      _DemoPage(
        l10n.tfaTitle,
        l10n.demoDescriptionEmailOtp,
        AppRoutes.login,
        Icons.verified_user_outlined,
        hasParams: true,
      ),
    ],
    l10n.demoCategoryRegistration: [
      _DemoPage(
        l10n.authJoinTitle,
        l10n.demoDescriptionRegister,
        AppRoutes.register,
        Icons.person_add_alt_outlined,
      ),
      _DemoPage(
        l10n.verifyTitle,
        l10n.demoDescriptionVerify,
        AppRoutes.register,
        Icons.check_circle_outline,
        hasParams: true,
      ),
    ],
    l10n.demoCategoryDemoPages: [
      _DemoPage(
        l10n.roleSelectionTitle,
        l10n.demoDescriptionRoleSelection,
        AppRoutes.roleSelection,
        Icons.group_outlined,
      ),
      _DemoPage(
        l10n.demoDashboardTitle,
        l10n.demoDescriptionDashboard,
        AppRoutes.demoDashboard,
        Icons.dashboard_outlined,
      ),
    ],
    l10n.demoCategoryAccountSettings: [
      _DemoPage(
        l10n.accountHomeTitle,
        l10n.demoDescriptionAccountHome,
        AppRoutes.account,
        Icons.home_outlined,
      ),
      _DemoPage(
        l10n.personalInformationTitle,
        l10n.demoDescriptionPersonalInfo,
        AppRoutes.personalInformation,
        Icons.badge_outlined,
      ),
      _DemoPage(
        l10n.securitySettingsTitle,
        l10n.demoDescriptionSecurity,
        AppRoutes.securitySettings,
        Icons.fingerprint,
      ),
      _DemoPage(
        l10n.sessionsTitle,
        l10n.demoDescriptionSessions,
        AppRoutes.sessions,
        Icons.gpp_good_outlined,
      ),
      _DemoPage(
        l10n.passwordManagementTitle,
        l10n.demoDescriptionPasswordManagement,
        AppRoutes.passwordManagement,
        Icons.key_outlined,
      ),
      _DemoPage(
        l10n.accountArchiveTitle,
        l10n.demoDescriptionArchive,
        AppRoutes.accountArchive,
        Icons.archive_outlined,
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    final isAuthenticated =
        ref.watch(sessionControllerProvider) is SessionAuthenticated;
    final categories = _categories(l10n);
    final totalPages = categories.values.fold<int>(
      0,
      (sum, list) => sum + list.length,
    );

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
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // `.dashboard-header` / `.header-content`: title, subtitle,
              // then the "N total pages" pill.
              Text(
                l10n.demoDashboardTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                l10n.demoDashboardSubtitle,
                style: TextStyle(fontSize: 16, color: scheme.textSecondary),
              ),
              const SizedBox(height: AppSpacing.s2),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s3,
                  vertical: AppSpacing.s1,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  l10n.demoDashboardTotalPages(totalPages),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s6),
              // `.search-box`.
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: l10n.demoDashboardSearchHint,
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: scheme.bgSurface,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.s4,
                    horizontal: AppSpacing.s4,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    borderSide: BorderSide(color: scheme.border),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s6),
              ...categories.entries.map((entry) {
                final pages = entry.value
                    .where(
                      (p) =>
                          _query.isEmpty ||
                          p.title.toLowerCase().contains(_query) ||
                          p.description.toLowerCase().contains(_query),
                    )
                    .toList();
                if (pages.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s6),
                  child: Theme(
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: const EdgeInsets.only(top: AppSpacing.s4),
                      title: Text(
                        entry.key,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      children: pages
                          .map((p) => _PageCard(page: p, l10n: l10n))
                          .toList(),
                    ),
                  ),
                );
              }),
              if (categories.values.every(
                (pages) => pages.every(
                  (p) =>
                      _query.isNotEmpty &&
                      !p.title.toLowerCase().contains(_query) &&
                      !p.description.toLowerCase().contains(_query),
                ),
              ))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      Icon(Icons.search_off, size: 48, color: scheme.textMuted),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        l10n.demoDashboardNoResults,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: scheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        l10n.demoDashboardNoResultsDesc,
                        style: TextStyle(color: scheme.textMuted),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ported from SNS.Web's `.page-card`: a bordered surface with an icon
/// badge + optional "Params" tag up top, the title/description in the
/// middle, and a divided "فتح ←" open-link footer.
class _PageCard extends StatelessWidget {
  const _PageCard({required this.page, required this.l10n});
  final _DemoPage page;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s4),
      child: Material(
        color: scheme.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () => context.push(page.route),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: scheme.border),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            padding: const EdgeInsets.all(AppSpacing.s5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // `.card-header`: icon-wrapper + optional Params badge.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Icon(
                        page.icon,
                        color: scheme.textInverse,
                        size: 26,
                      ),
                    ),
                    if (page.hasParams)
                      Tooltip(
                        message: l10n.demoDashboardRequiresParams,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Literally "Params" in the reference too —
                              // not translated, even on the Arabic build.
                              const Text(
                                'Params',
                                style: TextStyle(
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.info_outline,
                                size: 14,
                                color: AppColors.warning,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s4),
                // `.card-body`.
                Text(
                  page.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: scheme.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  page.description,
                  style: TextStyle(fontSize: 13, color: scheme.textMuted),
                ),
                const SizedBox(height: AppSpacing.s4),
                Divider(height: 1, color: scheme.border),
                const SizedBox(height: AppSpacing.s4),
                // `.card-footer` / `.open-btn`.
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      l10n.demoDashboardOpenPage,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    const Icon(
                      Icons.arrow_back,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
