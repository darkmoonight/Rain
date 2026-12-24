import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:home_widget/home_widget.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/config/widget_color_sections.dart';
import 'package:rain/core/config/widget_font.dart';
import 'package:rain/core/config/widget_registry.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/features/cities/application/cities_notifier.dart';
import 'package:rain/core/services/background_platform_service.dart';
import 'package:rain/core/services/background_refresh_log.dart';
import 'package:rain/core/utils/color_converter.dart';
import 'package:rain/core/utils/location_label.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/utils/show_snack_bar.dart';
import 'package:rain/features/settings/presentation/widgets/selection_dialog.dart';
import 'package:rain/features/settings/presentation/widgets/settings_secondary_app_bar.dart';
import 'package:rain/features/settings/presentation/widgets/settings_section.dart';
import 'package:rain/features/settings/presentation/widgets/settings_tile.dart';
import 'package:rain/features/settings/presentation/widgets/widget_color_picker_dialog.dart';
import 'package:rain/features/settings/presentation/widgets/widget_color_picker_ui.dart';
import 'package:rain/i18n/tr.dart';

class WidgetSettingsPage extends ConsumerStatefulWidget {
  const WidgetSettingsPage({super.key});

  @override
  ConsumerState<WidgetSettingsPage> createState() => _WidgetSettingsPageState();
}

class _WidgetSettingsPageState extends ConsumerState<WidgetSettingsPage> {
  WidgetSettingsService get _service => ref.read(widgetSettingsServiceProvider);

  DateTime? _backgroundRefreshAt;
  String? _backgroundRefreshError;
  bool _backgroundRefreshLoaded = false;
  @override
  void initState() {
    super.initState();
    _loadBackgroundRefresh();
  }

  Future<void> _loadBackgroundRefresh() async {
    final at = await readLastBackgroundRefreshAt();
    final error = await readLastBackgroundRefreshError();
    if (!mounted) return;
    setState(() {
      _backgroundRefreshAt = at;
      _backgroundRefreshError = error;
      _backgroundRefreshLoaded = true;
    });
  }

  String _formatBackgroundRefreshAt(DateTime at) =>
      DateFormat.yMd().add_Hm().format(at.toLocal());

  List<SettingsTile> _backgroundRefreshTiles() {
    if (!_backgroundRefreshLoaded) return const [];

    return [
      SettingsTile(
        leading: const Icon(IconsaxPlusLinear.clock_1),
        title: 'lastBackgroundRefresh',
        subtitle: _backgroundRefreshAt == null
            ? 'lastBackgroundRefreshNever'
            : _formatBackgroundRefreshAt(_backgroundRefreshAt!),
      ),
      if (_backgroundRefreshError != null &&
          _backgroundRefreshError!.isNotEmpty)
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.warning_2),
          title: 'backgroundRefreshError',
          subtitle: _backgroundRefreshError!,
        ),
    ];
  }

  Future<void> _runWidgetAction(
    Future<bool> Function() action, {
    required String successKey,
    String failureKey = 'error_occurred',
    bool showSuccess = true,
  }) async {
    final ok = await action();
    if (!mounted) return;
    if (ok && showSuccess) {
      showSnackBar(successKey.tr, isInfo: true);
    } else if (!ok) {
      showSnackBar(failureKey.tr, isError: true);
    }
  }

  Future<void> _requestPinWidget(WidgetDefinition widget) async {
    if (!Platform.isAndroid) return;

    final supported = await HomeWidget.isRequestPinWidgetSupported() ?? false;
    if (!supported || !mounted) return;

    await _pickWidgetCity();
    if (!mounted) return;

    await HomeWidget.requestPinWidget(
      name: widget.androidName,
      androidName: widget.androidName,
      qualifiedAndroidName: widget.qualifiedAndroidName,
    );
    await _service.refreshWidgets();
  }

  String _widgetCitySubtitle() {
    final placeId = ref.watch(settingsProvider.select((s) => s.widgetPlaceId));
    if (placeId == null) return 'widgetCityMain'.tr;
    final card = ref.watch(
      citiesNotifierProvider.select((s) => s.cardById(placeId)),
    );
    if (card == null) return 'widgetCityMain'.tr;
    return formatLocationLabel(card.city, card.district);
  }

  String _widgetFontSubtitle() =>
      WidgetFont.label(ref.watch(settingsProvider.select((s) => s.widgetFont)));

  Future<void> _pickWidgetFont() async {
    final current = WidgetFont.resolve(ref.read(settingsProvider).widgetFont);
    await showSelectionDialog<String>(
      context: context,
      title: 'widgetFont'.tr,
      icon: IconsaxPlusLinear.text,
      items: WidgetFont.choices,
      currentValue: current,
      itemBuilder: WidgetFont.label,
      onSelected: (id) => _runWidgetAction(
        () => _service.updateFont(id),
        successKey: 'widgetFont',
        showSuccess: false,
      ),
    );
  }

  Future<void> _pickWidgetCity() async {
    final cities = ref.read(citiesNotifierProvider).cards;
    final current = ref.read(settingsProvider).widgetPlaceId;
    final items = <int?>[
      null,
      for (final card in cities)
        if (card.id != null) card.id,
    ];

    await showSelectionDialog<int?>(
      context: context,
      title: 'widgetCity'.tr,
      icon: IconsaxPlusLinear.location,
      items: items,
      currentValue: current,
      itemBuilder: (id) {
        if (id == null) return 'widgetCityMain'.tr;
        final card = cities.where((c) => c.id == id).firstOrNull;
        if (card == null) return 'widgetCityMain'.tr;
        return formatLocationLabel(card.city, card.district);
      },
      onSelected: (id) => _runWidgetAction(
        () => _service.updateWidgetPlaceId(id),
        successKey: 'widgetCity',
        showSuccess: false,
      ),
    );
  }

  Color _resolvedColor(String hex, Color fallback) =>
      hex.isEmpty ? fallback : HexColor.fromHex(hex);

  SettingsTile _colorTile({
    required IconData leading,
    required String titleKey,
    required String colorHex,
    required Color previewFallback,
    required Future<void> Function(String) onSave,
    required Future<void> Function() onReset,
    bool allowTransparent = false,
  }) {
    final color = Theme.of(context).colorScheme.onSurface;
    return SettingsTile(
      leading: Icon(leading),
      title: titleKey,
      titleColor: color,
      iconColor: color,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          WidgetColorListSwatch(
            color: _resolvedColor(colorHex, previewFallback),
          ),
          const SizedBox(width: 8),
          Icon(
            IconsaxPlusLinear.arrow_right_3,
            size: 20,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
      onTap: () => showWidgetColorPicker(
        context: context,
        titleKey: titleKey,
        initialColor: _resolvedColor(colorHex, previewFallback),
        onSave: onSave,
        onReset: onReset,
        allowTransparent: allowTransparent,
      ),
    );
  }

  Widget _buildColorSection(WidgetColorSectionDefinition definition) {
    final settings = ref.watch(appSettingsProvider);

    return SettingsSection(
      title: definition.sectionTitleKey,
      icon: definition.sectionIcon,
      children: [
        _colorTile(
          leading: IconsaxPlusLinear.bucket_square,
          titleKey: definition.backgroundTitleKey,
          colorHex: definition.backgroundHex(settings),
          previewFallback: definition.previewBackground,
          onSave: definition.saveBackground(_service),
          onReset: () => definition.resetBackground(_service)(),
          allowTransparent: true,
        ),
        _colorTile(
          leading: IconsaxPlusLinear.text_block,
          titleKey: definition.textTitleKey,
          colorHex: definition.textHex(settings),
          previewFallback: definition.previewText,
          onSave: definition.saveText(_service),
          onReset: () => definition.resetText(_service)(),
        ),
      ],
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) =>
      SettingsSecondaryAppBar(title: 'widget'.tr);

  @override
  Widget build(BuildContext context) {
    final inset = ResponsiveUtils.isMobile(context)
        ? AppConstants.spacingL
        : ResponsiveUtils.getResponsivePadding(context);
    final opacity = ref
        .watch(settingsProvider.select((s) => s.widgetBackgroundOpacity))
        .toDouble();
    final padding = ref
        .watch(settingsProvider.select((s) => s.widgetPadding))
        .toDouble();
    final appearanceColor = Theme.of(context).colorScheme.onSurface;
    return Scaffold(
      appBar: _buildAppBar(context),
      body: ResponsiveCenter(
        maxWidth: ResponsiveUtils.getFormMaxWidth(context),
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: inset,
            vertical: AppConstants.spacingM,
          ),
          child: Column(
            children: [
              SettingsSection(
                title: 'data',
                icon: IconsaxPlusBold.location,
                children: [
                  SettingsTile(
                    leading: const Icon(IconsaxPlusLinear.location),
                    title: 'widgetCity',
                    subtitleText: _widgetCitySubtitle(),
                    onTap: _pickWidgetCity,
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spacingL),
              SettingsSection(
                title: 'widgetAdd',
                icon: IconsaxPlusBold.add_square,
                children: [
                  for (final widget in rainWidgetRegistry)
                    SettingsTile(
                      leading: const Icon(IconsaxPlusLinear.add_square),
                      title: widget.labelKey.tr,
                      onTap: () => _requestPinWidget(widget),
                    ),
                ],
              ),
              const SizedBox(height: AppConstants.spacingL),
              SettingsSection(
                title: 'widgetUpdates',
                icon: IconsaxPlusBold.refresh,
                children: [
                  SettingsTile(
                    leading: const Icon(IconsaxPlusLinear.refresh),
                    title: 'reloadWidget',
                    onTap: () => _runWidgetAction(
                      _service.refreshWidgets,
                      successKey: 'reloadWidgetSuccess',
                      failureKey: 'reloadWidgetFailed',
                    ),
                  ),
                  SettingsTile(
                    leading: const Icon(IconsaxPlusLinear.battery_full),
                    title: 'widgetBattery',
                    subtitle: 'widgetBatteryHint',
                    onTap: () => _runWidgetAction(
                      openBatterySettings,
                      successKey: 'widgetBattery',
                      showSuccess: false,
                    ),
                  ),
                  ..._backgroundRefreshTiles(),
                ],
              ),
              const SizedBox(height: AppConstants.spacingL),
              SettingsSection(
                title: 'appearance',
                icon: IconsaxPlusBold.setting_3,
                children: [
                  SettingsTile(
                    leading: const Icon(IconsaxPlusLinear.text),
                    title: 'widgetFont',
                    subtitleText: _widgetFontSubtitle(),
                    titleColor: appearanceColor,
                    iconColor: appearanceColor,
                    onTap: _pickWidgetFont,
                  ),
                  _WidgetSliderTile(
                    icon: IconsaxPlusLinear.blend,
                    titleKey: 'widgetBackgroundOpacity',
                    value: opacity,
                    min: 0,
                    max: AppConstants.widgetOpacityMax.toDouble(),
                    divisions: 20,
                    valueLabel: (value) => '${value.round()}%',
                    onChangeEnd: (value) => _runWidgetAction(
                      () => _service.updateBackgroundOpacity(value.round()),
                      successKey: 'widgetBackgroundOpacity',
                      showSuccess: false,
                    ),
                  ),
                  _WidgetSliderTile(
                    icon: IconsaxPlusLinear.maximize_3,
                    titleKey: 'widgetPadding',
                    value: padding,
                    min: 0,
                    max: AppConstants.widgetPaddingMax.toDouble(),
                    divisions: AppConstants.widgetPaddingMax,
                    valueLabel: (value) => '${value.round()}',
                    onChangeEnd: (value) => _runWidgetAction(
                      () => _service.updatePadding(value.round()),
                      successKey: 'widgetPadding',
                      showSuccess: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spacingL),
              for (final definition
                  in WidgetColorSectionDefinition.sections) ...[
                _buildColorSection(definition),
                const SizedBox(height: AppConstants.spacingL),
              ],
              SettingsSection(
                title: 'resetColor',
                icon: IconsaxPlusBold.rotate_left,
                children: [
                  SettingsTile(
                    leading: const Icon(IconsaxPlusLinear.rotate_left),
                    title: 'resetAllWidgetColors',
                    onTap: () => _runWidgetAction(
                      _service.resetAllWidgetColors,
                      successKey: 'resetAllWidgetColorsSuccess',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Keeps a local draft until the slider change ends.
class _WidgetSliderTile extends StatefulWidget {
  const _WidgetSliderTile({
    required this.icon,
    required this.titleKey,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.valueLabel,
    required this.onChangeEnd,
  });

  final IconData icon;
  final String titleKey;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String Function(double value) valueLabel;
  final Future<void> Function(double value) onChangeEnd;

  @override
  State<_WidgetSliderTile> createState() => _WidgetSliderTileState();
}

class _WidgetSliderTileState extends State<_WidgetSliderTile> {
  double? _draft;

  @override
  Widget build(BuildContext context) {
    final value = (_draft ?? widget.value).clamp(widget.min, widget.max);
    final label = widget.valueLabel(value);
    final color = Theme.of(context).colorScheme.onSurface;
    final labelStyle = DefaultTextStyle.of(context).style
        .copyWith(color: color);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spacingL,
        AppConstants.spacingXS,
        AppConstants.spacingL,
        AppConstants.spacingS,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(widget.icon, size: AppConstants.iconSizeLarge, color: color),
              const SizedBox(width: AppConstants.spacingL),
              Expanded(child: Text(widget.titleKey.tr, style: labelStyle)),
              Text(label, style: labelStyle),
            ],
          ),
          Slider(
            value: value,
            min: widget.min,
            max: widget.max,
            divisions: widget.divisions,
            label: label,
            onChanged: (next) => setState(() => _draft = next),
            onChangeEnd: (next) async {
              await widget.onChangeEnd(next);
              if (mounted) setState(() => _draft = null);
            },
          ),
        ],
      ),
    );
  }
}
