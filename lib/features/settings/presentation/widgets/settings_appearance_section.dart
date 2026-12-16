import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/config/setting_appearance_pickers.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/core/di/settings_revision.dart';
import 'package:rain/core/theme/color_palette.dart';
import 'package:rain/features/settings/presentation/widgets/selection_dialog.dart';
import 'package:rain/features/settings/presentation/widgets/settings_section.dart';
import 'package:rain/features/settings/presentation/widgets/settings_section_state.dart';
import 'package:rain/features/settings/presentation/widgets/settings_switch_tile.dart';
import 'package:rain/features/settings/presentation/widgets/settings_tile.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/domain/entities/app_settings.dart';

/// Theme, palette, font, and icon appearance settings.
class SettingsAppearanceSection extends ConsumerStatefulWidget {
  const SettingsAppearanceSection({super.key});

  @override
  ConsumerState<SettingsAppearanceSection> createState() =>
      _SettingsAppearanceSectionState();
}

class _SettingsAppearanceSectionState
    extends SettingsSectionConsumerState<SettingsAppearanceSection> {
  @override
  Widget build(BuildContext context) {
    ref.watch(settingsRevisionProvider);
    ref.watch(themeModeProvider);
    final settings = ref.watch(
      settingsProvider.select(
        (s) => (
          theme: s.theme,
          amoledTheme: s.amoledTheme,
          materialColor: s.materialColor,
          colorPalette: s.colorPalette,
          appFont: s.appFont,
          weatherIconTheme: s.weatherIconTheme,
          largeElement: s.largeElement,
          hideWeatherCharts: s.hideWeatherCharts,
        ),
      ),
    );
    // Catalog helpers still take [AppSettings]; read full snapshot on demand.
    AppSettings fullSettings() => ref.read(settingsProvider);

    return SettingsSection(
      title: 'appearance',
      icon: IconsaxPlusBold.brush_1,
      children: [
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.moon),
          title: 'theme',
          value: themePreferenceLabel(settings.theme),
          onTap: () => _showThemeDialog(context),
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.mobile),
          title: 'amoledTheme',
          value: settings.amoledTheme,
          onChanged: (value) async {
            await ref.read(themeModeProvider.notifier).saveOledTheme(value);
          },
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.colorfilter),
          title: 'materialColor',
          value: settings.materialColor,
          onChanged: (value) async {
            await ref.read(themeModeProvider.notifier).saveMaterialTheme(value);
          },
        ),
        if (!settings.materialColor)
          _buildColorPaletteTile(context, fullSettings()),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.additem),
          title: 'largeElement',
          value: settings.largeElement,
          onChanged: (value) async {
            await actions.saveSettings(
              mutate: (s) => s.copyWith(largeElement: value),
            );
          },
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.chart_1),
          title: 'hideWeatherCharts',
          value: settings.hideWeatherCharts,
          onChanged: (value) async {
            await actions.saveSettings(
              mutate: (s) => s.copyWith(hideWeatherCharts: value),
            );
          },
        ),
        for (final def in settingAppearanceCatalogPickers)
          if (def.titleKey != 'colorPalette')
            _buildCatalogTile(fullSettings(), def),
      ],
    );
  }

  SettingsTile _buildColorPaletteTile(
    BuildContext context,
    AppSettings settings,
  ) {
    final paletteId = AppColorPalette.resolve(settings.colorPalette);
    return SettingsTile(
      leading: AppColorPalette.previewLeading(paletteId),
      title: 'colorPalette',
      value: AppColorPalette.label(paletteId),
      onTap: () => _showCatalogDialog(
        context,
        settingAppearanceCatalogPickers.first,
        settings,
      ),
    );
  }

  SettingsTile _buildCatalogTile(
    AppSettings settings,
    SettingAppearancePickerDefinition def,
  ) {
    return SettingsTile(
      leading: Icon(def.icon),
      title: def.titleKey,
      value: def.itemBuilder(def.read(settings)),
      onTap: () => _showCatalogDialog(context, def, settings),
    );
  }

  void _showThemeDialog(BuildContext context) {
    final settings = ref.read(settingsProvider);
    showSelectionDialog<String>(
      context: context,
      title: 'theme'.tr,
      icon: IconsaxPlusBold.moon,
      items: const ['system', 'dark', 'light'],
      currentValue: settings.theme ?? 'system',
      itemBuilder: (theme) => theme.tr,
      onSelected: (value) =>
          ref.read(themeModeProvider.notifier).saveTheme(value),
    );
  }

  void _showCatalogDialog(
    BuildContext context,
    SettingAppearancePickerDefinition def,
    AppSettings settings,
  ) {
    showSelectionDialog<String>(
      context: context,
      title: def.titleKey.tr,
      icon: def.icon,
      items: def.items,
      currentValue: def.read(settings),
      itemBuilder: def.itemBuilder,
      leadingBuilder: def.leadingBuilder,
      enableSearch: def.enableSearch,
      onSelected: (value) async {
        await actions.saveSettings(
          mutate: (s) => def.write(s, value),
          afterSave: _afterSaveForPicker(def),
          backgroundAfterSave: def.syncNotificationContent,
        );
      },
    );
  }

  Future<void> Function()? _afterSaveForPicker(
    SettingAppearancePickerDefinition def,
  ) {
    if (def.syncNotificationContent && def.refreshWidgets) {
      return actions.syncWidgetsAndNotificationContent;
    }
    if (def.syncNotificationContent) {
      return actions.weather.rebuildNotificationContentFromCache;
    }
    if (def.refreshWidgets) {
      return actions.refreshWidgets;
    }
    return null;
  }
}
