import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../profile/application/profile_providers.dart';
import '../../application/account_settings_providers.dart';
import '../../data/account_settings_models.dart';
import '../widgets/account_settings_scaffold.dart';

class AccountHomeScreen extends ConsumerStatefulWidget {
  const AccountHomeScreen({super.key});

  @override
  ConsumerState<AccountHomeScreen> createState() => _AccountHomeScreenState();
}

class _AccountHomeScreenState extends ConsumerState<AccountHomeScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  UserInformation? _info;

  @override
  void initState() {
    super.initState();
    _loadEmail();
  }

  Future<void> _loadEmail() async {
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .getUserInformation();
    if (!mounted) return;
    if (result case ApiSuccess(:final data)) {
      setState(() => _info = data);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(myProfileProvider).asData?.value;

    // Matches the reference's `search-results-overlay`: nothing renders
    // below the search bar until the user actually types something.
    final destinations = _query.isEmpty
        ? const <(IconData, String, String, String)>[]
        : <(IconData, String, String, String)>[
            (
              Icons.badge_outlined,
              l10n.personalInformationTitle,
              l10n.personalInformationSubtitle,
              AppRoutes.personalInformation,
            ),
            (
              Icons.shield_outlined,
              l10n.securitySettingsTitle,
              l10n.securitySettingsSubtitle,
              AppRoutes.securitySettings,
            ),
            (
              Icons.devices_outlined,
              l10n.sessionsTitle,
              l10n.sessionsSubtitle,
              AppRoutes.sessions,
            ),
            (
              Icons.key_outlined,
              l10n.passwordManagementTitle,
              l10n.passwordManagementSubtitle,
              AppRoutes.passwordManagement,
            ),
            (
              Icons.archive_outlined,
              l10n.accountArchiveTitle,
              l10n.accountArchiveSubtitle,
              AppRoutes.accountArchive,
            ),
          ].where((d) => d.$2.toLowerCase().contains(_query)).toList();

    return AccountSettingsScaffold(
      section: AccountSettingsSection.home,
      title: l10n.accountHomeTitle,
      // `.main-container.home-content`: a centered flex column, padding
      // spacing-8(32) vertical / spacing-4(16) horizontal, gap spacing-8(32)
      // between `.account-info` and `.search-container`, capped at 800px.
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s8,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              // `.account-info`: flex column, centered, gap spacing-4(16).
              child: Column(
                children: [
                  // `.picture-wrapper`: 120px circle, 2px primary border,
                  // 4px inner padding.
                  Container(
                    width: 120,
                    height: 120,
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(
                        BorderSide(color: AppColors.primary, width: 2),
                      ),
                    ),
                    child: AppAvatar(
                      imageUrl: profile?.profilePictureUrl,
                      fallbackText: profile?.fullName ?? '',
                      radius: 56,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  // `.info`: centered text; `h1` = header-3 (28px) bold,
                  // margin-bottom spacing-1(4px); `p` = text-base(16px)
                  // text-muted.
                  Text(
                    profile?.fullName ?? '',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  if (_info?.email.isNotEmpty ?? false) ...[
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      _info!.email,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          // `.search-container`: full width, capped at 600px.
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0D000000),
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    textDirection: TextDirection.rtl,
                    onChanged: (v) =>
                        setState(() => _query = v.trim().toLowerCase()),
                    decoration: InputDecoration(
                      hintText: l10n.accountHomeSearchHint,
                      hintTextDirection: TextDirection.rtl,
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.accent,
                        size: 20,
                      ),
                      filled: true,
                      fillColor: AppColors.light.bgSurface,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.s4,
                        horizontal: AppSpacing.s4,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: BorderSide(color: AppColors.light.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: BorderSide(color: AppColors.light.border),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s6),
          ...destinations.map(
            (d) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Icon(d.$1, color: AppColors.primary),
                title: Text(d.$2),
                subtitle: Text(d.$3),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(d.$4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
