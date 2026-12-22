import 'package:rain/core/i18n/locale_format_helper.dart';

/// ISO weekdays used for notification scheduling (Monday = 1 … Sunday = 7).
const notificationIsoWeekdays = [1, 2, 3, 4, 5, 6, 7];

/// Monday is bit 0 through Sunday as bit 6.
bool _isWeekdayBitSet(int weekday, int mask) =>
    (mask & (1 << (weekday - 1))) != 0;

/// Reference Monday for stable weekday labels (2024-01-01).
final _referenceMonday = DateTime(2024, 1, 1);

DateTime notificationWeekdayDate(int weekday) =>
    _referenceMonday.add(Duration(days: weekday - DateTime.monday));

String notificationWeekdayLabel(
  int weekday,
  String languageCode, {
  bool abbrev = false,
}) {
  final date = notificationWeekdayDate(weekday);
  return abbrev
      ? LocaleFormatHelper.weekdayAbbrev(date, languageCode)
      : LocaleFormatHelper.weekdayName(date, languageCode);
}

/// `null` enables every day; `0` enables none.
Set<int> notificationWeekdaysFromMask(int? mask) {
  if (mask == null) return notificationIsoWeekdays.toSet();
  if (mask == 0) return {};
  return {
    for (final weekday in notificationIsoWeekdays)
      if (_isWeekdayBitSet(weekday, mask)) weekday,
  };
}

/// Returns `null` when every day is selected.
int? notificationWeekdaysMaskFromSet(Set<int> weekdays) {
  if (weekdays.length >= notificationIsoWeekdays.length) return null;
  if (weekdays.isEmpty) return 0;
  var mask = 0;
  for (final weekday in weekdays) {
    mask |= 1 << (weekday - 1);
  }
  return mask;
}

bool isNotificationWeekdayEnabled(int weekday, int? mask) {
  if (mask == null) return true;
  if (mask == 0) return false;
  if (weekday < DateTime.monday || weekday > DateTime.sunday) return false;
  return _isWeekdayBitSet(weekday, mask);
}

String? formatConsecutiveNotificationWeekdayRange(
  List<int> weekdays,
  String languageCode,
) {
  if (weekdays.length < 2) return null;
  for (var i = 1; i < weekdays.length; i++) {
    if (weekdays[i] != weekdays[i - 1] + 1) return null;
  }
  final start = notificationWeekdayLabel(
    weekdays.first,
    languageCode,
    abbrev: true,
  );
  final end = notificationWeekdayLabel(
    weekdays.last,
    languageCode,
    abbrev: true,
  );
  return '$start–$end';
}
