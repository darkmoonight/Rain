import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rain/core/services/notification_channels.dart';

/// Excludes the persistent notification.
Set<int> pendingForecastNotificationIds(
  List<PendingNotificationRequest> pending,
) {
  return {
    for (final notification in pending)
      if (notification.id != NotificationChannels.persistentNotificationId)
        notification.id,
  };
}

Set<int> forecastNotificationIdsToCancel({
  required Iterable<int> candidateIds,
  required Set<int> keepIds,
}) {
  return {
    for (final id in candidateIds)
      if (id != NotificationChannels.persistentNotificationId &&
          !keepIds.contains(id))
        id,
  };
}

/// Treats the highest id as newest.
Set<int> olderActiveForecastIdsToCancel(Iterable<int> activeIds) {
  final forecastIds = [
    for (final id in activeIds)
      if (id != NotificationChannels.persistentNotificationId) id,
  ]..sort();
  if (forecastIds.length <= 1) return {};
  return forecastIds.sublist(0, forecastIds.length - 1).toSet();
}

bool isForecastSoundChannelId(String channelId) =>
    NotificationChannels.forecastSoundChannelIds.contains(channelId);

/// Excludes the persistent id; a missing channel id still counts as a forecast alert.
bool isForecastActiveNotification(ActiveNotification notification) {
  final id = notification.id;
  if (id == null || id == NotificationChannels.persistentNotificationId) {
    return false;
  }
  final channel = notification.channelId;
  if (channel == null) return true;
  return channel == NotificationChannels.forecastChannelId ||
      channel == NotificationChannels.legacyForecastChannelId ||
      isForecastSoundChannelId(channel);
}

List<int> activeForecastIdsFrom(Iterable<ActiveNotification> active) {
  return [
    for (final notification in active)
      if (isForecastActiveNotification(notification)) notification.id!,
  ];
}

Set<int> activeForecastIdsToCancel({
  required Iterable<int> activeForecastIds,
  required bool clearAll,
}) {
  if (clearAll) {
    return forecastNotificationIdsToCancel(
      candidateIds: activeForecastIds,
      keepIds: const {},
    );
  }
  return olderActiveForecastIdsToCancel(activeForecastIds);
}
