import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../network/api_failure.dart';
import '../theme/app_colors.dart';
import 'app_button.dart';

/// Full-bleed error state with a retry action — used whenever an
/// [ApiFailure] needs to be shown instead of the screen's content.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.failure, this.onRetry});

  final ApiFailure failure;
  final VoidCallback? onRetry;

  String _message(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (failure.kind) {
      ApiFailureKind.network => l10n.commonNoInternet,
      ApiFailureKind.unauthorized => l10n.errorUnauthorized,
      ApiFailureKind.forbidden => l10n.errorForbidden,
      ApiFailureKind.methodNotAllowed => l10n.errorServer,
      ApiFailureKind.notFound => l10n.errorNotFound,
      ApiFailureKind.validation => failure.detail ?? l10n.errorValidation,
      ApiFailureKind.tooManyRequests => l10n.errorTooManyRequests,
      ApiFailureKind.server => l10n.errorServer,
      ApiFailureKind.unknown => failure.detail ?? l10n.commonSomethingWentWrong,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              _message(context),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              AppButton(
                label: l10n.commonRetry,
                onPressed: onRetry,
                expand: false,
                variant: AppButtonVariant.outlined,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A softly illustrated empty state — a tinted, layered badge behind the
/// icon rather than a bare gray glyph, with an optional subtitle for a bit
/// of guidance instead of just naming the absence.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.subtitle,
  });

  final String message;
  final IconData icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 104,
              height: 104,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(alpha: 0.06),
                    ),
                  ),
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(alpha: 0.1),
                    ),
                  ),
                  Icon(icon, size: 34, color: AppColors.primary),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.commonConfirm),
        ),
      ],
    ),
  );
  return result ?? false;
}
