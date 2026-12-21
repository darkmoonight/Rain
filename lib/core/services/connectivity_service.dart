import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:rain/core/utils/debug_log.dart';

/// Tracks device connectivity and exposes the current online status.
class ConnectivityService {
  ConnectivityService({
    @visibleForTesting
    Stream<List<ConnectivityResult>> Function()? connectivityStreamFactory,
    @visibleForTesting Future<bool> Function()? internetChecker,
  }) : _connectivityStreamFactory =
           connectivityStreamFactory ??
           (() => Connectivity().onConnectivityChanged),
       _internetChecker =
           internetChecker ?? (() => InternetConnection().hasInternetAccess),
       _isOnline = Future.value(true);

  final Stream<List<ConnectivityResult>> Function() _connectivityStreamFactory;
  final Future<bool> Function() _internetChecker;

  Future<bool> _isOnline;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  final _onlineController = StreamController<bool>.broadcast();

  /// Latest online probe.
  Future<bool> get isOnline => _isOnline;

  /// Starts listening for connectivity changes.
  void setup() {
    unawaited(_subscription?.cancel());
    _subscription = _connectivityStreamFactory().listen(
      (result) {
        final next = result.contains(ConnectivityResult.none)
            ? Future.value(false)
            : _internetChecker();
        _isOnline = next;
        unawaited(
          next.then(
            (online) {
              if (!_onlineController.isClosed) _onlineController.add(online);
            },
            onError: (Object error, StackTrace stackTrace) {
              debugLogError('ConnectivityService.probe', error, stackTrace);
            },
          ),
        );
      },
      onError: (Object error, StackTrace stackTrace) {
        debugLogError('ConnectivityService', error, stackTrace);
      },
    );
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    if (!_onlineController.isClosed) await _onlineController.close();
  }

  /// Online check with a short timeout; probe failure is treated as online.
  Future<bool> hasInternet() async {
    try {
      return await _isOnline.timeout(const Duration(seconds: 3));
    } catch (e, st) {
      debugLogError('ConnectivityService.hasInternet', e, st);
      return true;
    }
  }
}
