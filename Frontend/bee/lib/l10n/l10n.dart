import 'dart:ui';

import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences key holding the UI language ("ru" or "en") resolved at app start.
const String uiLanguagePrefKey = 'uiLanguage';

/// "ru" if the [locale] language is Russian, "en" otherwise.
String resolveUiLanguage(Locale locale) => locale.languageCode == 'ru' ? 'ru' : 'en';

/// Localizations for code without a BuildContext (blocs, services) in the main isolate,
/// resolved from the platform locale.
AppLocalizations get l10n => lookupAppLocalizations(Locale(resolveUiLanguage(PlatformDispatcher.instance.locale)));

/// Saves the UI language resolved from the platform locale so that background isolates,
/// where the platform locale may be unavailable, can use it. Call once at app start.
Future<void> saveUiLanguage() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(uiLanguagePrefKey, resolveUiLanguage(PlatformDispatcher.instance.locale));
}

/// Localizations for background isolates: uses the language saved by [saveUiLanguage],
/// falling back to the platform locale rule if it is absent.
Future<AppLocalizations> loadSavedL10n() async {
  final prefs = await SharedPreferences.getInstance();
  final language = prefs.getString(uiLanguagePrefKey) ?? resolveUiLanguage(PlatformDispatcher.instance.locale);
  return lookupAppLocalizations(Locale(language));
}
