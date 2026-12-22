import 'package:rain/i18n/strings.g.dart';

export 'strings.g.dart';

final _hasUppercase = RegExp(r'[A-Z]');
final _uppercaseLetter = RegExp(r'[A-Z]');
final _leadingUnderscore = RegExp(r'^_');
final _slangKeyCache = <String, String>{};

String trDynamic(String key) {
  final slangKey = _toSlangKey(key);
  final translations = LocaleSettings.instance.currentTranslations;
  final value = translations[slangKey] ?? translations[key];
  return value?.toString() ?? key;
}

extension Tr on String {
  String get tr => trDynamic(this);
}

const _specialKeys = <String, String>{
  '12': 'k_12',
  '24': 'k_24',
  'W/m2': 'w_m2',
  'm/s': 'm_s',
};

/// Accepts legacy camelCase keys and existing snake_case slang keys.
String _toSlangKey(String key) {
  final cached = _slangKeyCache[key];
  if (cached != null) return cached;
  final special = _specialKeys[key];
  if (special != null) return _slangKeyCache[key] = special;
  if (key.contains('_') || !_hasUppercase.hasMatch(key)) {
    return _slangKeyCache[key] = key;
  }
  final normalized = key
      .replaceAllMapped(
        _uppercaseLetter,
        (match) => '_${match.group(0)!.toLowerCase()}',
      )
      .replaceFirst(_leadingUnderscore, '');
  return _slangKeyCache[key] = normalized;
}
