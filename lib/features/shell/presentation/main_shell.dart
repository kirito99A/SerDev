import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  static const _tabs = [
    AppRoutes.posts,
    AppRoutes.projects,
    AppRoutes.connections,
    AppRoutes.search,
    AppRoutes.profile,
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = _tabs.indexOf(location);
    return index == -1 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentIndex = _currentIndex(context);

    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: _FloatingNavigationBar(
        currentIndex: currentIndex,
        onSelected: (index) => context.go(_tabs[index]),
        labels: [
          l10n.navHome,
          'المشاريع',
          l10n.navConnections,
          'Search',
          l10n.navProfile,
        ],
        icons: const [
          (Icons.home_outlined, Icons.home),
          (Icons.folder_open_outlined, Icons.folder),
          (Icons.people_outline, Icons.people),
          (Icons.search_outlined, Icons.search),
          (Icons.person_outline, Icons.person),
        ],
      ),
    );
  }
}

class _FloatingNavigationBar extends StatelessWidget {
  const _FloatingNavigationBar({
    required this.currentIndex,
    required this.onSelected,
    required this.labels,
    required this.icons,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;
  final List<String> labels;
  final List<(IconData, IconData)> icons;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.dark.bgCard
              : Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: List.generate(
            icons.length,
            (index) => Expanded(
              child: _FloatingNavigationItem(
                icon: icons[index],
                label: labels[index],
                isSelected: currentIndex == index,
                onTap: () => onSelected(index),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingNavigationItem extends StatelessWidget {
  const _FloatingNavigationItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final (IconData, IconData) icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final inactiveColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.dark.textSecondary
        : const Color(0xFF3D3A3B);
    final iconWidget = Container(
      width: 42,
      height: 42,
      decoration: isSelected
          ? const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            )
          : null,
      alignment: Alignment.center,
      child: Icon(
        isSelected ? icon.$2 : icon.$1,
        color: isSelected ? Colors.white : inactiveColor,
        size: 23,
      ),
    );

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform.translate(
            offset: isSelected ? const Offset(0, -8) : Offset.zero,
            child: iconWidget,
          ),
          if (isSelected)
            Transform.translate(
              offset: const Offset(0, -5),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
