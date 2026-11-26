import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum AppButtonVariant { primary, secondary, outlined, ghost, delete }

/// Button variants ported from SNS.Web's `_buttons.css`
/// (`.btn-primary`, `.btn-secondary`, `.btn-outlined`, `.btn-ghost`,
/// `.btn-delete`).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    final disabled = onPressed == null || isLoading;

    final (Color bg, Color fg, Color? borderColor) = switch (variant) {
      AppButtonVariant.primary => (AppColors.primary, scheme.textInverse, null),
      AppButtonVariant.secondary => (
        scheme.bgSecondary,
        scheme.textPrimary,
        scheme.border,
      ),
      AppButtonVariant.outlined => (
        Colors.transparent,
        AppColors.primary,
        AppColors.primary,
      ),
      AppButtonVariant.ghost => (
        Colors.transparent,
        scheme.textSecondary,
        null,
      ),
      AppButtonVariant.delete => (AppColors.error, scheme.textInverse, null),
    };

    final child = isLoading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: AppSpacing.s2),
              ],
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: fg,
                  fontSize: 15,
                ),
              ),
            ],
          );

    final button = ElevatedButton(
      onPressed: disabled ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        disabledBackgroundColor: bg.withValues(alpha: 0.5),
        elevation: 0,
        // `Size.fromHeight` is `Size(double.infinity, height)` — fine when
        // `expand` wraps this in a width-bounding `SizedBox`, but with
        // `expand: false` (e.g. as a `ListTile.trailing`) nothing bounds
        // that infinite width demand, which silently broke layout for any
        // ancestor expecting a bounded-width child. A finite minimum width
        // keeps the same look without that unbounded demand.
        minimumSize: expand
            ? const Size.fromHeight(48)
            : const Size(64, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: borderColor != null
              ? BorderSide(color: borderColor)
              : BorderSide.none,
        ),
      ),
      child: child,
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
