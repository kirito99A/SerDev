import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_custom_loader.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../session/application/session_controller.dart';
import '../../../session/application/session_state.dart';
import '../../application/account_settings_providers.dart';
import '../../data/account_settings_models.dart';
import '../widgets/archive_action_badge.dart';
import '../widgets/archive_log_tiles.dart';
import '../widgets/archive_pagination_bar.dart';

/// Ported from SNS.Web's `AccountArchiveComponent`: the full, paginated
/// Account History table reached via the summary card's "Show more" —
/// same `pageSize: 1` behaviour as the reference (one entry per page).
class AccountHistoryDetailScreen extends ConsumerStatefulWidget {
  const AccountHistoryDetailScreen({super.key});

  @override
  ConsumerState<AccountHistoryDetailScreen> createState() =>
      _AccountHistoryDetailScreenState();
}

class _AccountHistoryDetailScreenState
    extends ConsumerState<AccountHistoryDetailScreen> {
  PagedArchive? _page;
  ApiFailure? _failure;
  int _currentPage = 1;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _failure = null;
      _isLoading = true;
    });
    final session = ref.read(sessionControllerProvider);
    final userId = session is SessionAuthenticated ? session.userId : null;
    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .getUserArchivePage(targetUserId: userId, currentPage: _currentPage);
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      switch (result) {
        case ApiSuccess(:final data):
          _page = data;
        case ApiError(:final failure):
          _failure = failure;
      }
    });
  }

  void _goToPage(int page) {
    if (page == _currentPage) return;
    setState(() => _currentPage = page);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.accountArchiveHistoryTitle)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: _buildCard(l10n),
        ),
      ),
    );
  }

  Widget _buildCard(AppLocalizations l10n) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    final page = _page;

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
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s6),
            child: _buildBody(l10n, page),
          ),
          if (page != null && page.totalPages > 1)
            Container(
              padding: const EdgeInsets.all(AppSpacing.s4),
              decoration: BoxDecoration(
                color: scheme.bgSecondary,
                border: Border(top: BorderSide(color: scheme.border)),
              ),
              child: Center(
                child: ArchivePaginationBar(
                  currentPage: page.currentPage,
                  totalPages: page.totalPages,
                  onPageChange: _goToPage,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n, PagedArchive? page) {
    if (_isLoading && page == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: AppCustomLoader(size: 72)),
      );
    }
    if (page == null) {
      if (_failure != null) {
        return ErrorView(failure: _failure!, onRetry: _load);
      }
      return _EmptyRow(message: l10n.accountArchiveNoEntries);
    }
    if (page.items.isEmpty) {
      return _EmptyRow(message: l10n.accountArchiveNoEntries);
    }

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
              rows: page.items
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
          children: page.items.map((e) => _HistoryTile(entry: e)).toList(),
        );
      },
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
