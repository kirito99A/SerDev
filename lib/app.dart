import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/gen/app_localizations.dart';
import 'core/providers/global_loader_provider.dart';
import 'core/providers/locale_provider.dart';
import 'core/providers/theme_mode_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_custom_loader.dart';

class SyrianDevsApp extends ConsumerWidget {
  const SyrianDevsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeControllerProvider);
    final themeMode = ref.watch(themeModeControllerProvider);

    return MaterialApp.router(
      title: 'SyrianDevs',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light(locale.languageCode),
      darkTheme: AppTheme.dark(locale.languageCode),
      themeMode: themeMode,
      // Renders `AppCustomLoader.overlay` above the routed page whenever
      // `globalLoaderProvider` is showing — a single app-wide loader any
      // screen can trigger (e.g. during a language switch) without each
      // one wiring its own overlay/scrim.
      builder: (context, child) => Consumer(
        builder: (context, ref, _) {
          final loaderMessage = ref.watch(globalLoaderProvider);
          return Stack(
            children: [
              ?child,
              if (loaderMessage != null)
                AppCustomLoader.overlay(
                  message: loaderMessage.isEmpty ? null : loaderMessage,
                ),
            ],
          );
        },
      ),
    );
  }
}
