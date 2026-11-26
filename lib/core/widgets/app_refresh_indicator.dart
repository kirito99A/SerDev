import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// Thin wrapper around [RefreshIndicator] so every pull-to-refresh list in
/// the app shares the same brand color and gives a light haptic tap when
/// the refresh actually triggers, instead of each screen re-declaring
/// `RefreshIndicator(onRefresh: ...)` with default styling.
class AppRefreshIndicator extends StatelessWidget {
  const AppRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  Future<void> _handleRefresh() async {
    HapticFeedback.mediumImpact();
    await onRefresh();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: AppColors.primary,
      backgroundColor: Theme.of(context).cardColor,
      strokeWidth: 2.5,
      child: child,
    );
  }
}
