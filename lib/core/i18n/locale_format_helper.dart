import 'package:intl/date_symbol_data_local.dart';
import 'package:rain/core/i18n/cached_date_format.dart';
import 'package:rain/core/utils/string_utils.dart';

/// Capitalizes the first letter because intl lowercases weekdays in some locales.
class LocaleFormatHelper {
  LocaleFormatHelper._();

  /// Required in background isolates where MaterialApp localizations are not initialized.
  static Future<void> ensureDateFormatting(String languageCode) async {
    await initializeDateFormatting(languageCode);
  }

  static String _format(DateTime date, String languageCode, String pattern) =>
      capitalizeFirst(cachedDateFormat(pattern, languageCode).format(date));

  static String weekdayName(DateTime date, String languageCode) =>
      _format(date, languageCode, 'EEEE');

  static String weekdayAbbrev(DateTime date, String languageCode) =>
      _format(date, languageCode, 'E');

  static String fullDateWithWeekday(DateTime date, String languageCode) =>
      _format(date, languageCode, 'MMMMEEEEd');

  static String calendarDate(DateTime date, String languageCode) =>
      _format(date, languageCode, 'yMMMEd');
}
