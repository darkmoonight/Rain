import 'package:rain/core/utils/debug_log.dart';

class NetworkCacheHandler {
  const NetworkCacheHandler._();

  /// Returns false after falling back to cache on offline or fetch error.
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
