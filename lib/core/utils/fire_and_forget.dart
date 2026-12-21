import 'dart:async';

import 'package:rain/core/utils/debug_log.dart';

/// Runs [future] without awaiting it and logs failures under [tag].
void fireAndForget(Future<void> future, String tag) {
  unawaited(
    future.catchError((Object error, StackTrace stackTrace) {
      debugLogError(tag, error, stackTrace);
    }),
  );
}
