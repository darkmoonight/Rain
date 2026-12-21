import 'package:rain/core/utils/debug_log.dart';

/// Chooses between a network fetch and falling back to cached data.
class NetworkCacheHandler {
  const NetworkCacheHandler._();

  /// Fetches when online; on offline or error, runs [onUseCache] and returns false.
  static Future<bool> fetchOrKeepCache({
    required Future<void> Function() onNetworkFetch,
    required Future<void> Function() onUseCache,
    required Future<bool> Function() hasInternet,
    void Function()? onOffline,
    void Function()? onError,
  }) async {
    if (!await hasInternet()) {
      onOffline?.call();
      await onUseCache();
      return false;
    }
    try {
      await onNetworkFetch();
      return true;
    } catch (e, st) {
      debugLogError('NetworkCacheHandler', e, st);
      onError?.call();
      await onUseCache();
      return false;
    }
  }
}
