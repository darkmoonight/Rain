import 'dart:async';

import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/domain/entities/radar.dart';
import 'package:rain/domain/repositories/radar_repository.dart';

/// Owns websocket subscription and catalog polling for the radar overlay.
class RadarLiveUpdates {
  RadarLiveUpdates(this._repository);

  final RadarRepository _repository;
  StreamSubscription<RadarMapsUpdate>? _subscription;
  Timer? _refreshTimer;

  void start({
    required bool catalog,
    required void Function(LibreWxrWeatherMaps maps) onMaps,
    required void Function() onPoll,
  }) {
    if (catalog) {
      _subscription ??= _repository.liveUpdates().listen(
        (update) => onMaps(update.maps),
        onError: (Object error, StackTrace stackTrace) {
          debugLogError('RadarLiveUpdates', error, stackTrace);
        },
      );
    } else {
      unawaited(_subscription?.cancel());
      _subscription = null;
      _repository.stopLiveUpdates();
    }
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(AppConstants.libreWxrRadarRefreshInterval, (
      _,
    ) {
      onPoll();
    });
  }

  void stop() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
    _repository.stopLiveUpdates();
  }
}
