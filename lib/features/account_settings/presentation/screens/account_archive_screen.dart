import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';
import '../../../../core/widgets/loading_indicators.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../session/application/session_controller.dart';
import '../../../session/application/session_state.dart';
import '../../application/account_settings_providers.dart';
import '../../data/account_settings_models.dart';
import '../widgets/account_settings_scaffold.dart';
import '../widgets/archive_action_badge.dart';
import '../widgets/archive_log_tiles.dart';

class AccountArchiveScreen extends ConsumerStatefulWidget {
  const AccountArchiveScreen({super.key});

  @override
  ConsumerState<AccountArchiveScreen> createState() =>
      _AccountArchiveScreenState();
}

class _AccountArchiveScreenState extends ConsumerState<AccountArchiveScreen> {
  List<ArchiveEntry>? _accountItems;
  List<IdentityArchiveEntry>? _identityItems;
  List<PasswordArchiveEntry>? _passwordItems;
  ApiFailure? _failure;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failure = null);
    final session = ref.read(sessionControllerProvider);
    final userId = session is SessionAuthenticated ? session.userId : null;
    if (userId == null) {
      setState(() {
        _accountItems = const [];
        _identityItems = const [];
        _passwordItems = const [];
      });
      return;
    }
    final repo = ref.read(accountSettingsRepositoryProvider);
    final results = await Future.wait([
      repo.getUserArchive(targetUserId: userId),
      repo.getUserIdentityArchive(targetUserId: userId),
      repo.getUserPasswordArchive(targetUserId: userId),
    ]);
    if (!mounted) return;

    final accountResult = results[0] as ApiResult<List<ArchiveEntry>>;
    final identityResult = results[1] as ApiResult<List<IdentityArchiveEntry>>;
    final passwordResult = results[2] as ApiResult<List<PasswordArchiveEntry>>;

    ApiFailure? failure;
    setState(() {
      if (accountResult case ApiSuccess(:final data)) {
        _accountItems = data;
      } else if (accountResult case ApiError(failure: final f)) {
        failure = f;
      }
      if (identityResult case ApiSuccess(:final data)) {
        _identityItems = data;
      } else if (identityResult case ApiError(failure: final f)) {
        failure ??= f;
      }
      if (passwordResult case ApiSuccess(:final data)) {
        _passwordItems = data;
      } else if (passwordResult case ApiError(failure: final f)) {
        failure ??= f;
      }
      _failure = failure;
    });
  }

  Future<void> _exportData() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _isExporting = true);
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .exportAccountData();
    if (!mounted) return;
    setState(() => _isExporting = false);
    if (result is ApiSuccess) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.accountArchiveExportStarted)));
    } else if (result case ApiError(:final failure)) {
      final message = switch (failure.kind) {
        ApiFailureKind.validation => l10n.accountArchiveExportAlreadyPending,
        ApiFailureKind.server => l10n.securityUpdateFailedServer,
        ApiFailureKind.network => l10n.commonNoInternet,
        _ => l10n.commonSomethingWentWrong,
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AccountSettingsScaffold(
      section: AccountSettingsSection.archive,
      title: l10n.accountArchiveHeaderTitle,
      subtitle: l10n.accountArchiveHeaderSubtitle,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: _buildBody(l10n),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;

    return AppRefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Request Account Data card
            Container(
              decoration: BoxDecoration(
                color: scheme.bgSurface,
                border: Border.all(color: scheme.border),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              padding: const EdgeInsets.all(AppSpacing.s6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.file_download_outlined,
                    size: 28,
                    color: scheme.textMuted,
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    l10n.accountArchiveRequestTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    l10n.accountArchiveRequestDescription,
                    style: TextStyle(fontSize: 14, color: scheme.textMuted),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s6,
                          vertical: AppSpacing.s3,
                        ),
                      ),
                      onPressed: _isExporting ? null : _exportData,
                      child: _isExporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(l10n.accountArchiveRequestButton),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s6),

            // Account History card
            _ArchiveCard(
              icon: Icons.history,
              title: l10n.accountArchiveHistoryTitle,
              showMore: _accountItems != null && _accountItems!.isNotEmpty,
              expanded: false,
              isNavigate: true,
              onToggle: () => context.push(AppRoutes.accountArchiveHistory),
              child: _buildAccountHistory(l10n),
            ),
            const SizedBox(height: AppSpacing.s6),

            // Identity History card
            _ArchiveCard(
              icon: Icons.verified_outlined,
              title: l10n.accountArchiveIdentityTitle,
              showMore: _identityItems != null && _identityItems!.isNotEmpty,
              expanded: false,
              isNavigate: true,
              onToggle: () => context.push(AppRoutes.identityArchiveHistory),
              child: _buildIdentityHistory(l10n),
            ),
            const SizedBox(height: AppSpacing.s6),

            // Password History card
            _ArchiveCard(
              icon: Icons.key_outlined,
              title: l10n.accountArchivePasswordTitle,
              iconTint: AppColors.error,
              showMore: _passwordItems != null && _passwordItems!.isNotEmpty,
              expanded: false,
              isNavigate: true,
              onToggle: () => context.push(AppRoutes.passwordArchiveHistory),
              child: _buildPasswordHistory(l10n),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountHistory(AppLocalizations l10n) {
    final items = _accountItems;
    if (items == null) {
      if (_failure != null) {
        return ErrorView(failure: _failure!, onRetry: _load);
      }
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircleLoader()),
      );
    }
    if (items.isEmpty) {
      return _EmptyRow(message: l10n.accountArchiveNoEntries);
    }
    final visible = items.take(3).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 640) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text(l10n.accountArchiveColumnAction)),
                DataColumn(label: Text(l10n.accountArchiveColumnReason)),
                DataColumn(label: Text(l10n.accountArchiveColumnPerformedBy)),
                DataColumn(label: Text(l10n.accountArchiveColumnDate)),
              ],
              rows: visible
                  .map(
                    (e) => DataRow(
                      cells: [
                        DataCell(ArchiveActionBadge(type: e.type, l10n: l10n)),
                        DataCell(
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 260),
                            child: Text(
                              e.reason,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            e.performedByUserName.isNotEmpty
                                ? '@${e.performedByUserName}'
                                : l10n.accountArchivePerformedBySystem,
                          ),
                        ),
                        DataCell(
                          Text(
                            e.createdAt != null
                                ? archiveDateFormat.format(
                                    e.createdAt!.toLocal(),
                                  )
                                : '—',
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          );
        }

        return Column(
          children: visible.map((e) => _HistoryTile(entry: e)).toList(),
        );
      },
    );
  }

  Widget _buildIdentityHistory(AppLocalizations l10n) {
    final items = _identityItems;
    if (items == null) {
      if (_failure != null) {
        return ErrorView(failure: _failure!, onRetry: _load);
      }
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircleLoader()),
      );
    }
    if (items.isEmpty) {
      return _EmptyRow(message: l10n.accountArchiveNoEntries);
    }
    final visible = items.take(3).toList();
    return Column(
      children: visible
          .map((e) => IdentityLogTile(entry: e, l10n: l10n))
          .toList(),
    );
  }

  Widget _buildPasswordHistory(AppLocalizations l10n) {
    final items = _passwordItems;
    if (items == null) {
      if (_failure != null) {
        return ErrorView(failure: _failure!, onRetry: _load);
      }
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircleLoader()),
      );
    }
    if (items.isEmpty) {
      return _EmptyRow(message: l10n.accountArchiveNoEntries);
    }
    final visible = items.take(3).toList();
    return Column(
      children: visible
          .map((e) => PasswordLogTile(entry: e, l10n: l10n))
          .toList(),
    );
  }
}

/// `.card.history-card`: header (tinted icon-square + title) — divider —
/// body — footer with the centered "show more" toggle.
class _ArchiveCard extends StatelessWidget {
  const _ArchiveCard({
    required this.icon,
    required this.title,
    required this.child,
    required this.showMore,
    required this.expanded,
    required this.onToggle,
    this.iconTint = AppColors.primary,
    this.isNavigate = false,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final bool showMore;
  final bool expanded;
  final VoidCallback onToggle;
  final Color iconTint;

  /// When true, the footer button always reads "Show more" with a forward
  /// chevron and navigates to a dedicated screen instead of toggling an
  /// inline expanded state (used by the Account History card, which has
  /// its own paginated detail screen).
  final bool isNavigate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    return Container(
      decoration: BoxDecoration(
        color: scheme.bgCard,
        border: Border.all(color: scheme.border),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s6,
              vertical: AppSpacing.s5,
            ),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: scheme.border)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: iconTint.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(icon, size: 18, color: iconTint),
                ),
                const SizedBox(width: AppSpacing.s3),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(AppSpacing.s6), child: child),
          if (showMore)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.s4),
              decoration: BoxDecoration(
                color: scheme.bgSecondary,
                border: Border(top: BorderSide(color: scheme.border)),
              ),
              child: Center(
                child: TextButton.icon(
                  onPressed: onToggle,
                  icon: Icon(
                    isNavigate
                        ? Icons.expand_more
                        : (expanded ? Icons.expand_less : Icons.expand_more),
                    size: 18,
                  ),
                  label: Text(
                    isNavigate || !expanded
                        ? l10n.accountArchiveShowMore
                        : l10n.accountArchiveShowLess,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyRow extends StatelessWidget {
  const _EmptyRow({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(
          message,
          style: TextStyle(color: Theme.of(context).hintColor),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.entry});
  final ArchiveEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ArchiveActionBadge(type: entry.type, l10n: l10n),
              if (entry.createdAt != null)
                Text(
                  archiveDateFormat.format(entry.createdAt!.toLocal()),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
          if (entry.reason.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(entry.reason, style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 6),
          Text(
            entry.performedByUserName.isNotEmpty
                ? '@${entry.performedByUserName}'
                : l10n.accountArchivePerformedBySystem,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.accent),
          ),
        ],
      ),
    );
  }
}
