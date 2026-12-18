import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// Tracks device connectivity and exposes a shared online status notifier.
class ConnectivityService {
  static final ValueNotifier<Future<bool>> isOnline = ValueNotifier(
    InternetConnection().hasInternetAccess,
  );

  static StreamSubscription<List<ConnectivityResult>>? _subscription;

  static Stream<List<ConnectivityResult>> Function()?
  _connectivityStreamFactory;
  static Future<bool> Function()? _internetChecker;

  /// Overrides platform connectivity sources for tests.
  @visibleForTesting
  static void setTestDependencies({
    Stream<List<ConnectivityResult>> Function()? connectivityStreamFactory,
    Future<bool> Function()? internetChecker,
  }) {
    _connectivityStreamFactory = connectivityStreamFactory;
    _internetChecker = internetChecker;
  }

  /// Resets test overrides to production defaults.
  @visibleForTesting
  static void resetTestDependencies() {
    unawaited(dispose());
    _connectivityStreamFactory = null;
    _internetChecker = null;
  }

  /// Starts listening for connectivity changes and updates [isOnline].
  static void setup() {
    unawaited(dispose());
    final stream =
        (_connectivityStreamFactory ??
        () => Connectivity().onConnectivityChanged)();
    _subscription = stream.listen((result) {
      isOnline.value = result.contains(ConnectivityResult.none)
          ? Future.value(false)
          : (_internetChecker ??
                () => InternetConnection().hasInternetAccess)();
    });
  }

  /// Cancels the connectivity subscription.
  static Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  /// Online check with a short timeout; probe failure is treated as online.
  static Future<bool> hasInternet() async {
    try {
      return await isOnline.value.timeout(const Duration(seconds: 3));
    } catch (_) {
      return true;
    }
  }
}
