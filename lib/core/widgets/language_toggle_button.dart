import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/gen/app_localizations.dart';
import '../providers/locale_provider.dart';

/// Small pill button that flips between ar/en — used on the pre-auth
/// screens where there's no settings page yet to change language from.
class LanguageToggleButton extends ConsumerWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return TextButton.icon(
      onPressed: () => ref.read(localeControllerProvider.notifier).toggle(),
      icon: const Icon(Icons.language, size: 18),
      label: Text(l10n.languageSwitch),
    );
  }
}
