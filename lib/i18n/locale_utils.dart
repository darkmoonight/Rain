import 'package:material_ui/material_ui.dart';
import 'package:rain/i18n/strings.g.dart';
import 'package:rain/core/i18n/locale_format_helper.dart';

/// Parses a stored language code (e.g. `en_US`) into an [AppLocale].
AppLocale appLocaleFromLanguageCode(String? language) {
  if (language == null || language.isEmpty) return AppLocale.enUs;
  return AppLocaleUtils.parse(language.replaceAll('_', '-'));
}

/// Converts a Flutter [Locale] into the closest supported [AppLocale].
AppLocale appLocaleFromFlutterLocale(Locale locale) {
  final country = locale.countryCode;
  if (country != null && country.isNotEmpty) {
    return AppLocaleUtils.parse('${locale.languageCode}-$country');
  }
  return AppLocaleUtils.parse(locale.languageCode);
}

/// Applies slang locale and loads intl date symbols.
///
/// Background isolates have no [MaterialApp] localizations; [onFormattingError]
/// is called before falling back to English date symbols.
Future<void> applyAppLocale(
  AppLocale appLocale, {
  void Function(Object error, StackTrace stackTrace)? onFormattingError,
}) async {
  await LocaleSettings.setLocale(appLocale);
  final languageCode = appLocale.flutterLocale.languageCode;
  try {
    await LocaleFormatHelper.ensureDateFormatting(languageCode);
  } catch (e, st) {
    onFormattingError?.call(e, st);
    await LocaleFormatHelper.ensureDateFormatting('en');
  }
}
