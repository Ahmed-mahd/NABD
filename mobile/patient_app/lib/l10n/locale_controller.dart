import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';

/// Holds the app's current language. Starts in Arabic (NABD is Arabic-first).
///
/// Not saved yet: the choice resets on restart. Persisting it comes with
/// the local-storage step.
class LocaleController extends Notifier<Locale> {
  @override
  Locale build() => const Locale('ar');

  /// Switches to [locale] if the app has translations for it.
  void setLocale(Locale locale) {
    if (AppLocalizations.supportedLocales.contains(locale)) {
      state = locale;
    }
  }

  /// Flips between Arabic and English.
  void toggle() {
    setLocale(state.languageCode == 'ar' ? const Locale('en') : const Locale('ar'));
  }
}

final localeControllerProvider =
    NotifierProvider<LocaleController, Locale>(LocaleController.new);