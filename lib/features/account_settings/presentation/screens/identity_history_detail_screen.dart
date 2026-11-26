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
import '../widgets/archive_log_tiles.dart';
import '../widgets/archive_pagination_bar.dart';

/// Ported from SNS.Web's `IdentityArchiveComponent`: the full, paginated
/// Identity History log list — `pageSize: 10`, matching the reference.
class IdentityHistoryDetailScreen extends ConsumerStatefulWidget {
  const IdentityHistoryDetailScreen({super.key});

  @override
  ConsumerState<IdentityHistoryDetailScreen> createState() =>
      _IdentityHistoryDetailScreenState();
}

class _IdentityHistoryDetailScreenState
    extends ConsumerState<IdentityHistoryDetailScreen> {
  PagedIdentityArchive? _page;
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
        .getUserIdentityArchivePage(
          targetUserId: userId,
          currentPage: _currentPage,
        );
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
        appBar: AppBar(title: Text(l10n.accountArchiveIdentityTitle)),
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

  Widget _buildBody(AppLocalizations l10n, PagedIdentityArchive? page) {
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
    return Column(
      children: page.items
          .map((e) => IdentityLogTile(entry: e, l10n: l10n))
          .toList(),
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
