import 'package:rain/core/utils/string_utils.dart';
import 'package:rain/i18n/tr.dart';

class SettingsCatalog {
  SettingsCatalog._();

  static String resolve(String? id, List<String> choices, String defaultId) {
    return id != null && choices.contains(id) ? id : defaultId;
  }

  static String labelKey(String prefix, String id) =>
      '$prefix${capitalizeFirst(id)}';

  static String label(
    String id,
    List<String> choices,
    String defaultId,
    String prefix,
  ) => labelKey(prefix, resolve(id, choices, defaultId)).tr;
}
