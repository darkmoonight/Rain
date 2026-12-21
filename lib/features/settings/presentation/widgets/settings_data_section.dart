import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/config/setting_enum_pickers.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/features/settings/presentation/widgets/selection_dialog.dart';
import 'package:rain/features/settings/presentation/widgets/settings_section.dart';
import 'package:rain/features/settings/presentation/widgets/settings_section_state.dart';
import 'package:rain/features/settings/presentation/widgets/settings_switch_tile.dart';
import 'package:rain/features/settings/presentation/widgets/settings_tile.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/domain/entities/app_settings.dart';

/// Units, formats, and display data settings.
class SettingsDataSection extends ConsumerStatefulWidget {
  const SettingsDataSection({super.key});

  @override
  ConsumerState<SettingsDataSection> createState() =>
      _SettingsDataSectionState();
}

class _SettingsDataSectionState
    extends SettingsSectionConsumerState<SettingsDataSection> {
  @override
  Widget build(BuildContext context) {
    final roundDegree = ref.watch(
      settingsProvider.select((s) => s.roundDegree),
    );
    final units = ref.watch(
      settingsProvider.select(
        (s) => (
          degrees: s.degrees,
          measurements: s.measurements,
          wind: s.wind,
          pressure: s.pressure,
          timeformat: s.timeformat,
          aqiStandard: s.aqiStandard,
        ),
      ),
    );
    String pickerValue(String titleKey) => switch (titleKey) {
      'degrees' => units.degrees,
      'measurements' => units.measurements,
      'wind' => units.wind,
      'pressure' => units.pressure,
      'aqiStandard' => units.aqiStandard,
      'timeformat' => units.timeformat,
      _ => '',
    };

    return SettingsSection(
      title: 'data',
      icon: IconsaxPlusBold.d_square,
      children: [
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.cloud_notif),
          title: 'roundDegree',
          value: roundDegree,
          onChanged: (value) async {
            await actions.saveSettings(
              mutate: (s) => s.copyWith(roundDegree: value),
              afterSave: actions.syncWidgetsAndNotificationContent,
              backgroundAfterSave: true,
            );
          },
        ),
        for (final def in settingDataEnumPickers)
          SettingsTile(
            leading: Icon(def.icon),
            title: def.titleKey,
            value: pickerValue(def.titleKey).tr,
            onTap: () =>
                _showDataEnumPicker(context, ref.read(settingsProvider), def),
          ),
      ],
    );
  }

  /// Shows an enum picker and runs widget/notification side-effects per [def] flags.
  void _showDataEnumPicker(
    BuildContext context,
    AppSettings settings,
    SettingEnumPickerDefinition def,
  ) {
    showSelectionDialog<String>(
      context: context,
      title: def.titleKey.tr,
      icon: def.icon,
      items: def.items,
      currentValue: def.read(settings),
      itemBuilder: (value) => value.tr,
      onSelected: (value) async {
        await actions.saveSettings(
          mutate: (s) => def.write(s, value),
          afterSave: actions.afterSaveForEnumPicker(def),
          backgroundAfterSave: actions.backgroundAfterSaveForEnumPicker(def),
        );
      },
    );
  }
}
