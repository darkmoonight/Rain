import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:rain/core/utils/debug_log.dart';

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
  bool _radioOffline = false;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  final _onlineController = StreamController<bool>.broadcast();

  Future<bool> get isOnline => _isOnline;

  void setup() {
    unawaited(_subscription?.cancel());
    _subscription = _connectivityStreamFactory().listen(
      (result) {
        _radioOffline = result.contains(ConnectivityResult.none);
        final next = _radioOffline ? Future.value(false) : _internetChecker();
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

  /// A cached offline result is re-probed, and probe failure is treated as online.
  Future<bool> hasInternet() async {
    try {
      final online = await _isOnline.timeout(const Duration(seconds: 3));
      if (online || _radioOffline) return online;
      final probed = await _internetChecker().timeout(
        const Duration(seconds: 3),
      );
      _isOnline = Future.value(probed);
      return probed;
    } catch (e, st) {
      debugLogError('ConnectivityService.hasInternet', e, st);
      return true;
    }
  }
}
