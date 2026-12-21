import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:home_widget/home_widget.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/config/widget_color_sections.dart';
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

/// Android home-screen widget configuration and pin-to-home actions.
class WidgetSettingsPage extends ConsumerStatefulWidget {
  const WidgetSettingsPage({super.key});

  @override
  ConsumerState<WidgetSettingsPage> createState() => _WidgetSettingsPageState();
}

/// State for [WidgetSettingsPage] managing widget colors and pin actions.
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

  /// Runs a widget action and shows a success or error snackbar.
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

  /// Pins a widget to the home screen, then pushes the latest data to it.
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

  /// Builds one background or text color tile inside a theme section.
  SettingsTile _colorTile({
    required IconData leading,
    required String titleKey,
    required String colorHex,
    required Color previewFallback,
    required Future<void> Function(String) onSave,
    required Future<void> Function() onReset,
    bool allowTransparent = false,
  }) {
    return SettingsTile(
      leading: Icon(leading),
      title: titleKey,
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

  /// Builds the light or dark widget color [SettingsSection].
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
                title: 'widget',
                icon: IconsaxPlusBold.setting_3,
                children: [
                  SettingsTile(
                    leading: const Icon(IconsaxPlusLinear.location),
                    title: 'widgetCity',
                    subtitleText: _widgetCitySubtitle(),
                    onTap: _pickWidgetCity,
                  ),
                  ...rainWidgetRegistry.map(
                    (widget) => SettingsTile(
                      leading: const Icon(IconsaxPlusLinear.add_square),
                      title: widget.labelKey.tr,
                      onTap: () => _requestPinWidget(widget),
                    ),
                  ),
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
