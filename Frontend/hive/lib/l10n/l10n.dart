import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:bit_hive/l10n/app_localizations.dart';

/// Resolves the application locale from the system locale:
/// language code "ru" -> Russian, otherwise English.
///
/// If [systemLocale] is null, the current system locale is used.
Locale resolveAppLocale([Locale? systemLocale]) {
  final languageCode = (systemLocale ?? PlatformDispatcher.instance.locale).languageCode;
  return languageCode == 'ru' ? const Locale('ru') : const Locale('en');
}

/// Localizations for strings created outside widgets (blocs, services),
/// where no BuildContext is available. Resolved from the system locale.
AppLocalizations get l10n => lookupAppLocalizations(resolveAppLocale());
