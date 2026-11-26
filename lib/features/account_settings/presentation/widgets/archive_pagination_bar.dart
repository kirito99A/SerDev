import 'package:flutter/material.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// `app-pagination`: a sliding 5-page window plus prev/next chevrons.
/// Forced into a fixed left-to-right physical order — matching the live
/// reference exactly (both the button glyphs *and* their positions are
/// mirrored under RTL there) — rather than relying on ambient RTL mirroring,
/// which would leave the arrows swapped relative to the real site. Shared
/// by all three paginated archive-history screens.
class ArchivePaginationBar extends StatelessWidget {
  const ArchivePaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChange,
  });

  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChange;

  List<int> _windowedPages() {
    if (totalPages <= 0) return const [];
    var start = (currentPage - 2).clamp(1, totalPages);
    var end = (start + 4).clamp(1, totalPages);
    if (end - start < 4) {
      start = (end - 4).clamp(1, totalPages);
    }
    return [for (var p = start; p <= end; p++) p];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Descending so that, laid out left-to-right, page 1 ends up on the
    // physical right (next to the "previous" control) — matching the
    // reference's RTL-mirrored page-number order.
    final pages = _windowedPages().reversed.toList();

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.accountArchivePaginationNext,
            onPressed: currentPage < totalPages
                ? () => onPageChange(currentPage + 1)
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          for (final p in pages)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: _PageButton(
                page: p,
                selected: p == currentPage,
                onTap: () => onPageChange(p),
              ),
            ),
          IconButton(
            tooltip: l10n.accountArchivePaginationPrevious,
            onPressed: currentPage > 1
                ? () => onPageChange(currentPage - 1)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    required this.page,
    required this.selected,
    required this.onTap,
  });
  final int page;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: selected ? null : onTap,
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          child: Text(
            '$page',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : null,
            ),
          ),
        ),
      ),
    );
  }
}
