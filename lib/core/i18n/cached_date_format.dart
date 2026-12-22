import 'package:intl/intl.dart';

final _formats = <(String, String), DateFormat>{};

DateFormat cachedDateFormat(String pattern, String locale) =>
    _formats.putIfAbsent((pattern, locale), () => DateFormat(pattern, locale));
