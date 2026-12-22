import 'package:material_ui/material_ui.dart';
import 'package:rain/i18n/strings.g.dart';
import 'package:rain/core/i18n/locale_format_helper.dart';

AppLocale appLocaleFromLanguageCode(String? language) {
  if (language == null || language.isEmpty) return AppLocale.enUs;
  return AppLocaleUtils.parse(language.replaceAll('_', '-'));
}

AppLocale appLocaleFromFlutterLocale(Locale locale) {
  final country = locale.countryCode;
  if (country != null && country.isNotEmpty) {
    return AppLocaleUtils.parse('${locale.languageCode}-$country');
  }
  return AppLocaleUtils.parse(locale.languageCode);
}

/// Background isolates fall back to English date symbols when formatting fails.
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
