import 'package:intl/date_symbol_data_local.dart';
import 'package:rain/core/i18n/cached_date_format.dart';
import 'package:rain/core/utils/string_utils.dart';

/// Locale-aware date labels for cards, headers, and forecast rows.
///
/// intl returns lowercase weekdays in some locales (e.g. Russian); every
/// formatter here capitalizes the first letter for consistent UI labels.
class LocaleFormatHelper {
  LocaleFormatHelper._();

  /// Loads intl date symbols for [languageCode].
  ///
  /// Required in background isolates (Workmanager) where Flutter's
  /// [MaterialApp] localizations are not initialized.
  static Future<void> ensureDateFormatting(String languageCode) async {
    await initializeDateFormatting(languageCode);
  }

  static String _format(DateTime date, String languageCode, String pattern) =>
      capitalizeFirst(cachedDateFormat(pattern, languageCode).format(date));

  /// Full weekday name (`EEEE`), e.g. Monday / Понедельник.
  static String weekdayName(DateTime date, String languageCode) =>
      _format(date, languageCode, 'EEEE');

  /// Short weekday (`E`), e.g. Mon / пн.
  static String weekdayAbbrev(DateTime date, String languageCode) =>
      _format(date, languageCode, 'E');

  /// Long date with weekday (`MMMMEEEEd`) for daily list rows and detail headers.
  static String fullDateWithWeekday(DateTime date, String languageCode) =>
      _format(date, languageCode, 'MMMMEEEEd');

  /// Calendar date with weekday (`yMMMEd`).
  static String calendarDate(DateTime date, String languageCode) =>
      _format(date, languageCode, 'yMMMEd');
}
