import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rain/core/services/notification_channels.dart';

/// Pending forecast ids, excluding the persistent notification.
Set<int> pendingForecastNotificationIds(
  List<PendingNotificationRequest> pending,
) {
  return {
    for (final notification in pending)
      if (notification.id != NotificationChannels.persistentNotificationId)
        notification.id,
  };
}

/// Forecast ids among [candidateIds] that should be cancelled.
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

/// Active forecast ids to drop so at most the newest (max id) remains.
Set<int> olderActiveForecastIdsToCancel(Iterable<int> activeIds) {
  final forecastIds = [
    for (final id in activeIds)
      if (id != NotificationChannels.persistentNotificationId) id,
  ]..sort();
  if (forecastIds.length <= 1) return {};
  return forecastIds.sublist(0, forecastIds.length - 1).toSet();
}

/// Whether [channelId] is a current or legacy forecast sound channel.
bool isForecastSoundChannelId(String channelId) =>
    NotificationChannels.forecastSoundChannelIds.contains(channelId);

/// Whether [notification] is a delivered hourly forecast alert.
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

/// Ids of delivered forecast alerts from [active].
List<int> activeForecastIdsFrom(Iterable<ActiveNotification> active) {
  return [
    for (final notification in active)
      if (isForecastActiveNotification(notification)) notification.id!,
  ];
}

/// Active forecast ids to cancel: all of them, or all but the newest.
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
