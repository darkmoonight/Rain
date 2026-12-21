import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/bootstrap/background_bootstrap.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/features/weather/application/main_weather_notifier.dart';
import 'package:rain/core/utils/app_time_picker.dart';
import 'package:rain/core/weather/time_index_helper.dart';
import 'package:rain/core/widgets/confirmation_dialog.dart';
import 'package:rain/features/settings/presentation/widgets/notification_weekdays_dialog.dart';
import 'package:rain/features/settings/presentation/widgets/notification_weekdays_summary.dart';
import 'package:rain/features/settings/presentation/widgets/selection_dialog.dart';
import 'package:rain/features/settings/presentation/widgets/settings_section.dart';
import 'package:rain/features/settings/presentation/widgets/settings_section_state.dart';
import 'package:rain/features/settings/presentation/widgets/settings_switch_tile.dart';
import 'package:rain/features/settings/presentation/widgets/settings_tile.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/domain/entities/app_settings.dart';

/// Location and notification settings.
class SettingsFunctionsSection extends ConsumerStatefulWidget {
  const SettingsFunctionsSection({super.key});

  @override
  ConsumerState<SettingsFunctionsSection> createState() =>
      _SettingsFunctionsSectionState();
}

class _SettingsFunctionsSectionState
    extends SettingsSectionConsumerState<SettingsFunctionsSection> {
  String _safeFormatTime(String? timeStr, String timeformat) {
    if (timeStr == null || timeStr.isEmpty) return 'timeUnavailable'.tr;
    return TimeIndexHelper.formatTime(
      timeStr,
      AppSettings(timeformat: timeformat),
      ref.watch(localeProvider).languageCode,
    );
  }

  String _notificationWeekdaysLabel(int? mask) =>
      formatNotificationWeekdaysSummary(
        mask: mask,
        languageCode: ref.watch(localeProvider).languageCode,
      );

  @override
  Widget build(BuildContext context) {
    final functions = ref.watch(
      settingsProvider.select(
        (s) => (
          location: s.location,
          notifications: s.notifications,
          persistentNotification: s.persistentNotification,
          notificationSound: s.notificationSound,
          timeStart: s.timeStart,
          timeEnd: s.timeEnd,
          notificationWeekdaysMask: s.notificationWeekdaysMask,
          timeformat: s.timeformat,
          timeRange: s.timeRange,
        ),
      ),
    );
    return SettingsSection(
      title: 'functions',
      icon: IconsaxPlusBold.code_1,
      children: [
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.map),
          title: 'location',
          value: functions.location,
          onChanged: (value) => _onLocationChanged(value, context),
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.notification_1),
          title: 'notifications',
          value: functions.notifications,
          onChanged: _onNotificationsChanged,
        ),
        if (Platform.isAndroid)
          SettingsSwitchTile(
            leading: const Icon(IconsaxPlusLinear.notification_bing),
            title: 'persistentNotification',
            value: functions.persistentNotification,
            onChanged: _onPersistentNotificationChanged,
          ),
        if (functions.notifications) ...[
          SettingsSwitchTile(
            leading: const Icon(IconsaxPlusLinear.volume_high),
            title: 'notificationSound',
            value: functions.notificationSound,
            onChanged: (value) async {
              await actions.saveWithForecastReschedule(
                mutate: (s) => s.copyWith(notificationSound: value),
              );
            },
          ),
          SettingsTile(
            leading: const Icon(IconsaxPlusLinear.notification_status),
            title: 'timeRange',
            value:
                '${functions.timeRange ?? AppConstants.defaultNotificationIntervalHours}',
            onTap: () => _showTimeRangeDialog(context, functions.timeRange),
          ),
          SettingsTile(
            leading: const Icon(IconsaxPlusLinear.timer_start),
            title: 'timeStart',
            value: _safeFormatTime(
              functions.timeStart ?? AppConstants.defaultNotificationTimeStart,
              functions.timeformat,
            ),
            onTap: () => _showTimeStartPicker(context),
          ),
          SettingsTile(
            leading: const Icon(IconsaxPlusLinear.timer_pause),
            title: 'timeEnd',
            value: _safeFormatTime(
              functions.timeEnd ?? AppConstants.defaultNotificationTimeEnd,
              functions.timeformat,
            ),
            onTap: () => _showTimeEndPicker(context),
          ),
          SettingsTile(
            leading: const Icon(IconsaxPlusLinear.calendar_1),
            title: 'notificationWeekdays',
            subtitleText: _notificationWeekdaysLabel(
              functions.notificationWeekdaysMask,
            ),
            onTap: () => _showNotificationWeekdaysDialog(context),
          ),
        ],
      ],
    );
  }

  void _showTimeRangeDialog(BuildContext context, int? timeRange) {
    showSelectionDialog<String>(
      context: context,
      title: 'timeRange'.tr,
      icon: IconsaxPlusLinear.notification_status,
      items: [
        for (
          var i = AppConstants.minNotificationIntervalHours;
          i <= AppConstants.maxNotificationIntervalHours;
          i++
        )
          '$i',
      ],
      currentValue:
          '${timeRange ?? AppConstants.defaultNotificationIntervalHours}',
      itemBuilder: (value) => value,
      onSelected: (value) async {
        await actions.saveWithForecastReschedule(
          mutate: (s) => s.copyWith(timeRange: int.parse(value)),
        );
      },
    );
  }

  Future<void> _showNotificationWeekdaysDialog(BuildContext context) async {
    final result = await showNotificationWeekdaysDialog(
      context: context,
      currentMask: ref.read(settingsProvider).notificationWeekdaysMask,
      languageCode: ref.read(localeProvider).languageCode,
    );
    if (result == null || !mounted) return;

    await actions.saveWithForecastReschedule(
      mutate: (s) => s.copyWith(notificationWeekdaysMask: result.mask),
    );
  }

  Future<void> _onLocationChanged(bool value, BuildContext context) async {
    final saved = await actions.saveLocationToggle(
      enabled: value,
      refreshGps: () => ref
          .read(mainWeatherNotifierProvider.notifier)
          .getCurrentLocation(forceLoading: true),
    );
    if (!saved && value) {
      if (!context.mounted) return;
      await showConfirmationDialog(
        context: context,
        title: 'location',
        message: 'no_location',
        icon: IconsaxPlusBold.location,
        confirmText: 'settings',
        onConfirm: () =>
            ref.read(locationServiceProvider).openLocationSettings(),
      );
    }
  }

  Future<void> _onNotificationsChanged(bool value) async {
    await actions.saveNotificationsToggle(
      enabled: value,
      requestPermissions: requestForecastNotificationPermissions,
    );
  }

  Future<void> _onPersistentNotificationChanged(bool value) async {
    await actions.savePersistentNotificationToggle(
      enabled: value,
      requestPermission: requestAndroidNotificationPermission,
    );
  }

  Future<void> _pickNotificationWindowTime({
    required BuildContext context,
    required String? stored,
    required String defaultTime,
    required AppSettings Function(AppSettings settings, String value) apply,
  }) async {
    final picked = await showAppTimePicker(
      context: context,
      ref: ref,
      initialTime: TimeIndexHelper.parseTime(stored ?? defaultTime),
    );
    if (picked == null) return;

    final value = TimeIndexHelper.timeTo24h(picked);
    await actions.saveWithForecastReschedule(mutate: (s) => apply(s, value));
  }

  Future<void> _showTimeStartPicker(BuildContext context) async {
    await _pickNotificationWindowTime(
      context: context,
      stored: ref.read(settingsProvider).timeStart,
      defaultTime: AppConstants.defaultNotificationTimeStart,
      apply: (s, value) => s.copyWith(timeStart: value),
    );
  }

  Future<void> _showTimeEndPicker(BuildContext context) async {
    await _pickNotificationWindowTime(
      context: context,
      stored: ref.read(settingsProvider).timeEnd,
      defaultTime: AppConstants.defaultNotificationTimeEnd,
      apply: (s, value) => s.copyWith(timeEnd: value),
    );
  }
}
