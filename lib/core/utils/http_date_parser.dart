import 'package:rain/core/i18n/cached_date_format.dart';

/// Parses RFC 1123 dates as UTC.
DateTime? parseHttpDate(String? value) {
  if (value == null || value.isEmpty) return null;
  final cleaned = value.trim();
  if (!cleaned.endsWith(' GMT')) return DateTime.tryParse(cleaned)?.toUtc();
  try {
    return cachedDateFormat(
      'EEE, dd MMM yyyy HH:mm:ss',
      'en_US',
    ).parseUtc(cleaned.substring(0, cleaned.length - 4));
  } catch (_) {
    return null;
  }
}

/// Server minus device, in seconds.
int clockSkewSeconds(DateTime serverUtc) =>
    serverUtc.difference(DateTime.now().toUtc()).inSeconds;
