import 'package:intl/intl.dart';

final _formats = <(String, String), DateFormat>{};

/// Returns a cached [DateFormat] for [pattern] and [locale].
DateFormat cachedDateFormat(String pattern, String locale) =>
    _formats.putIfAbsent((pattern, locale), () => DateFormat(pattern, locale));
