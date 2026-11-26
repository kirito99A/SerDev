import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const supportedLocales = [Locale('ar'), Locale('en')];
const _prefsKey = 'app_locale';

final localeControllerProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    Future.microtask(_restore);
    // Arabic is this app's own default, independent of the device's system
    // locale — it only changes once the user explicitly picks a language
    // via the toggle (persisted below and re-applied by `_restore`).
    return const Locale('ar');
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKey);
    if (saved != null && supportedLocales.any((l) => l.languageCode == saved)) {
      state = Locale(saved);
    }
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, locale.languageCode);
  }

  Future<void> toggle() => setLocale(
    state.languageCode == 'ar' ? const Locale('en') : const Locale('ar'),
  );
}
